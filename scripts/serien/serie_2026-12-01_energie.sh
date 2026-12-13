#!/usr/bin/env bash
# Sekretär-Serie 01.12.2026: neue Kästen (Kasten-Modus) für EMBER und EIA. Entwurf Claude 01.12.2026, von Julian zu prüfen.
# Anlass: Entscheidung Julian 01.12. „1 erstmal“ = Energie je Urheber eine Seite (EI, EMBER, EIA), OWID Energy ist Bezugsweg.
#   EI ist schon übertragen (Kasten 28.11. nach der Regel vom 27.11.). EMBER und EIA haben Kästen vom 26.11. (vor der Regel).
# Bereit-Prüfung (Standard Schritt 1): DB gegen data/reference/owid-energy-data.csv am 01.12. (Claude, ci_agent_readonly):
#   EI 57.785, EMBER 25.716, EIA 10.267 Werte gleich, 0 abweichend, 0 nur DB, 0 nur Datei. Loader src/ci/loader/owid/energy.py nicht gesperrt.
# Wie die Serie vom 30.11./01.12. (B2): alte Vorsicht-Punkte gehen als zu prüfende Vermutungen mit (keine Warnung ging dort verloren).
# Schreibt nichts in die DB, kein review/apply. Budget je Kasten 0,5 USD, Summe höchstens 1,0 USD (Erfahrung B2: 0,11–0,15 USD je Kasten).
#
# Start (Shell, Repo-Wurzel, venv aktiv):
#   TROCKEN=1 bash scripts/serien/serie_2026-12-01_energie.sh   → nur Vorprüfung, startet nichts
#   caffeinate -i bash scripts/serien/serie_2026-12-01_energie.sh 2>&1 | tee -a logs/sekretaer_serie_2026-12-01_energie_konsole.log
export LC_ALL=C
cd "$(dirname "$0")/../.." || exit 1
LOG="logs/sekretaer_serie_2026-12-01_energie.log"
[ -n "$TROCKEN" ] && LOG=/dev/null   # Trockenlauf schreibt nichts ins Serien-Log (Fall 30.11.: Log enthielt nur den Trockenlauf)
OUT="runs"
WARTE_MIN=40
declare -a ERG=()

[ -z "$VIRTUAL_ENV" ] && { [ -f venv/bin/activate ] && source venv/bin/activate || { echo "venv fehlt"; exit 1; }; }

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

kasten() {  # $1 Präfix, $2 Thema des Leitfadens (z. B. ghi_leitfaden), $3 Zusatz zum Auftrag
  local p="$1" quelle t d v last
  t="$(echo "$2" | sed 's/_leitfaden$//')_kasten"
  for d in $(ls -d "$OUT"/*_sekretaer_"$t" 2>/dev/null | sort -r); do
    if kasten_ok "$d" "$p" && ! grep -q '"status": "verworfen"' "$d/status.json"; then
      ERG+=("$t: schon sauber ($(basename "$d")), nicht neu geschrieben"); return 0; fi
  done
  quelle=$(ok_leitfaden "$2")
  if [ -z "$quelle" ]; then ERG+=("$t: KEIN fertiger Leitfaden-Lauf für $2 gefunden"); return 1; fi
  if [ -n "$TROCKEN" ]; then ERG+=("$t: würde laufen aus $(basename "$quelle")"); return 0; fi
  for v in 1 2 3; do
    echo "=== $(date +%H:%M) Kasten $t aus $(basename "$quelle") (Versuch $v)" | tee -a "$LOG"
    python3 -m ci.agent.secretary "$p. $Z ${3:-}" --thema "$t" --kasten-aus "$(basename "$quelle")" --praefix "$p" \
      --budget 0.5 --max-turns 40 2>&1 | tee -a "$LOG"
    last=$(ls -d "$OUT"/*_sekretaer_"$t" 2>/dev/null | sort | tail -1)
    if limit_abbruch "$last" && [ "$v" -lt 3 ]; then verwerfen_und_warten "$last"; else break; fi
  done
  if kasten_ok "$last" "$p"; then ERG+=("$t: Kasten ok ($(basename "$last"))"); return 0; fi
  ERG+=("$t: Kasten NICHT sauber – pruefung.md ansehen ($(basename "$last"))"); return 1
}

# --- Vorprüfung (nichts still schlucken) ---
fehler=0
python3 -c "import ci.agent.secretary" 2>&1 | grep -q . && { echo "Import ci.agent.secretary schlägt fehl (venv?)"; fehler=1; }
if pgrep -f "ci\.agent\.(secretary|batch)" >/dev/null; then echo "Es läuft schon ein Sekretär-Lauf, nicht parallel starten."; fehler=1; fi
[ "$fehler" -eq 0 ] || exit 1

# Gemeinsamer Zusatz: was der Kasten-Tausch vom 30.11. gelehrt hat
Z="Die Punkte unter 'Alter Kasten' stammen aus dem Kasten vom 25./26.11. und sind Vermutungen: jeden per Abfrage oder Rohdatei prüfen, gültige behalten (wichtige Fallstricke nicht weglassen), erledigte streichen. Zahlen bei uns nur aus Abfragen dieses Laufs."

kasten EMBER ember_leitfaden "Bezugsweg OWID Energy nennen (Entscheidung 01.12.: Seite je Urheber). Alter Kasten: Anteil an der Erzeugung, nicht am Verbrauch (Importe fehlen); vor 2000 stammen Werte laut Codebook evtl. vom Energy Institute, nicht von Ember (nicht belegt); der Loader aktualisiert vorhandene Werte nie (ON CONFLICT DO NOTHING in src/ci/loader/owid/energy.py)."
kasten EIA eia_leitfaden "Bezugsweg OWID Energy nennen (Entscheidung 01.12.: Seite je Urheber). Alter Kasten: die Reihe energy_per_capita mischt zwei Urheber (EIA, EI); 2024 nur für 79 Länder; 178 Nullwerte bei 9 Ländern; Kosovo fehlt, weil die OWID-Zeile keinen ISO-Code hat."

echo; echo "===== Zusammenfassung =====" | tee -a "$LOG"
for z in "${ERG[@]}"; do echo "$z" | tee -a "$LOG"; done
