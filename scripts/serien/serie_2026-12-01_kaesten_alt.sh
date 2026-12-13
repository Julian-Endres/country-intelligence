#!/usr/bin/env bash
# Sekretär-Serie 01.12.2026: neue Kästen (Kasten-Modus) für die sechs B2-Quellen, deren Kasten noch nach alter Regel
# (vor 27.11.) entstanden ist: FAO_LAND, EPR, GBIF, IGO, OPENMETEO, SAMAYO. Entwurf Claude 01.12.2026, Auftrag Julian 01.12.
# Alle sechs haben offene Datenprobleme (Grund für B2). Der Kasten soll den Stand ehrlich zeigen; die Probleme gehen
# als zu prüfende Vermutungen mit, damit die Vorsicht-Zeile sie nennt. Ob übertragen wird, entscheidet Julian danach.
# Wie B2-Serie und Energie-Serie: alte Vorsicht-Punkte als Vermutungen (dort ging keine Warnung verloren).
# Schreibt nichts in die DB, kein review/apply. Budget je Kasten 0,5 USD, Summe höchstens 3,0 USD (Erfahrung: 0,11–0,15 je Kasten).
#
# Start (Shell, Repo-Wurzel, venv aktiv):
#   TROCKEN=1 bash scripts/serien/serie_2026-12-01_kaesten_alt.sh   → nur Vorprüfung, startet nichts
#   caffeinate -i bash scripts/serien/serie_2026-12-01_kaesten_alt.sh 2>&1 | tee -a logs/sekretaer_serie_2026-12-01_kaesten_alt_konsole.log
export LC_ALL=C
cd "$(dirname "$0")/../.." || exit 1
LOG="logs/sekretaer_serie_2026-12-01_kaesten_alt.log"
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

kasten FAO_LAND fao_land_leitfaden "Stand der Daten (Abgleich FAO-Thread 30.11., prüfen): 29.552 von 134.130 DB-Werten weichen von der Rohdatei ab, 28.538 davon tragen das FAO-Flag I; der Loader src/ci/loader/fao_land.py lädt mit DO NOTHING und übernimmt FAO-Revisionen nicht; Neuladen ist geplant. Alter Kasten: FAO-Flags gehen beim Laden verloren (alle Werte A); Summen gehen nicht überall auf (Kanada: Landesfläche ≠ Land + Binnengewässer); WB AG.LND.FRST.ZS weicht teils um mehrere Prozentpunkte vom FAO-Waldanteil ab (Nigeria +4 bis +5)."
kasten EPR epr_leitfaden "Stand: Loader src/ci/loader/epr.py gesperrt (CI-172), EPR wird nach v1.0 neu aufgebaut (Entscheidung 24.11.), die drei EPR-Codes sind zurückgezogen. Alter Kasten: „ausgeschlossen“ zählte Irrelevant mit und ließ Self-exclusion weg (known_issues 37); „discriminated_share“ enthält auch Powerless; Gruppensummen können über 100 % liegen (Bangladesch 1971–2023: 100,7 %)."
kasten GBIF gbif_leitfaden "Stand: Die GBIF-Loader wurden am 29.11. aus dem Repo entfernt, GBIF wird neu aufgesetzt (CI-192); die Werte in der DB stammen aus dem alten Loader. Alter Kasten: „2024“ ist keine Jahreszahl, sondern die Gesamtsumme (ca. 11-fach höher als 2023); GBIF:reptiles zählt nur Schildkröten (Testudines); hohe Werte zeigen Meldeaktivität, nicht Artenvielfalt."
kasten IGO igo_leitfaden "Stand: Ladefehler CI-186 offen (Loader src/ci/loader/igo.py). Alter Kasten: n_observer ist immer 0 und n_memberships gleich n_full; jedes Paar steht nur einmal, daher sind die Werte für Länder mit hohem COW-Code (z. B. Nigeria, Japan) vermutlich zu niedrig; West-/Ostdeutschland 1945–1989 fehlen."
kasten OPENMETEO openmeteo_leitfaden "Alter Kasten: Sonnenschein steht in Sekunden, nicht Stunden (Metadaten-Einheit heute prüfen); nur 48 Länder (alphabetisch bis ca. C), mit Jahreslücken, also eine Teil-Ladung; ein Messpunkt je Land ist für große Länder nicht repräsentativ."
kasten SAMAYO samayo_leitfaden "Stand: Loader src/ci/loader/samayo/ gesperrt (CI-172); known_issues 40, 47, 48 prüfen. Alter Kasten: coastline_km enthält vermutlich Tausenderpunkte als Dezimalpunkt (Deutschland 2.389 statt 2 389 km, Faktor 1000); has_national_dish = 0 heißt „kein Eintrag in der Quelle“, nicht „kein Nationalgericht“; GBR wurde nach CI-172 teilweise gelöscht."

echo; echo "===== Zusammenfassung =====" | tee -a "$LOG"
for z in "${ERG[@]}"; do echo "$z" | tee -a "$LOG"; done
