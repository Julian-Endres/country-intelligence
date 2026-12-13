#!/usr/bin/env bash
# Sekretär-Serie 02.12.2026: IGO nach dem Neuladen (CI-186). Entwurf Claude 02.12.2026, von Julian zu prüfen.
# 1) neuer Kasten aus dem Leitfaden 2026-11-25_2121 (der Kasten vom 01.12. nennt CI-186 noch als offen)
# 2) Metadaten der 3 IGO-Codes per ci.agent.batch (Hinweis HINTS_EXTRA["IGO"] in src/ci/agent/batch.py: Befund behoben)
# Voraussetzung: igo.py --schreiben gelaufen (02.12. 20:07) und Migration 2026-12-02_igo_known_issues.sql mit COMMIT.
# Die Vorprüfung bricht ab, wenn n_observer noch überall 0 ist oder die drei known_issues fehlen.
# Schreibt nichts in die DB, kein review, kein apply. Der Agent liest nur als ci_agent_readonly, Ergebnisse nur in runs/.
#
# Start (Shell, Repo-Wurzel):   TROCKEN=1 bash scripts/serien/serie_2026-12-02_igo.sh
#                               caffeinate -is bash scripts/serien/serie_2026-12-02_igo.sh 2>&1 | tee -a logs/sekretaer_serie_2026-12-02_igo_konsole.log
# Erwartet rund 0,8 USD (Schätzung: IGO-Kasten 01.12. und Metadaten 25.11. je rund 0,4 USD). Gesamtgrenze GRENZE_USD (Standard 2.0).
export LC_ALL=C
cd "$(dirname "$0")/../.." || exit 1
LOG="logs/sekretaer_serie_2026-12-02_igo.log"
[ -n "$TROCKEN" ] && LOG=/dev/null
OUT="runs"
GRENZE_USD="${GRENZE_USD:-2.0}"
MARKE="logs/.serie_2026-12-02_igo.start"
LEITFADEN="2026-11-25_2121_sekretaer_igo_leitfaden"
declare -a ERG=()

[ -z "$VIRTUAL_ENV" ] && { [ -f venv/bin/activate ] && source venv/bin/activate || { echo "venv fehlt"; exit 1; }; }

# --- Vorprüfung (nichts still schlucken) ---
fehler=0
[ -f "$OUT/$LEITFADEN/leitfaden.md" ] || { echo "FEHLT: $OUT/$LEITFADEN/leitfaden.md"; fehler=1; }
[ -f data/raw/igo/v3/state_year_formatv3.csv ] || { echo "FEHLT: data/raw/igo/v3/state_year_formatv3.csv"; fehler=1; }
grep -q '"IGO":' src/ci/agent/batch.py || { echo "HINTS_EXTRA[\"IGO\"] fehlt in batch.py"; fehler=1; }
python3 -c "import ci.agent.secretary, ci.agent.batch" 2>&1 | tail -3 | grep -q . && { echo "Import ci.agent.secretary/batch schlägt fehl (venv?)"; fehler=1; }
if pgrep -f "ci\.agent\.(secretary|batch)" >/dev/null; then echo "Es läuft schon ein Sekretär-Lauf, nicht parallel starten."; fehler=1; fi
roh=$(bash scripts/db_lesen.sh "SELECT 'STAND ' || (SELECT count(*) FROM indicators WHERE indicator_code = 'IGO:n_observer' AND value > 0) || ' ' || (SELECT count(*) FROM known_issues WHERE title LIKE 'IGO: %') AS s" 2>&1)
stand=$(echo "$roh" | grep -oE "STAND [0-9]+ [0-9]+" | cut -d' ' -f2-)
[ -n "$stand" ] || echo "DB-Abfrage gescheitert: $roh"
echo "DB: n_observer > 0 / known_issues IGO: ${stand:-?}"
read -r n_obs n_ki <<< "$stand"
[[ "$n_obs" =~ ^[0-9]+$ ]] && [ "$n_obs" -gt 0 ] || { echo "IGO:n_observer überall 0 oder Abfrage gescheitert: Loader neu gelaufen?"; fehler=1; }
[ "$n_ki" = "3" ] || { echo "known_issues 'IGO: …': ${n_ki:-?} statt 3 – Migration mit COMMIT gelaufen?"; fehler=1; }
python3 -m ci.agent.batch IGO --vorschau 2>&1 | grep -E "Indikatoren offen|^IGO" | sed "s/^/Vorschau: /"
[ "$fehler" -ne 0 ] && { echo "Vorprüfung NICHT ok, Abbruch (nichts gestartet)."; exit 1; }
echo "Vorprüfung ok."
[ -n "$TROCKEN" ] && { echo "TROCKEN: nichts gestartet."; exit 0; }
mkdir -p logs; touch "$MARKE"
echo "=== $(date '+%d.%m. %H:%M') Serie IGO startet (Grenze $GRENZE_USD USD)" | tee -a "$LOG"

kasten_ok() {  # $1 Lauf: regulär fertig, Wer-Zeile IGO, Auto-Prüfung kasten.md ❌ 0
  [ -n "$1" ] && [ -f "$1/kasten.md" ] && grep -q "Status: success" "$1/protokoll.md" 2>/dev/null \
    && grep -qE '^Wer: `IGO`' "$1/kasten.md" \
    && awk '/^## kasten.md/{f=1;next} f && /❌/{print; exit}' "$1/pruefung.md" 2>/dev/null | grep -q "❌ 0 "
}

kosten_serie() {
  find "$OUT" -maxdepth 2 -name protokoll.md -newer "$MARKE" -print0 2>/dev/null \
    | xargs -0 grep -h -o 'Kosten (rechnerisch): [0-9.]*' | LC_ALL=C awk '{s+=$3} END{printf "%.2f", s+0}'
}
grenze_erreicht() { LC_ALL=C awk -v k="$(kosten_serie)" -v g="$GRENZE_USD" 'BEGIN{exit !(k>=g)}'; }

Z="Die Punkte unter 'Alter Kasten' stammen aus dem Kasten vom 01.12. (vor dem Neuladen) und sind Vermutungen: jeden per Abfrage oder Rohdatei prüfen, gültige behalten, erledigte streichen. Zahlen bei uns nur aus Abfragen dieses Laufs."
H="Stand: Ladefehler CI-186 BEHOBEN. Der Loader src/ci/loader/igo.py lädt seit 02.12.2026 aus der Länder-Jahr-Datei data/raw/igo/v3/state_year_formatv3.csv (Codebook 3.0b): n_full = Code 1, n_observer = assoziiert (2) und Beobachter (3), n_memberships = Summe, -9 zählt nicht (Untergrenze). Historische Staaten verworfen (listen/IGO.csv), Deutschland ohne Werte 1955-1989. Die drei known_issues 'IGO: ...' lesen. Für Stichproben die Länder-Jahr-Datei lesen, nicht die Dyaden-Datei (1,3 GB). Alter Kasten: n_observer ist immer 0 und n_memberships gleich n_full. Deutschland hat 1946-1989 keine Werte. Ladefehler CI-186 offen."

# 1) Kasten
if grenze_erreicht; then ERG+=("igo_kasten: NICHT gestartet, Grenze erreicht"); else
  echo "=== $(date +%H:%M) Kasten igo_kasten aus $LEITFADEN" | tee -a "$LOG"
  python3 -m ci.agent.secretary "IGO. $Z $H" --thema igo_kasten --kasten-aus "$LEITFADEN" --praefix IGO \
    --budget 0.6 --max-turns 40 2>&1 | tee -a "$LOG"
  last=$(ls -d "$OUT"/*_sekretaer_igo_kasten 2>/dev/null | sort | tail -1)
  if kasten_ok "$last"; then ERG+=("igo_kasten: Kasten ok ($(basename "$last"))")
  else ERG+=("igo_kasten: Kasten NICHT sauber – pruefung.md ansehen ($(basename "${last:-kein Lauf}"))"); fi
fi

# 2) Metadaten
if grenze_erreicht; then ERG+=("IGO Metadaten: NICHT gestartet, Grenze erreicht (bisher $(kosten_serie))"); else
  echo "=== $(date +%H:%M) Metadaten IGO (Serie bisher $(kosten_serie) USD)" | tee -a "$LOG"
  python3 -m ci.agent.batch IGO --paket 40 --anzahl 1 --budget 1.0 2>&1 | tee -a "$LOG"; rc=${PIPESTATUS[0]}
  ERG+=("IGO Metadaten: batch Exit $rc")
fi

echo | tee -a "$LOG"
echo "=== Zusammenfassung ($(date +%H:%M), Serie $(kosten_serie) USD rechnerisch)" | tee -a "$LOG"
for z in "${ERG[@]}"; do echo "$z" | tee -a "$LOG"; done
echo "Weiter mit:  python3 -m ci.agent.status   (dann review.py und apply.py je Lauf, review nie durch tee)" | tee -a "$LOG"
