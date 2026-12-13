#!/usr/bin/env bash
# Sekretär-Serie WHO 30.11.2026 (CI-174 abgeschlossen, CI-4 Beschreibungen): Leitfaden + Kasten, danach Metadaten.
# Entwurf Claude 30.11.2026, von Julian zu prüfen. Auftrag Julian 30.11., 02:19: „Bau die Sekretär für WHO. Leitfaden und
# Metadaten. Das können wir ja jetzt, da die Daten gut sind“ (Regel 29.11.: Quelle erst nach dem Neuladen beschreiben).
# Stand der Daten: who.who --schreiben 30.11. 02:08 (75.245 neu, 47.800 geändert), 38 Werte falscher Gruppen gelöscht
# (Migration ci174_who_nur_in_db), Readiness 02:13: R2.4 = 0.
#
# Vorab (Julian, Shell, Repo-Wurzel):  python3 -m ci.agent.batch WHO --vorschau
#   Laut Readiness fehlen 28 WHO-Beschreibungen, der Loader kennt 23 Codes (+1 ausgesetzt). Die Vorschau zeigt, welche
#   Codes dran wären; Codes, die who.py NICHT lädt, bitte vor dem Start nennen (dann wird der Auftrag angepasst).
# Start:  caffeinate -i bash scripts/serien/serie_2026-11-30_who.sh | tee -a logs/sekretaer_serie_2026-11-30_who_konsole.log
#   TROCKEN=1 bash scripts/serien/serie_2026-11-30_who.sh   → nur Vorprüfung, startet nichts.
# Wiederanlauf am Nutzungslimit: Lauf verwerfen, 40 min warten, höchstens 3 Versuche. Gesamtgrenze GRENZE_USD (Standard 2.5).
# Die Kostensumme rechnet Python aus kosten.json (nicht awk): Die Nachtserie 30.11. meldete „0,00 USD“ bei rechnerisch
# 1,19 USD, weil awk unter deutschem Zahlenformat „0.43“ als 0 las – die Grenze griff dort nicht.
# NICHT parallel zu einer anderen Serie starten.
cd "$(dirname "$0")/../.." || exit 1
LOG="logs/sekretaer_serie_2026-11-30_who.log"
OUT="runs"
WARTE_MIN=40
GRENZE_USD="${GRENZE_USD:-2.5}"
MARKE="logs/.serie_2026-11-30_who.start"
declare -a ERG=()

[ -z "$VIRTUAL_ENV" ] && { [ -f venv/bin/activate ] && source venv/bin/activate || { echo "venv fehlt"; exit 1; }; }

# --- Vorprüfung (nichts still schlucken) ---
fehler=0
pruefe() { [ -e "$1" ] || { echo "FEHLT: $1"; fehler=1; }; }
pruefe src/ci/loader/who/who.py; pruefe src/ci/gemeinsam/laender/listen/WHO.csv
pruefe data/raw/who/2026-11-30_schreiben
pruefe data/reference/who_dimensionen_2026-11-30.csv; pruefe data/reference/who_stichprobe_2026-11-30.csv
pruefe src/ci/agent/secretary.py
python3 -c "import ci.agent.secretary" 2>&1 | tail -3 | grep -q . && { echo "Import ci.agent.secretary schlägt fehl (venv?)"; fehler=1; }
if pgrep -f "ci\.agent\.(secretary|batch)" >/dev/null; then echo "Es läuft schon ein Sekretär-Lauf, nicht parallel starten."; fehler=1; fi
[ "$fehler" -ne 0 ] && { echo "Vorprüfung NICHT ok, Abbruch (nichts gestartet)."; exit 1; }
echo "Vorprüfung ok."
[ -n "$TROCKEN" ] && { echo "TROCKEN: nichts gestartet."; exit 0; }
mkdir -p logs; touch "$MARKE"
echo "=== $(date '+%d.%m. %H:%M') Serie WHO startet" | tee -a "$LOG"

kosten_serie() {  # Summe total_cost_usd aller Läufe seit der Startmarke (verworfene eingeschlossen), Punkt als Dezimalzeichen
  python3 - "$OUT" "$MARKE" <<'PY'
import json, sys, pathlib
out, marke = pathlib.Path(sys.argv[1]), pathlib.Path(sys.argv[2]).stat().st_mtime
s, fehlt = 0.0, []
for d in out.iterdir():
    p = d / "protokoll.md"
    if d.is_dir() and p.exists() and p.stat().st_mtime > marke:
        k = d / "kosten.json"
        if k.exists(): s += float(json.loads(k.read_text())["total_cost_usd"] or 0)
        else: fehlt.append(d.name)
if fehlt: print(f"WARNUNG: kosten.json fehlt in {fehlt}", file=sys.stderr)
print(f"{s:.2f}")
PY
}
grenze_erreicht() { python3 -c "import sys; sys.exit(0 if float(sys.argv[1]) >= float(sys.argv[2]) else 1)" "$(kosten_serie)" "$GRENZE_USD"; }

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
limit_abbruch() { [ -n "$1" ] && grep -qiE "hit your .*limit|usage limit|rate limit" "$1/protokoll.md" "$1/status.json" 2>/dev/null; }
verwerfen_und_warten() {
  python3 -m ci.agent.status "$(basename "$1")" --verwerfen "Abbruch am Nutzungslimit, Serie startet neu" 2>&1 | tee -a "$LOG"
  echo "=== $(date +%H:%M) Limit: warte $WARTE_MIN min" | tee -a "$LOG"; sleep $((WARTE_MIN * 60))
}

leitfaden() {  # $1 Thema (ohne _leitfaden), $2 Präfix, $3 Budget, $4 Auftrag
  local t="$1_leitfaden" p="$2" budget="$3" auftrag="$4" d v last
  d=$(ok_leitfaden "$t")
  if [ -n "$d" ]; then ERG+=("$t: schon fertig ($(basename "$d")), nicht neu geschrieben"); return 0; fi
  for v in 1 2 3; do
    if grenze_erreicht; then ERG+=("$t: NICHT gestartet, Gesamtgrenze $GRENZE_USD USD erreicht"); return 1; fi
    echo "=== $(date +%H:%M) Leitfaden $t (Versuch $v, Serie bisher $(kosten_serie) USD)" | tee -a "$LOG"
    python3 -m ci.agent.secretary "$auftrag $G" --thema "$t" --budget "$budget" --max-turns 150 2>&1 | tee -a "$LOG"
    d=$(ok_leitfaden "$t"); [ -n "$d" ] && break
    last=$(ls -d "$OUT"/*_sekretaer_"$t" 2>/dev/null | sort | tail -1)
    if limit_abbruch "$last" && [ "$v" -lt 3 ]; then verwerfen_und_warten "$last"; else break; fi
  done
  if [ -z "$d" ]; then ERG+=("$t: Leitfaden NICHT fertig ($(basename "${last:-kein Lauf}"))"); return 1; fi
  if kasten_ok "$d" "$p"; then ERG+=("$t: Leitfaden + Kasten ok ($(basename "$d"))")
  else ERG+=("$t: Leitfaden ok, Kasten NICHT sauber – pruefung.md ansehen ($(basename "$d"))"); fi
}

metadaten() {  # $1 Präfix, $2 Budget: ein batch-Paket (bis 40 Codes) mit Wiederanlauf am Limit
  local src="$1" budget="$2" low rc=1 v last
  low=$(echo "$src" | tr 'A-Z' 'a-z')
  for v in 1 2 3; do
    if grenze_erreicht; then ERG+=("  $src: Metadaten NICHT gestartet, Gesamtgrenze erreicht"); return 1; fi
    echo "=== $(date +%H:%M) Metadaten $src (Versuch $v, Serie bisher $(kosten_serie) USD)" | tee -a "$LOG"
    python3 -m ci.agent.batch "$src" --paket 40 --anzahl 1 --budget "$budget" 2>&1 | tee -a "$LOG"; rc=${PIPESTATUS[0]}
    [ "$rc" -eq 0 ] && break
    last=$(ls -d "$OUT"/*_sekretaer_"$low"_batch_* 2>/dev/null | sort | tail -1)
    if limit_abbruch "$last" && [ "$v" -lt 3 ]; then verwerfen_und_warten "$last"; else break; fi
  done
  ERG+=("  $src: batch Exit $rc")
}

G="Schreibe den Quellen-Leitfaden (leitfaden.md und leitfaden_belege.md), kasten.md und befunde.md mit Länder-Stichprobe DB gegen Rohdaten für BOL, DEU, USA, JPN, NGA (je Code mindestens zwei Land-Jahre, Abweichungen mit Größe nennen). Keine metadata.sql. Lies zuerst den Loader (read_text, src/ci/loader/who/who.py), damit du weißt, was genau geladen wird, und prüf per sql_query, welche Codes, Jahre und wie viele Länder in der DB stehen. Methodik nur mit Beleg (Datei und Zeile oder abgerufene URL), nicht aus dem Gedächtnis; was nicht belegt ist, als offen markieren. Belege außerhalb des Referenzordners mit Pfad ab Repo-Wurzel angeben. Abschnitt 7: ein Steckbrief je DB-Code mit dem Wortlaut der WHO, soweit belegt, und der Gruppe, die unser Loader wählt. Zustand bei uns nur aus Abfragen dieses Laufs, nie aus Dokumentation oder älteren Befunden."

leitfaden who WHO 1.2 "WHO (Global Health Observatory, GHO OData API https://ghoapi.azureedge.net/api; 23 Codes WHO:..., einer davon ausgesetzt). Loader: src/ci/loader/who/who.py (Neufassung CI-174, am 30.11.2026 geladen). Der Loader wählt je Code genau eine Bevölkerungsgruppe (AUSWAHL im Loader-Kopf, Entscheidung Julian 30.11.2026): beide Geschlechter und Gesamtbevölkerung; Teenager-Geburten Frauen 15–19; BMI, Diabetes-Häufigkeit und Bewegungsmangel Erwachsene 18+; Diabetes-Behandlung 30+; Kinder-BMI 5–19; Säuglingssterblichkeit 0–11 Monate. Vorher gewann die erste API-Zeile, Gruppen waren gemischt; 38 Werte falscher Gruppen wurden gelöscht (known_issue 'WHO: one population group per code (CI-174)', per sql_query lesen). Rohdaten: API-Antworten des Schreiblaufs in data/raw/who/2026-11-30_schreiben/ (je Code eine JSON-Datei, eine einzige Zeile, mit read_text nicht sinnvoll lesbar: NICHT öffnen). Stattdessen die Kontrolltabellen im Referenzordner lesen (read_text, seitenweise mit start_line): who_dimensionen_2026-11-30.csv (je Code alle Gruppen der API mit Zeilenzahl und ob der Loader sie wählt) und who_stichprobe_2026-11-30.csv (Kontrollländer, je Code zwei Jahre, Wert der gewählten Gruppe und die Werte der anderen Gruppen). Länder über ISO3, Kosovo (XKX) verworfen (src/ci/gemeinsam/laender/listen/WHO.csv). Methodik und Einheit je Code per WebFetch aus dem WHO Indicator Metadata Registry (https://www.who.int/data/gho/indicator-metadata-registry, je Indikator eine Seite) und der GHO-API (https://ghoapi.azureedge.net/api/Indicator liefert nur Code und Name). Pflichtfragen: (1) Einheit je Code (Prozent, je 1.000 Lebendgeburten, µg/m³, Fälle als Anzahl) mit Beleg. (2) Was ist Modellschätzung (z. B. NCD-RisC, JMP, UN IGME) und was gemeldete Zahl (z. B. WHS3_* gemeldete Fälle, TB-Neuerkrankungen)? (3) Altersstandardisierung bei den AGESTD-Codes. (4) Warum gibt es bei WHS3_* Werte ohne Zahl, und welche Jahre sind vorläufig? (5) WHO:TB_c_new_tsr ist ausgesetzt (API 0 Zeilen): Stand bei uns per Abfrage. (6) Nutzungsbedingungen der WHO-Daten mit Beleg."
[ -n "$(ok_leitfaden who_leitfaden)" ] && metadaten WHO 1.5

echo; echo "===== Zusammenfassung ($(date '+%d.%m. %H:%M')) =====" | tee -a "$LOG"
for z in "${ERG[@]}"; do echo "$z" | tee -a "$LOG"; done
echo "Rechnerische Kosten der Serie: $(kosten_serie) USD (Grenze $GRENZE_USD)" | tee -a "$LOG"
echo "Danach: python3 -m ci.agent.status; Leitfaden, Kasten (Vorsicht-Zeile) und befunde.md lesen, dann review.py und apply.py." | tee -a "$LOG"
