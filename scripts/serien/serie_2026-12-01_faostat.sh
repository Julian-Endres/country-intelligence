#!/usr/bin/env bash
# Sekretär-Serie 01.12.2026: FAOSTAT als Sammelquelle (Entwurf Claude 01.12.2026, von Julian zu prüfen).
# Ein Leitfaden FAOSTAT (Land Use und Food Balances getrennt in den Abschnitten, gemeinsame Teile zusammen),
# danach die Kästen für die drei Präfixe FAO_LAND (kommt aus dem Leitfaden-Lauf selbst), FAO_FOOD und FAO_FOOD_GRP
# (Kasten-Modus), danach die Metadaten für FAO_LAND (13 Codes, noch ohne Beschreibung; FAO_FOOD und FAO_FOOD_GRP sind
# seit 19.11. beschrieben und werden danach gesondert angepasst).
# Warum jetzt: alle drei Quellen sind seit 01.12.2026 neu geladen (FAO_LAND 2026-10-01, Food Balances 2026-11-23;
# Gegenprobe-Trockenlauf: alles gleich), Regel 29.11.: Quelle erst nach dem Neuladen beschreiben.
# Der Lauf nutzt die kleinen Kontrolltabellen data/reference/fao_kontrolle_*.csv (aus den Zips gezogen, BOL DEU USA JPN NGA),
# weil der Agent Dateien über 50 MB nicht auswerten kann (Regel Sekretär, Fall UCDP 23.11.).
# Schreibt nichts in die DB, kein apply, kein review. Der Agent liest nur als ci_agent_readonly, Ergebnisse nur in runs/.
# Der FAO_LAND-Kasten vom 01.12. 11:41 (runs/..._fao_land_kasten) beruht auf dem Stand VOR dem Neuladen und ist veraltet.
#
# Start (Shell, Repo-Wurzel):   TROCKEN=1 bash scripts/serien/serie_2026-12-01_faostat.sh      (nur Vorprüfung, startet nichts)
#                               caffeinate -is bash scripts/serien/serie_2026-12-01_faostat.sh 2>&1 | tee -a logs/sekretaer_serie_2026-12-01_faostat_konsole.log
# Wiederanlauf am Nutzungslimit: Lauf verwerfen, 40 min warten, höchstens 3 Versuche. Gesamtgrenze: GRENZE_USD (Standard 4.0,
# rechnerisch, aus den Protokollen der Läufe dieser Serie); danach startet kein weiterer Lauf. Erwartet rund 2,3 USD (Schätzung).
# NICHT parallel zu einer anderen Serie starten (die Vorprüfung bricht ab, wenn ein Sekretär-Lauf läuft).
export LC_ALL=C
cd "$(dirname "$0")/../.." || exit 1
LOG="logs/sekretaer_serie_2026-12-01_faostat.log"
[ -n "$TROCKEN" ] && LOG=/dev/null
OUT="runs"
WARTE_MIN=40
GRENZE_USD="${GRENZE_USD:-4.0}"
MARKE="logs/.serie_2026-12-01_faostat.start"
declare -a ERG=()

[ -z "$VIRTUAL_ENV" ] && { [ -f venv/bin/activate ] && source venv/bin/activate || { echo "venv fehlt" ; exit 1; }; }

# --- Vorprüfung (nichts still schlucken) ---
fehler=0
pruefe() { [ -e "$1" ] || { echo "FEHLT: $1"; fehler=1; }; }
pruefe data/raw/fao_land/2026-10-01/Inputs_LandUse_E_All_Data_Normalized.zip
pruefe data/raw/fao_food/2026-11-23/fao_food.zip
pruefe data/reference/fao_kontrolle_landuse_2026-10-01.csv
pruefe data/reference/fao_kontrolle_fbs_2026-11-23.csv
pruefe data/reference/fao_Land_Use_Definitions_FAOSTAT.xlsx
pruefe data/reference/fao_obs_status_codes_v4.txt
pruefe data/reference/fao_fbs_handbook_fac361c7.txt
pruefe src/ci/loader/fao_land.py
pruefe src/ci/loader/fao_food.py
pruefe src/ci/gemeinsam/laender/listen/FAOSTAT.csv
pruefe runs/2026-11-25_2131_sekretaer_fao_land_leitfaden/leitfaden.md
pruefe runs/2026-11-19_1242_sekretaer_fao_food_leitfaden/leitfaden.md
pruefe src/ci/agent/secretary.py
pruefe src/ci/agent/batch.py
python3 -c "import ci.agent.secretary, ci.agent.batch" 2>&1 | tail -3 | grep -q . && { echo "Import ci.agent.secretary/batch schlägt fehl (venv?)"; fehler=1; }
if pgrep -f "ci\.agent\.(secretary|batch)" >/dev/null; then echo "Es läuft schon ein Sekretär-Lauf, nicht parallel starten."; fehler=1; fi
[ "$fehler" -ne 0 ] && { echo "Vorprüfung NICHT ok, Abbruch (nichts gestartet)."; exit 1; }
echo "Vorprüfung ok."
[ -n "$TROCKEN" ] && { echo "TROCKEN: nichts gestartet."; exit 0; }
mkdir -p logs; touch "$MARKE"
echo "=== $(date '+%d.%m. %H:%M') Serie FAOSTAT startet (Grenze $GRENZE_USD USD)" | tee -a "$LOG"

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

kasten() {  # $1 Präfix, $2 Thema des Leitfadens (faostat_leitfaden), $3 Zusatz zum Auftrag, Thema je Präfix: faostat_<präfix>_kasten
  local p="$1" quelle t d v last low
  low=$(echo "$p" | tr 'A-Z' 'a-z')
  t="faostat_${low}_kasten"
  for d in $(ls -d "$OUT"/*_sekretaer_"$t" 2>/dev/null | sort -r); do
    if kasten_ok "$d" "$p" && ! grep -q '"status": "verworfen"' "$d/status.json"; then
      ERG+=("$t: schon sauber ($(basename "$d")), nicht neu geschrieben"); return 0; fi
  done
  quelle=$(ok_leitfaden "$2")
  if [ -z "$quelle" ]; then ERG+=("$t: KEIN fertiger Leitfaden-Lauf für $2 gefunden"); return 1; fi
  for v in 1 2 3; do
    if grenze_erreicht; then ERG+=("$t: NICHT gestartet, Gesamtgrenze $GRENZE_USD USD erreicht (bisher $(kosten_serie))"); return 1; fi
    echo "=== $(date +%H:%M) Kasten $t aus $(basename "$quelle") (Versuch $v, Serie bisher $(kosten_serie) USD)" | tee -a "$LOG"
    python3 -m ci.agent.secretary "$p. ${3:-}" --thema "$t" --kasten-aus "$(basename "$quelle")" --praefix "$p" \
      --budget 0.5 --max-turns 40 2>&1 | tee -a "$LOG"
    last=$(ls -d "$OUT"/*_sekretaer_"$t" 2>/dev/null | sort | tail -1)
    if limit_abbruch "$last" && [ "$v" -lt 3 ]; then verwerfen_und_warten "$last"; else break; fi
  done
  if kasten_ok "$last" "$p"; then ERG+=("$t: Kasten ok ($(basename "$last"))"); return 0; fi
  ERG+=("$t: Kasten NICHT sauber – pruefung.md ansehen ($(basename "${last:-kein Lauf}"))"); return 1
}

G="Schreibe den Quellen-Leitfaden (leitfaden.md und leitfaden_belege.md), kasten.md und befunde.md mit Länder-Stichprobe DB gegen Rohdatei für BOL, DEU, USA, JPN, NGA (wo vorhanden; je Code mindestens zwei Land-Jahre, Abweichungen mit Größe nennen). Keine metadata.sql. Lies zuerst den Loader (read_text mit Pfad ab Repo-Wurzel, src/ci/loader/...), damit du weißt, was genau geladen und gerechnet wurde, und prüf per sql_query, welche Codes, Jahre (time_period) und wie viele Länder in der DB stehen. Prüf auch die Rohdaten selbst: Stand/Version, Zeilen und Spalten, ob der Loader-Pfad zur Datei passt, auffällige Werte. Excel-Dateien mit table_to_text lesen. Kann eine Datei nicht gelesen werden oder fehlt sie, ist das ein Befund in befunde.md, kein Grund zu raten. Methodik nur mit Beleg (Datei und Zeile oder abgerufene URL), nicht aus dem Gedächtnis; was nicht belegt ist, als offen markieren. Belege außerhalb des Referenzordners mit Pfad ab Repo-Wurzel angeben. Abschnitt 7: ein Steckbrief je DB-Code mit dem Wortlaut der Quelle, soweit belegt. Zustand bei uns nur aus Abfragen dieses Laufs, nie aus Dokumentation; known_issues zu FAO_LAND, FAO_FOOD und FAO_FOOD_GRP (source_id 36, 38, 50) per sql_query lesen und den heutigen Stand dagegen prüfen."

AUFTRAG="FAOSTAT als Sammelquelle: ein Leitfaden für die Statistikdatenbank FAOSTAT der FAO. Drei Präfixe laden zwei Datensätze: (a) FAO_LAND = Domäne Land Use (RL), 13 Codes (country_area, land_area, agricultural_land, cropland, arable_land, permanent_crops, pastures, forest_land, primary_forest, nat_regen_forest, planted_forest, other_land, inland_waters), Einheit 1000 ha. (b) FAO_FOOD = Domäne Food Balances (FBS), Item 'Grand Total', 3 Codes (kcal_per_capita, protein_per_capita, fat_per_capita). (c) FAO_FOOD_GRP = dieselbe Domäne FBS, 26 Codes für Lebensmittelgruppen, Element 'Food supply quantity (kg/capita/yr)'. Loader: src/ci/loader/fao_land.py und src/ci/loader/fao_food.py (beide seit 01.12.2026 neu: Länder über das Länder-Modul und die Liste src/ci/gemeinsam/laender/listen/FAOSTAT.csv, FAO-Flags nach obs_status, bei Food Balances Item Codes statt Namen). Rohdateien: data/raw/fao_land/2026-10-01/Inputs_LandUse_E_All_Data_Normalized.zip und data/raw/fao_food/2026-11-23/fao_food.zip. Die Zips nicht öffnen (zu groß); nimm die kleinen Kontrolltabellen data/reference/fao_kontrolle_landuse_2026-10-01.csv und data/reference/fao_kontrolle_fbs_2026-11-23.csv, direkt aus den Zips gezogen, mit BOL, DEU, USA, JPN und NGA je Wert, Flag und FAO-Item. Vorhandene Belege in data/reference: fao_Land_Use_Definitions_FAOSTAT.xlsx (mit table_to_text lesen), fao_land_use_statistics_indicators.txt, fao_land_statistics_2000_2021.txt, faostat_analytical_brief_107.txt, fao_obs_status_codes_v4.txt, fao_fbs_doc_cb27093b.txt, fao_fbs_handbook_fac361c7.txt. Ältere Leitfäden zu den beiden Datensätzen: runs/2026-11-25_2131_sekretaer_fao_land_leitfaden/ und runs/2026-11-19_1242_sekretaer_fao_food_leitfaden/ (leitfaden.md, leitfaden_belege.md, befunde.md). Lies sie als Material, übernimm aber nichts, was du nicht neu belegst (ihr Stand ist November, Food Balances damals Ausgabe Oktober 2025, 2010 bis 2023, ohne Flags). AUFBAU: ein gemeinsamer Leitfaden FAOSTAT in den 12 vorgeschriebenen Abschnitten. Wo sich die Datensätze unterscheiden (Abschnitte 4, 5, 6, 7, 9, 11), je ein Unterabschnitt '### Land Use (RL)' und '### Food Balances (FBS)', damit man sie getrennt verstehen kann; die Abschnitte 1, 2, 3, 8, 10 und 12 gelten gemeinsam. Abschnitt 7: für Land Use ein Steckbrief je Code (13), für Food Balances Gesamt ein Steckbrief je Code (3), für die Lebensmittelgruppen eine Tabelle mit allen 26 Codes (Code, FAO-Item mit Item Code, was enthalten ist) und Steckbriefe nur für Fisch (die FAO hat 'Fish, Seafood' in der Ausgabe vom 23.11.2026 in 'Aquatic Animals' umbenannt, Item Code 2960), für Eier und Milch (Gruppe und Einzelposten haben verschiedene Item Codes) und für Fleisch (Gesamtgruppe und Teilgruppen). PFLICHTFRAGEN LAND USE: (1) Definition je Element wörtlich. (2) Hierarchie und Summen: Cropland = Acker plus Dauerkulturen? Landwirtschaft = Cropland plus Weide? Land area = Landwirtschaft plus Wald plus Sonstige? Mit der Kontrolltabelle und sql_query belegen. (3) Flags A, E, I und X: Bedeutung laut fao_obs_status_codes_v4.txt, Anteile in der Kontrolltabelle und in der DB (obs_status bei uns jetzt das FAO-Flag). (4) Länder: Aggregate und historische Einheiten (48 Einträge in FAOSTAT.csv), die China-Summe 159 gegenüber Festland, Hongkong, Macau und Taiwan, Nachfolgestaaten beginnen erst mit der Unabhängigkeit. (5) Wald: FRA-Takt, Interpolation, was 2021 bis 2025 ist. (6) Revisionen: Die FAO hat Werte seit der ersten Ladung im Mai überarbeitet (29.553 von 134.130 Werten, meist Flag I). PFLICHTFRAGEN FOOD BALANCES: (1) Methodik: Versorgungsbilanz aus Produktion, Handel, Lagerveränderung und Verwendung, Bevölkerungsbasis, 'food supply' misst das Angebot, nicht den Verzehr. (2) Items: Die Gruppen überschneiden sich (Cereals enthält Rice, Wheat, Maize; Meat enthält Beef, Pork, Poultry, Mutton; Alcoholic Beverages enthält Wine und Beer), deshalb dürfen die 26 Gruppen nicht addiert werden; belegen und als Fallstrick nennen. (3) 'Grand Total' und die Kalorien: was ist enthalten. (4) Zeitraum: Unser Datensatz beginnt 2010 (neue Methodik; die ältere Reihe ab 1961 ist ein anderer FAOSTAT-Datensatz, den wir nicht laden), die Ausgabe vom 23.11.2026 reicht bis 2024. (5) Flags: alle Werte E, was das heißt. (6) Länder: welche in der Ausgabe fehlen (Burundi, Zentralafrikanische Republik, Singapur, Somalia, Südsudan; die Seychellen fehlen seit dieser Ausgabe, Nicaragua 2023) und was sich gegenüber der Ausgabe vom 14.10.2025 geändert hat (nur mit Beleg). GEMEINSAM: Lizenz und Zitierweise nur mit Beleg von einer offiziellen FAO-Seite; Update-Rhythmus der FAO mit Beleg; Verwandte Quellen laut Selbstbeschreibung der FAO, per sql_query prüfen, was Julian schon hat (z. B. der Weltbank-Waldanteil AG.LND.FRST.ZS gegen FAO_LAND:forest_land, kurz). kasten.md nur für das Präfix FAO_LAND schreiben; die Kästen für FAO_FOOD und FAO_FOOD_GRP folgen in eigenen Läufen aus diesem Leitfaden. befunde.md mit der Länder-Stichprobe DB gegen die Kontrolltabellen für alle drei Präfixe (BOL, DEU, USA, JPN, NGA; je Code mindestens zwei Land-Jahre); die DB sollte seit dem Neuladen am 01.12.2026 gleich der Datei sein, jede Abweichung ist ein Befund. Keine metadata.sql."

# --- Leitfaden FAOSTAT (+ Kasten FAO_LAND aus demselben Lauf), dann Kästen FAO_FOOD und FAO_FOOD_GRP, dann Metadaten FAO_LAND ---
leitfaden faostat FAO_LAND 2.0 "$AUFTRAG"
kasten FAO_FOOD faostat_leitfaden "Gemeint ist der Datensatz Food Balances, Item Grand Total (3 Codes). Die Datei der Ausgabe 23.11.2026 ist seit 01.12.2026 geladen."
kasten FAO_FOOD_GRP faostat_leitfaden "Gemeint ist der Datensatz Food Balances, 26 Lebensmittelgruppen (kg je Kopf und Jahr). Die Gruppen überschneiden sich und dürfen nicht addiert werden; Fisch heißt seit der Ausgabe 23.11.2026 bei der FAO Aquatic Animals."
[ -n "$(ok_leitfaden faostat_leitfaden)" ] && metadaten FAO_LAND 1.0

echo; echo "===== Zusammenfassung ($(date '+%d.%m. %H:%M')) =====" | tee -a "$LOG"
for z in "${ERG[@]}"; do echo "$z" | tee -a "$LOG"; done
echo "Rechnerische Kosten der Serie: $(kosten_serie) USD (Grenze $GRENZE_USD)" | tee -a "$LOG"
echo "Danach: python3 -m ci.agent.status; Leitfaden, Kästen (Vorsicht-Zeile) und befunde.md lesen, dann review.py und apply.py." | tee -a "$LOG"
