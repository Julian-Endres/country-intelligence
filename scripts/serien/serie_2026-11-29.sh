#!/usr/bin/env bash
# Sekretär-Serie 29./30.11.2026 (CI-4 Beschreibungen, CI-80 Einheiten): GHI nur Metadaten
# (Leitfaden 26.11. vorhanden), FH Leitfaden + Kasten + Metadaten. WB bewusst NICHT (Neuaufbau CI-106/CI-14 läuft,
# Regel 15.11.: Metadaten erst nach der Bereinigung). Entwurf Claude 29.11.2026, von Julian zu prüfen.
#
# Vorab (Julian): FH mit dem neuen Loader laden (CI-177), danach zeigt  python3 -m ci.loader.fh  keine neuen Werte mehr.
# Trockenlauf 29.11. 20:22: 15.898 gleich, 0 nur in der DB, neu CL 1.322, PR 1.322, STATUS 9.271.
#
# Wiederanlauf: Bricht ein Lauf am Nutzungslimit ab, wird er verworfen, das Skript wartet 40 min und versucht es
# erneut (höchstens 3 Versuche je Schritt). Andere Fehler: kein neuer Versuch, laut in der Zusammenfassung.
# Wiederholbar: Fertige Leitfäden werden nicht neu geschrieben; batch.py plant nur noch offene Codes ein.
# NICHT parallel zu einer anderen Serie starten.
# Start (Shell, Repo-Wurzel, venv aktiv):  caffeinate -i bash scripts/serien/serie_2026-11-29.sh
cd "$(dirname "$0")/../.." || exit 1
LOG="logs/sekretaer_serie_2026-11-29.log"
OUT="runs"
WARTE_MIN=40
declare -a ERG=()

ok_leitfaden() {  # neuester regulär fertiger, nicht verworfener Lauf mit leitfaden.md zum Thema (oder leer)
  for d in $(ls -d "$OUT"/*_sekretaer_"$1" 2>/dev/null | sort -r); do
    [ -f "$d/leitfaden.md" ] && grep -q "Status: success" "$d/protokoll.md" 2>/dev/null \
      && ! grep -q '"status": "verworfen"' "$d/status.json" 2>/dev/null && { echo "$d"; return; }
  done
}

kasten_ok() {  # $1 Lauf, $2 Präfix: regulär fertig, Wer-Zeile mit richtigem Präfix, Auto-Prüfung kasten.md ❌ 0
  [ -n "$1" ] && [ -f "$1/kasten.md" ] && grep -q "Status: success" "$1/protokoll.md" 2>/dev/null \
    && grep -qE "^Wer: \`$2\`" "$1/kasten.md" \
    && awk '/^## kasten.md/{f=1;next} f && /❌/{print; exit}' "$1/pruefung.md" 2>/dev/null | grep -q "❌ 0 "
}

limit_abbruch() {  # $1 Lauf-Ordner: true, wenn am Nutzungslimit abgebrochen
  [ -n "$1" ] && grep -qiE "hit your .*limit|usage limit|rate limit" "$1/protokoll.md" "$1/status.json" 2>/dev/null
}

verwerfen_und_warten() {  # $1 Lauf-Ordner
  python3 -m ci.agent.status "$(basename "$1")" --verwerfen "Abbruch am Nutzungslimit, Serie startet neu" 2>&1 | tee -a "$LOG"
  echo "=== $(date +%H:%M) Limit: warte $WARTE_MIN min" | tee -a "$LOG"
  sleep $((WARTE_MIN * 60))
}

leitfaden() {  # $1 Thema (ohne _leitfaden), $2 Präfix, $3 Budget, $4 Auftrag
  local t="$1_leitfaden" p="$2" budget="$3" auftrag="$4" d v last
  d=$(ok_leitfaden "$t")
  if [ -n "$d" ]; then ERG+=("$t: schon fertig ($(basename "$d")), nicht neu geschrieben"); return 0; fi
  for v in 1 2 3; do
    echo "=== $(date +%H:%M) Leitfaden $t (Versuch $v)" | tee -a "$LOG"
    python3 -m ci.agent.secretary "$auftrag $G" --thema "$t" --budget "$budget" --max-turns 120 2>&1 | tee -a "$LOG"
    d=$(ok_leitfaden "$t"); [ -n "$d" ] && break
    last=$(ls -d "$OUT"/*_sekretaer_"$t" 2>/dev/null | sort | tail -1)
    if limit_abbruch "$last" && [ "$v" -lt 3 ]; then verwerfen_und_warten "$last"; else break; fi
  done
  if [ -z "$d" ]; then ERG+=("$t: Leitfaden NICHT fertig"); return 1; fi
  if kasten_ok "$d" "$p"; then ERG+=("$t: Leitfaden + Kasten ok ($(basename "$d"))")
  else ERG+=("$t: Leitfaden ok, Kasten NICHT sauber – pruefung.md ansehen ($(basename "$d"))"); fi
  return 0
}

metadaten() {  # $1 Präfix, $2 Budget je Lauf: ein batch-Paket (bis 40 Codes) mit Wiederanlauf am Limit
  local src="$1" budget="$2" low rc v last
  low=$(echo "$src" | tr 'A-Z' 'a-z')
  for v in 1 2 3; do
    echo "=== $(date +%H:%M) Metadaten $src (Versuch $v)" | tee -a "$LOG"
    python3 -m ci.agent.batch "$src" --paket 40 --anzahl 1 --budget "$budget" 2>&1 | tee -a "$LOG"; rc=${PIPESTATUS[0]}
    [ "$rc" -eq 0 ] && break
    last=$(ls -d "$OUT"/*_sekretaer_"$low"_batch_* 2>/dev/null | sort | tail -1)
    if limit_abbruch "$last" && [ "$v" -lt 3 ]; then verwerfen_und_warten "$last"; else break; fi
  done
  ERG+=("  $src: batch Exit $rc")
}

G="Schreibe den Quellen-Leitfaden (leitfaden.md und leitfaden_belege.md), kasten.md und befunde.md mit Länder-Stichprobe DB gegen Rohdatei für BOL, DEU, USA, JPN, NGA (wo vorhanden; je Code mindestens zwei Land-Jahre, Abweichungen mit Größe nennen). Keine metadata.sql. Lies zuerst den Loader (read_text mit Pfad ab Repo-Wurzel, src/ci/loader/...), damit du weißt, was genau geladen und gerechnet wurde, und prüf per sql_query, welche Codes, Jahre (time_period) und wie viele Länder in der DB stehen. Prüf auch die Rohdaten selbst: Stand/Version, Zeilen und Spalten, ob der Loader-Pfad zur Datei passt, auffällige Werte. Excel-Dateien mit table_to_text lesen. Kann eine Datei nicht gelesen werden oder fehlt sie, ist das ein Befund in befunde.md, kein Grund zu raten. Methodik nur mit Beleg (Datei und Zeile oder abgerufene URL), nicht aus dem Gedächtnis; was nicht belegt ist, als offen markieren. Belege außerhalb des Referenzordners mit Pfad ab Repo-Wurzel angeben. Abschnitt 7: ein Steckbrief je DB-Code mit dem Wortlaut der Quelle, soweit belegt; bei Codes, die erst unser Loader berechnet oder umkodiert, die Rechnung aus dem Loader beschreiben (mit Zeile)."

# --- Teil 1: nur Metadaten, Leitfaden vorhanden (GHI 26.11.) ---
metadaten GHI 0.6

# --- Teil 2: FH Leitfaden + Kasten, danach Metadaten (nur wenn der Leitfaden fertig ist) ---
leitfaden fh FH 1.0 "FH (Freedom House, Freedom in the World, 3 Codes FH:PR, FH:CL, FH:STATUS). Loader: src/ci/loader/fh.py (Neufassung CI-177, Länder über das Länder-Modul und src/ci/gemeinsam/laender/listen/FH.csv). Rohdatei: data/raw/fh/1973-2024/Country_and_Territory_Ratings_and_Statuses_FIW_1973-2024.xlsx (Blatt 'Country Ratings, Statuses '). Methodik per WebFetch von freedomhouse.org (Freedom in the World Research Methodology). Pflichtfragen: (1) Skalen: PR und CL 1 bis 7, 1 = am freiesten; FH:STATUS ist unsere Umkodierung F/PF/NF zu 1/2/3 (Loader-Kopf, Entscheidung 24.11.), mit Zeile belegen. (2) time_period: Jahr des Berichtszeitraums, nicht der Ausgabe; die Ausgaben 1982 bis 1989-90 mit Zeitraum laufen mit dem Endjahr, 1981 bleibt leer – prüfen, ob die DB das zeigt. (3) Was wird nicht geladen (Gebiete im Blatt Territory, '-' = keine Bewertung), Kosovo und andere Nicht-Länder (Kosovo bis Weg A verworfen), historische Staaten. (4) Methodik-Brüche über die Jahre (Fragenkatalog, Punktwerte 0-100 und 0-40/0-60, die wir nicht laden). (5) Nutzungsbedingungen."
[ -n "$(ok_leitfaden fh_leitfaden)" ] && metadaten FH 0.8

echo; echo "===== Zusammenfassung =====" | tee -a "$LOG"
for z in "${ERG[@]}"; do echo "$z" | tee -a "$LOG"; done
echo "Danach: python3 -m ci.agent.status, je Lauf review.py und apply.py; FH-Leitfaden und Kasten vor dem Review lesen." | tee -a "$LOG"
