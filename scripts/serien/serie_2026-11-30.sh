#!/usr/bin/env bash
# Sekretär-Nachtserie 30.11.2026, Start 01:30 (Entwurf Claude 29.11.2026, von Julian zu prüfen).
# Leitfaden + Kasten (ein Lauf je Quelle, kein metadata.sql) für COLDAT, MARPOR, DASID. Reihenfolge nach Risiko:
# COLDAT (CSV 58 KB), MARPOR (CSV 3,5 MB), DASID (ZIP, der Agent kann es nicht lesen; Rohdaten-Stichprobe wird Befund).
# Schreibt nichts in die DB, kein apply, kein review. Der Agent liest nur als ci_agent_readonly, Ergebnisse nur in runs/.
# Länderzuordnung: Die Loader COLDAT und MARPOR sind seit CI-172 gesperrt (Fuzzy-Zuordnung). Die Leitfäden dokumentieren
# deshalb den Ist-Stand, keine Entscheidung. Metadaten (Indikator-Beschreibungen) gibt es für diese Tabellen-Quellen nicht.
#
# Start (Shell, Repo-Wurzel):   TROCKEN=1 bash scripts/serien/serie_2026-11-30.sh     (nur Wartezeit und Vorprüfung, startet nichts)
#                               caffeinate -is bash scripts/serien/serie_2026-11-30.sh | tee -a logs/sekretaer_serie_2026-11-30_konsole.log
# Das Skript wartet selbst bis START_UM (Standard 01:30; anderes: START_UM=02:15 ...). Mac am Netzteil, Deckel offen.
# Wiederanlauf am Nutzungslimit: Lauf verwerfen, 40 min warten, höchstens 3 Versuche. Gesamtgrenze: GRENZE_USD (Standard 2.5,
# rechnerisch, aus den Protokollen der Läufe dieser Serie); danach startet kein weiterer Lauf.
# NICHT parallel zu einer anderen Serie starten.
cd "$(dirname "$0")/../.." || exit 1
LOG="logs/sekretaer_serie_2026-11-30.log"
OUT="runs"
WARTE_MIN=40
START_UM="${START_UM:-01:30}"
GRENZE_USD="${GRENZE_USD:-2.5}"
MARKE="logs/.serie_2026-11-30.start"
declare -a ERG=()

[ -z "$VIRTUAL_ENV" ] && { [ -f venv/bin/activate ] && source venv/bin/activate || { echo "venv fehlt" ; exit 1; }; }

# --- Vorprüfung: alles, was die Serie braucht, vor dem Warten prüfen (nichts still schlucken) ---
fehler=0
pruefe() { [ -e "$1" ] || { echo "FEHLT: $1"; fehler=1; }; }
pruefe data/raw/coldat; pruefe data/raw/marpor; pruefe data/raw/dasid
pruefe src/ci/loader/coldat.py; pruefe src/ci/loader/marpor.py; pruefe src/ci/loader/dasid.py
pruefe src/ci/agent/secretary.py
python3 -c "import ci.agent.secretary" 2>&1 | tail -3 | grep -q . && { echo "Import ci.agent.secretary schlägt fehl (venv?)"; fehler=1; }
if pgrep -f "ci\.agent\.(secretary|batch)" >/dev/null; then echo "Es läuft schon ein Sekretär-Lauf, nicht parallel starten."; fehler=1; fi
[ "$fehler" -ne 0 ] && { echo "Vorprüfung NICHT ok, Abbruch (nichts gestartet)."; exit 1; }
echo "Vorprüfung ok."

# --- Warten bis START_UM (macOS: date -j -f); Mitternacht: liegt das Ziel heute schon hinter uns, gilt morgen ---
jetzt=$(date +%s)
ziel=$(date -j -f "%Y-%m-%d %H:%M:%S" "$(date +%F) $START_UM:00" +%s) || { echo "START_UM '$START_UM' nicht lesbar (HH:MM)"; exit 1; }
[ "$ziel" -le "$jetzt" ] && ziel=$((ziel + 86400))
diff=$((ziel - jetzt))
echo "Jetzt $(date '+%d.%m. %H:%M'), Start $(date -j -f %s "$ziel" '+%d.%m. %H:%M') (in $((diff/3600)) h $((diff%3600/60)) min)."
if [ "$diff" -gt 43200 ]; then echo "Wartezeit über 12 h: wahrscheinlich falsche Uhrzeit. Abbruch."; exit 1; fi
[ -n "$TROCKEN" ] && { echo "TROCKEN: nichts gestartet."; exit 0; }
mkdir -p logs; touch "$MARKE"
echo "=== $(date '+%d.%m. %H:%M') Serie wartet bis $START_UM" | tee -a "$LOG"
sleep "$diff"
touch "$MARKE"
echo "=== $(date '+%d.%m. %H:%M') Serie startet" | tee -a "$LOG"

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

G="Schreibe den Quellen-Leitfaden (leitfaden.md und leitfaden_belege.md), kasten.md und befunde.md mit Länder-Stichprobe DB gegen Rohdatei für BOL, DEU, USA, JPN, NGA (wo vorhanden; je Code mindestens zwei Land-Jahre, Abweichungen mit Größe nennen). Keine metadata.sql. Lies zuerst den Loader (read_text mit Pfad ab Repo-Wurzel, src/ci/loader/...), damit du weißt, was genau geladen und gerechnet wurde, und prüf per sql_query, welche Zeilen, Jahre und wie viele Länder in der DB stehen. Prüf auch die Rohdaten selbst: Stand/Version, Zeilen und Spalten, ob der Loader-Pfad zur Datei passt, auffällige Werte. Excel-Dateien mit table_to_text lesen. Kann eine Datei nicht gelesen werden (zum Beispiel eine ZIP-Datei) oder fehlt sie, ist das ein Befund in befunde.md, kein Grund zu raten; die Länder-Stichprobe gegen die Rohdatei entfällt dann und wird als nicht möglich ausgewiesen. Methodik nur mit Beleg (Datei und Zeile oder abgerufene URL), nicht aus dem Gedächtnis; was nicht belegt ist, als offen markieren. Belege außerhalb des Referenzordners mit Pfad ab Repo-Wurzel angeben. Abschnitt 7: statt Indikator-Steckbriefen eine Beschreibung der Tabelle (Spalten, Schlüssel, Bedeutung der Werte mit Wortlaut der Quelle, soweit belegt). Zustand bei uns nur aus Abfragen dieses Laufs, nie aus Dokumentation. Prüf per sql_query, ob die DB-Tabelle zu den Rohdaten passt (Zeilenzahl, Länder, Zeitraum) und ob die Länderzuordnung des Loaders (Code lesen) Zeilen verwirft oder falsch zuordnet; der Loader kann laut Kopf gesperrt sein (CI-172). Das gehört in die Zeile Vorsicht im Kasten."

# --- Aufrufe: Reihenfolge nach Risiko, ein Fehler stoppt die Serie nicht ---
leitfaden coldat COLDAT 0.8 "COLDAT (Colonial Dates Dataset, Uni Bremen; Tabelle international.colonial_history). Loader: src/ci/loader/coldat.py (gesperrt seit CI-172, Fuzzy-Länderzuordnung per pycountry). Rohdatei: data/raw/coldat/unbekannt/COLDAT_dyads.csv. Version und Stand der Quelle per WebFetch belegen."
leitfaden marpor MARPOR 1.0 "MARPOR (Manifesto Project, Ausgabe MPDS2025a; Tabellen politics.marpor_elections und politics.political_parties). Loader: src/ci/loader/marpor.py (gesperrt seit CI-172). Rohdateien: data/raw/marpor/2025a/MPDataset_MPDS2025a.csv und parties_MPDataset_MPDS2025a.csv. Methodik und Codebuch per WebFetch von manifesto-project.wzb.eu belegen; Skala und Bedeutung der Kategorien per101 bis per706 nur mit Beleg."
leitfaden dasid DASID 1.0 "DASID (Dyadic Annual State Interactions Dataset, Moyer, Turner, Meisel, Pardee Center Denver; Tabelle international.diplomatic_relations). Loader: src/ci/loader/dasid.py. Rohdatei: data/raw/dasid/unbekannt/DASID.zip (ZIP, mit den Werkzeugen nicht lesbar: als Befund festhalten; die Dateien darin heißen laut Loader dyad_year_balanced_1985_2000.csv und dyad_year_balanced_2001_2019.csv). Beachte im Loader: ON CONFLICT DO NOTHING und die ISO3-Zuordnung direkt über countries (übersprungene Paare werden nur gezählt); prüf per Abfrage, ob Länder oder Jahre fehlen. Methodik per WebFetch belegen."

echo; echo "===== Zusammenfassung ($(date '+%d.%m. %H:%M')) =====" | tee -a "$LOG"
for z in "${ERG[@]}"; do echo "$z" | tee -a "$LOG"; done
echo "Rechnerische Kosten der Serie: $(kosten_serie) USD (Grenze $GRENZE_USD)" | tee -a "$LOG"
echo "Danach: python3 -m ci.agent.status; je Lauf Leitfaden, Kasten und befunde.md lesen (Vorsicht-Zeile gegen Loader und Rohdatei), dann --erledigt." | tee -a "$LOG"
