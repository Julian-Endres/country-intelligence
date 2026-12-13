#!/usr/bin/env bash
# Sekretär-Serie 02.12.2026: FAOSTAT-Metadaten (Entwurf Claude 02.12.2026, von Julian zu prüfen).
# Beschreibt per ci.agent.batch: FAO_FOOD (3 Codes), FAO_FOOD_GRP (26 Codes) und die 3 Waldcodes von FAO_LAND
# (primary_forest, nat_regen_forest, planted_forest; im ersten Lauf vom 01.12. ohne Definition abgelehnt, jetzt mit Suche nach den
# FRA-Definitionen, Hinweise in HINTS_EXTRA in src/ci/agent/batch.py).
# Voraussetzung für FAO_FOOD/FAO_FOOD_GRP: Die Freigabe vom 19.11. ist zurückgesetzt
# (sql/migrations/ENTWURF_2026-12-02_fao_food_metadaten_freigabe_zuruecksetzen.sql, von Julian ausgeführt), sonst findet batch.py
# keine offenen Codes. Die Vorprüfung unten bricht ab, wenn FAO_FOOD und FAO_FOOD_GRP 0 offene Codes zeigen.
# Schreibt nichts in die DB, kein review, kein apply. Der Agent liest nur als ci_agent_readonly, Ergebnisse nur in runs/.
#
# Start (Shell, Repo-Wurzel):   TROCKEN=1 bash scripts/serien/serie_2026-12-02_faostat_metadaten.sh
#                               caffeinate -is bash scripts/serien/serie_2026-12-02_faostat_metadaten.sh 2>&1 | tee -a logs/sekretaer_serie_2026-12-02_faostat_metadaten_konsole.log
# Erwartet rund 1,2 USD (Schätzung; Land-Paket mit 13 Codes kostete 0,48 USD am 01.12.). Gesamtgrenze GRENZE_USD (Standard 3.0).
# NICHT parallel zu einer anderen Serie starten.
export LC_ALL=C
cd "$(dirname "$0")/../.." || exit 1
LOG="logs/sekretaer_serie_2026-12-02_faostat_metadaten.log"
[ -n "$TROCKEN" ] && LOG=/dev/null
OUT="runs"
WARTE_MIN=40
GRENZE_USD="${GRENZE_USD:-3.0}"
MARKE="logs/.serie_2026-12-02_faostat_metadaten.start"
declare -a ERG=()

[ -z "$VIRTUAL_ENV" ] && { [ -f venv/bin/activate ] && source venv/bin/activate || { echo "venv fehlt" ; exit 1; }; }

fehler=0
pruefe() { [ -e "$1" ] || { echo "FEHLT: $1"; fehler=1; }; }
pruefe data/reference/fao_kontrolle_landuse_2026-10-01.csv
pruefe data/reference/fao_kontrolle_fbs_2026-11-23.csv
pruefe data/reference/fao_Land_Use_Definitions_FAOSTAT.xlsx
pruefe src/ci/loader/fao_land.py
pruefe src/ci/loader/fao_food.py
pruefe src/ci/agent/batch.py
python3 -c "import ci.agent.secretary, ci.agent.batch" 2>&1 | tail -3 | grep -q . && { echo "Import ci.agent.secretary/batch schlägt fehl (venv?)"; fehler=1; }
grep -q "HINTS_EXTRA" src/ci/agent/batch.py || { echo "HINTS_EXTRA fehlt in batch.py"; fehler=1; }
ls -d runs/*_sekretaer_faostat_leitfaden >/dev/null 2>&1 || { echo "FEHLT: Leitfaden-Lauf faostat"; fehler=1; }
if pgrep -f "ci\.agent\.(secretary|batch)" >/dev/null; then echo "Es läuft schon ein Sekretär-Lauf, nicht parallel starten."; fehler=1; fi
for q in FAO_FOOD FAO_FOOD_GRP FAO_LAND; do
  python3 -m ci.agent.batch "$q" --vorschau 2>&1 | grep -E "Indikatoren offen" | sed "s/^/Vorschau: /"
done
n_food=$(python3 -m ci.agent.batch FAO_FOOD --vorschau 2>&1 | grep -oE "^FAO_FOOD: [0-9]+" | grep -oE "[0-9]+$")
n_grp=$(python3 -m ci.agent.batch FAO_FOOD_GRP --vorschau 2>&1 | grep -oE "^FAO_FOOD_GRP: [0-9]+" | grep -oE "[0-9]+$")
[ "${n_food:-0}" -eq 3 ] || { echo "FAO_FOOD: ${n_food:-?} offene Codes (erwartet 3): Freigabe zurückgesetzt?"; fehler=1; }
[ "${n_grp:-0}" -eq 26 ] || { echo "FAO_FOOD_GRP: ${n_grp:-?} offene Codes (erwartet 26): Freigabe zurückgesetzt?"; fehler=1; }
[ "$fehler" -ne 0 ] && { echo "Vorprüfung NICHT ok, Abbruch (nichts gestartet)."; exit 1; }
echo "Vorprüfung ok."
[ -n "$TROCKEN" ] && { echo "TROCKEN: nichts gestartet."; exit 0; }
mkdir -p logs; touch "$MARKE"
echo "=== $(date '+%d.%m. %H:%M') Serie FAOSTAT-Metadaten startet (Grenze $GRENZE_USD USD)" | tee -a "$LOG"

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

metadaten FAO_FOOD 1.0
metadaten FAO_FOOD_GRP 1.5
metadaten FAO_LAND 1.0

echo | tee -a "$LOG"
echo "=== Zusammenfassung ($(date +%H:%M), Serie $(kosten_serie) USD rechnerisch)" | tee -a "$LOG"
for z in "${ERG[@]}"; do echo "$z" | tee -a "$LOG"; done
echo "Weiter mit:  python3 -m ci.agent.status   (dann review.py und apply.py je Lauf, review nie durch tee)" | tee -a "$LOG"
