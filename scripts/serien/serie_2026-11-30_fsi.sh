#!/usr/bin/env bash
# Sekretär-Serie 30.11.2026, zweite Serie der Nacht (Entwurf Claude 30.11.2026, von Julian zu prüfen).
# FSI: Leitfaden + Kasten, danach Metadaten (13 Codes, ein batch-Paket). Optional SAMAYO: Metadaten für den 1 offenen Code
# (Leitfaden 25.11. vorhanden), nur mit MIT_SAMAYO=1.
# Warum FSI: Loader neu (CI-177, Länder-Modul, Liste FSI.csv), am 30.11. um 01:31 mit --schreiben geladen:
# Trockenlauf/Vergleich 2.249 gleich, 78 neu, 0 nur in der DB (logs/2026-11-30_ci177_schreiben.log). Damit ist die
# Regel 29.11. erfüllt (Quelle erst nach dem Neuladen beschreiben). Noch kein FSI-Leitfaden in runs/ (Regel 19.11.:
# Metadaten nur nach einem Leitfaden mit success).
# Schreibt nichts in die DB, kein apply, kein review. Der Agent liest nur als ci_agent_readonly, Ergebnisse nur in runs/.
#
# Start (Shell, Repo-Wurzel):   TROCKEN=1 bash scripts/serien/serie_2026-11-30_fsi.sh      (nur Vorprüfung, startet nichts)
#                               caffeinate -is bash scripts/serien/serie_2026-11-30_fsi.sh | tee -a logs/sekretaer_serie_2026-11-30_fsi_konsole.log
# Startet sofort (kein Warten). Mac am Netzteil, Deckel offen.
# Wiederanlauf am Nutzungslimit: Lauf verwerfen, 40 min warten, höchstens 3 Versuche. Gesamtgrenze: GRENZE_USD (Standard 2.0,
# rechnerisch, aus den Protokollen der Läufe dieser Serie); danach startet kein weiterer Lauf.
# NICHT parallel zu einer anderen Serie starten.
cd "$(dirname "$0")/../.." || exit 1
LOG="logs/sekretaer_serie_2026-11-30_fsi.log"
OUT="runs"
WARTE_MIN=40
GRENZE_USD="${GRENZE_USD:-2.0}"
MARKE="logs/.serie_2026-11-30_fsi.start"
declare -a ERG=()

[ -z "$VIRTUAL_ENV" ] && { [ -f venv/bin/activate ] && source venv/bin/activate || { echo "venv fehlt" ; exit 1; }; }

# --- Vorprüfung (nichts still schlucken) ---
fehler=0
pruefe() { [ -e "$1" ] || { echo "FEHLT: $1"; fehler=1; }; }
pruefe data/raw/fsi/2006-2022/fragile_states_index.xlsx
pruefe src/ci/loader/fsi.py
pruefe src/ci/gemeinsam/laender/listen/FSI.csv
pruefe src/ci/agent/secretary.py
pruefe src/ci/agent/batch.py
python3 -c "import ci.agent.secretary, ci.agent.batch" 2>&1 | tail -3 | grep -q . && { echo "Import ci.agent.secretary/batch schlägt fehl (venv?)"; fehler=1; }
if pgrep -f "ci\.agent\.(secretary|batch)" >/dev/null; then echo "Es läuft schon ein Sekretär-Lauf, nicht parallel starten."; fehler=1; fi
[ "$fehler" -ne 0 ] && { echo "Vorprüfung NICHT ok, Abbruch (nichts gestartet)."; exit 1; }
echo "Vorprüfung ok."
[ -n "$TROCKEN" ] && { echo "TROCKEN: nichts gestartet."; exit 0; }
mkdir -p logs; touch "$MARKE"
echo "=== $(date '+%d.%m. %H:%M') Serie FSI startet (Grenze $GRENZE_USD USD)" | tee -a "$LOG"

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

kosten_serie() {  # Summe der rechnerischen USD aller Läufe dieser Serie (neuer als die Startmarke), verworfene eingeschlossen
  find "$OUT" -maxdepth 2 -name protokoll.md -newer "$MARKE" -print0 2>/dev/null \
    | xargs -0 grep -h -o 'Kosten (rechnerisch): [0-9.]*' 2>/dev/null | LC_ALL=C awk '{s+=$3} END{printf "%.2f", s+0}'
}

grenze_erreicht() { LC_ALL=C awk -v k="$(kosten_serie)" -v g="$GRENZE_USD" 'BEGIN{exit !(k>=g)}'; }

leitfaden() {  # $1 Thema (ohne _leitfaden), $2 Präfix, $3 Budget, $4 Auftrag
  local t="$1_leitfaden" p="$2" budget="$3" auftrag="$4" d v last
  d=$(ok_leitfaden "$t")
  if [ -n "$d" ]; then ERG+=("$t: schon fertig ($(basename "$d")), nicht neu geschrieben"); return 0; fi
  for v in 1 2 3; do
    if grenze_erreicht; then ERG+=("$t: NICHT gestartet, Gesamtgrenze $GRENZE_USD USD erreicht (bisher $(kosten_serie))"); return 1; fi
    echo "=== $(date +%H:%M) Leitfaden $t (Versuch $v, Serie bisher $(kosten_serie) USD)" | tee -a "$LOG"
    python3 -m ci.agent.secretary "$auftrag $G" --thema "$t" --budget "$budget" --max-turns 120 2>&1 | tee -a "$LOG"
    d=$(ok_leitfaden "$t"); [ -n "$d" ] && break
    last=$(ls -d "$OUT"/*_sekretaer_"$t" 2>/dev/null | sort | tail -1)
    if limit_abbruch "$last" && [ "$v" -lt 3 ]; then verwerfen_und_warten "$last"; else break; fi
  done
  if [ -z "$d" ]; then ERG+=("$t: Leitfaden NICHT fertig ($(basename "${last:-kein Lauf}"))"); return 1; fi
  if kasten_ok "$d" "$p"; then ERG+=("$t: Leitfaden + Kasten ok ($(basename "$d"))")
  else ERG+=("$t: Leitfaden ok, Kasten NICHT sauber – pruefung.md ansehen ($(basename "$d"))"); fi
  return 0
}

metadaten() {  # $1 Präfix, $2 Budget je Lauf: ein batch-Paket (bis 40 Codes) mit Wiederanlauf am Limit
  local src="$1" budget="$2" low rc=1 v last
  low=$(echo "$src" | tr 'A-Z' 'a-z')
  for v in 1 2 3; do
    if grenze_erreicht; then ERG+=("  $src: Metadaten NICHT gestartet, Gesamtgrenze $GRENZE_USD USD erreicht (bisher $(kosten_serie))"); return 1; fi
    echo "=== $(date +%H:%M) Metadaten $src (Versuch $v, Serie bisher $(kosten_serie) USD)" | tee -a "$LOG"
    python3 -m ci.agent.batch "$src" --paket 40 --anzahl 1 --budget "$budget" 2>&1 | tee -a "$LOG"; rc=${PIPESTATUS[0]}
    [ "$rc" -eq 0 ] && break
    last=$(ls -d "$OUT"/*_sekretaer_"$low"_batch_* 2>/dev/null | sort | tail -1)
    if limit_abbruch "$last" && [ "$v" -lt 3 ]; then verwerfen_und_warten "$last"; else break; fi
  done
  ERG+=("  $src: batch Exit $rc")
}

G="Schreibe den Quellen-Leitfaden (leitfaden.md und leitfaden_belege.md), kasten.md und befunde.md mit Länder-Stichprobe DB gegen Rohdatei für BOL, DEU, USA, JPN, NGA (wo vorhanden; je Code mindestens zwei Land-Jahre, Abweichungen mit Größe nennen). Keine metadata.sql. Lies zuerst den Loader (read_text mit Pfad ab Repo-Wurzel, src/ci/loader/...), damit du weißt, was genau geladen und gerechnet wurde, und prüf per sql_query, welche Codes, Jahre (time_period) und wie viele Länder in der DB stehen. Prüf auch die Rohdaten selbst: Stand/Version, Zeilen und Spalten, ob der Loader-Pfad zur Datei passt, auffällige Werte. Excel-Dateien mit table_to_text lesen. Kann eine Datei nicht gelesen werden oder fehlt sie, ist das ein Befund in befunde.md, kein Grund zu raten. Methodik nur mit Beleg (Datei und Zeile oder abgerufene URL), nicht aus dem Gedächtnis; was nicht belegt ist, als offen markieren. Belege außerhalb des Referenzordners mit Pfad ab Repo-Wurzel angeben. Abschnitt 7: ein Steckbrief je DB-Code mit dem Wortlaut der Quelle, soweit belegt. Zustand bei uns nur aus Abfragen dieses Laufs, nie aus Dokumentation; known_issues zu FSI per sql_query lesen und den heutigen Stand dagegen prüfen."

# --- Teil 1: FSI Leitfaden + Kasten, danach Metadaten (nur wenn der Leitfaden fertig ist) ---
leitfaden fsi FSI 1.0 "FSI (Fragile States Index, Fund for Peace; 13 Codes FSI:total und die 12 Teilindikatoren C1–C3, E1–E3, P1–P3, S1–S2, X1). Loader: src/ci/loader/fsi.py (Neufassung CI-177, Länder über das Länder-Modul und src/ci/gemeinsam/laender/listen/FSI.csv; am 30.11.2026 neu geladen). Rohdatei: data/raw/fsi/2006-2022/fragile_states_index.xlsx (Blatt 'FSI 2006-2022'). Methodik per WebFetch von fragilestatesindex.org (Methodik, CAST-Rahmen, Indikator-Beschreibungen). Pflichtfragen: (1) Skalen und Richtung: Total 0 bis 120, Teilindikatoren 0 bis 10, hoher Wert = fragiler; mit Beleg aus der Quelle und der Prüfung im Loader (Zeile). (2) Zeitraum: Das Blatt heißt 2006-2022, enthält laut Loader-Kopf aber nur 2022 – per table_to_text und sql_query prüfen und als Befund festhalten; gibt es die Historie bei der Quelle (Download-Seite belegen, nichts laden)? (3) time_period: Ausgabejahr des Berichts oder Datenjahr? Was bedeutet Year in der Datei, mit Beleg. (4) Länder: welche über die Liste FSI.csv laufen, ob Länder der Datei fehlen oder verworfen werden (Loader-Log-Zählung gegen DB). (5) Methodik-Brüche zwischen Ausgaben und Vergleichbarkeit über Jahre, laut Quelle. (6) Nutzungsbedingungen."
[ -n "$(ok_leitfaden fsi_leitfaden)" ] && metadaten FSI 1.0

# --- Teil 2 (optional): SAMAYO, 1 offener Code, Leitfaden 25.11. vorhanden ---
[ -n "$MIT_SAMAYO" ] && metadaten SAMAYO 0.4

echo; echo "===== Zusammenfassung ($(date '+%d.%m. %H:%M')) =====" | tee -a "$LOG"
for z in "${ERG[@]}"; do echo "$z" | tee -a "$LOG"; done
echo "Rechnerische Kosten der Serie: $(kosten_serie) USD (Grenze $GRENZE_USD)" | tee -a "$LOG"
echo "Danach: python3 -m ci.agent.status; FSI-Leitfaden, Kasten (Vorsicht-Zeile) und befunde.md lesen, dann review.py und apply.py." | tee -a "$LOG"
