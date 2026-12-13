#!/usr/bin/env bash
# Sekretär-Serie DDR 30.11.2026. Entwurf Claude 30.11.2026, von Julian zu prüfen.
# Ein Lauf: Leitfaden + Kasten für DDR (Diplometrics Diplomatic Representation; Tabelle
# international.diplomatic_representation). Tabellen-Quelle, deshalb kein Metadatenlauf (Muster Nachtserie 30.11.:
# COLDAT/MARPOR/DASID, Abschnitt 7 = Tabellenbeschreibung). Loader seit CI-172 gesperrt: Der Leitfaden beschreibt
# den Ist-Stand, keine Entscheidung (Regel 15.11.: Leitfaden vor dem Loader).
# Schreibt nichts in die DB, kein apply, kein review. Der Agent liest nur als ci_agent_readonly, Ergebnisse nur in runs/.
#
# Warum DDR und keine R4.1-Quelle (Prüfung Claude 30.11., lesend):
#   FAO_LAND (13 Codes ohne description): DB gegen die aktuelle FAO-Datei data/reference/Inputs_LandUse_E_All_Data_Normalized.zip
#     (Stand 01.10.2026): 119.417 gleich, 14.612 abweichend (206 Länder, ab 1961; z. B. CHN pastures 2020 DB 392.833 / FAO 263.123),
#     101 nur in DB, 2.060 nur in FAO (1.947 davon Jahr 2024). Flags in der Datei: A 43.847, I 87.350, X 4.891, E 1; die DB hat
#     überall A (Loader Z. 125). Loader alt (DO NOTHING, ohne Länder-Modul). Regel 29.11.: erst neu laden, dann beschreiben.
#   SAMAYO (1 Code): coastline_km wurde am 28.11. im Review verworfen (Tausenderpunkte, Faktor 1000) – Datenfehler, kein Textlauf.
#   IGO, WVS: nicht anfassen (CI-186, CI-160). UNODC: Lauf 15:15 wartet auf Review.
#   CCP, CLINE: Tabellen constitutional_events / coups in laufender Bereinigung (CI-163, ENTWURF_2026-11-30_ci163_dubletten.sql).
#   OLYMPICS, OWID_SOCIAL, REST: 0 Werte in der DB; NDGAIN: keine Zeile in sources. FAO_FOOD_GRP: 26 Codes beschrieben, alter
#     FAO-Loader wie FAO_LAND; ein Leitfaden senkt R4.1 nicht.
#
# Stand vor der Serie (Abfragen Claude 30.11. als ci_agent_readonly):
#   diplomatic_representation 432.645 Zeilen, 1960–2024, 196 Sender, 193 Ziele; relational_table_metadata vorhanden
#   (grain: sending_iso, destination_iso, year); known_issue 45 (accepted): Länder ohne Zuordnung verworfen.
#   Rohdatei xlsx in der ZIP: 453.775 Zeilen, 206 Sender-Namen. Kein Leitfaden-Lauf DDR in runs/.
#   ZIP (101 MB) kann der Agent nicht öffnen. Dafür von Claude in data/reference/ (unabhängig vom Loader, pandas):
#     ddr_kontrolle_sender_jahr_2026-11-30.csv (11.081 Zeilen: je Sender-Name und Jahr Zeilen, Ziele, Summen),
#     ddr_kontrolle_namen_2026-11-30.csv (207 Namen mit Zeilen je Rolle und Jahresspanne),
#     ddr_codebook_V20230829.pdf (aus der ZIP kopiert).
#
# Kosten (rechnerisch, aus kosten.json): Leitfaden-Läufe 30.11. COLDAT 0,43, MARPOR 0,56, DASID 0,20, UNODC 0,50,
#   COMTRADE 0,96 USD. Schätzung DDR: 0,5–1,0 USD. Budget 1,0 USD, Gesamtgrenze GRENZE_USD (Standard 1.5, inkl. Wiederanlauf).
#
# Start (Shell, Repo-Wurzel):
#   TROCKEN=1 bash scripts/serien/serie_2026-11-30_ddr.sh   → nur Vorprüfung, startet nichts
#   caffeinate -i bash scripts/serien/serie_2026-11-30_ddr.sh | tee -a logs/sekretaer_serie_2026-11-30_ddr_konsole.log
# Wiederanlauf am Nutzungslimit: Lauf verwerfen, 40 min warten, höchstens 3 Versuche.
# LC_ALL=C: Zahlen mit Punkt als Dezimalzeichen (Nachtserie 30.11.). Die Kostensumme rechnet Python aus kosten.json.
# NICHT parallel zu einer anderen Serie starten.
export LC_ALL=C
cd "$(dirname "$0")/../.." || exit 1
LOG="logs/sekretaer_serie_2026-11-30_ddr.log"
OUT="runs"
WARTE_MIN=40
GRENZE_USD="${GRENZE_USD:-1.5}"
MARKE="logs/.serie_2026-11-30_ddr.start"
declare -a ERG=()

[ -z "$VIRTUAL_ENV" ] && { [ -f venv/bin/activate ] && source venv/bin/activate || { echo "venv fehlt"; exit 1; }; }

# --- Vorprüfung (nichts still schlucken) ---
fehler=0
pruefe() { [ -e "$1" ] || { echo "FEHLT: $1"; fehler=1; }; }
pruefe src/ci/agent/secretary.py
pruefe src/ci/loader/ddr.py
pruefe data/raw/ddr/unbekannt/dataverse_files_Diplometric.zip
pruefe data/reference/ddr_kontrolle_sender_jahr_2026-11-30.csv
pruefe data/reference/ddr_kontrolle_namen_2026-11-30.csv
pruefe data/reference/ddr_codebook_V20230829.pdf
python3 -c "import ci.agent.secretary" 2>&1 | tail -3 | grep -q . && { echo "Import ci.agent.secretary schlägt fehl (venv?)"; fehler=1; }
if pgrep -f "ci\.agent\.(secretary|batch)" >/dev/null; then echo "Es läuft schon ein Sekretär-Lauf, nicht parallel starten."; fehler=1; fi
# Tabelle gegen den Stand oben: weicht die Zeilenzahl ab, lief seitdem etwas – dann erst nachsehen, nicht starten.
python3 - <<'PY' || fehler=1
import sys
from ci.agent.lib import tools
conn = tools.connect()
try:
    with conn.cursor() as cur:
        cur.execute("SELECT count(*) FROM international.diplomatic_representation")
        n = cur.fetchone()[0]
        cur.execute("SELECT count(*) FROM relational_table_metadata WHERE table_name = 'diplomatic_representation'")
        m = cur.fetchone()[0]
finally:
    conn.rollback(); conn.close()
if n != 432645 or m != 1:
    print(f"DDR-Stand passt nicht: {n} Zeilen (erwartet 432645), relational_table_metadata {m} (erwartet 1)")
    sys.exit(1)
print(f"DDR-Stand geprüft: {n} Zeilen, relational_table_metadata vorhanden.")
PY
[ "$fehler" -ne 0 ] && { echo "Vorprüfung NICHT ok, Abbruch (nichts gestartet)."; exit 1; }
echo "Vorprüfung ok."
[ -n "$TROCKEN" ] && { echo "TROCKEN: nichts gestartet."; exit 0; }
mkdir -p logs; touch "$MARKE"
echo "=== $(date '+%d.%m. %H:%M') Serie DDR startet" | tee -a "$LOG"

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

leitfaden() {  # $1 Thema (ohne _leitfaden), $2 Präfix, $3 Budget, $4 Auftrag, $5 gemeinsamer Teil
  local t="$1_leitfaden" p="$2" budget="$3" auftrag="$4" g="$5" d v last
  d=$(ok_leitfaden "$t")
  if [ -n "$d" ]; then ERG+=("$t: schon fertig ($(basename "$d")), nicht neu geschrieben"); return 0; fi
  for v in 1 2 3; do
    if grenze_erreicht; then ERG+=("$t: NICHT gestartet, Gesamtgrenze $GRENZE_USD USD erreicht"); return 1; fi
    echo "=== $(date +%H:%M) Leitfaden $t (Versuch $v, Serie bisher $(kosten_serie) USD)" | tee -a "$LOG"
    python3 -m ci.agent.secretary "$auftrag $g" --thema "$t" --budget "$budget" --max-turns 150 2>&1 | tee -a "$LOG"
    d=$(ok_leitfaden "$t"); [ -n "$d" ] && break
    last=$(ls -d "$OUT"/*_sekretaer_"$t" 2>/dev/null | sort | tail -1)
    if limit_abbruch "$last" && [ "$v" -lt 3 ]; then verwerfen_und_warten "$last"; else break; fi
  done
  if [ -z "$d" ]; then ERG+=("$t: Leitfaden NICHT fertig ($(basename "${last:-kein Lauf}"))"); return 1; fi
  if kasten_ok "$d" "$p"; then ERG+=("$t: Leitfaden + Kasten ok ($(basename "$d"))")
  else ERG+=("$t: Leitfaden ok, Kasten NICHT sauber – pruefung.md ansehen ($(basename "$d"))"); fi
}

G_DDR="Schreibe den Quellen-Leitfaden (leitfaden.md und leitfaden_belege.md), kasten.md und befunde.md. Keine metadata.sql. Lies zuerst den Loader (read_text, src/ci/loader/ddr.py), damit du weißt, welche Spalten er lädt, wie er Länder zuordnet und was er überspringt, und prüf per sql_query, welche Zeilen, Jahre und wie viele Länder in der Tabelle stehen (Abfragen mit GROUP BY und LIMIT, keine Volltabelle lesen: 432.645 Zeilen). Abschnitt 7: statt Indikator-Steckbriefen eine Beschreibung der Tabelle (Spalten, Schlüssel, Bedeutung von embassy, focus, embassy_focus und lor mit dem Wortlaut des Codebuchs; relational_table_metadata per sql_query lesen). Methodik nur mit Beleg (Datei und Zeile oder abgerufene URL), nicht aus dem Gedächtnis; was nicht belegt ist, als offen markieren. Belege außerhalb des Referenzordners mit Pfad ab Repo-Wurzel angeben. Zustand bei uns nur aus Abfragen dieses Laufs, nie aus Dokumentation oder älteren Befunden."

leitfaden ddr DDR 1.0 "DDR (Diplometrics Diplomatic Representation 1960–2024, Moyer, Turner, Meisel, Pardee Center / Korbel School, University of Denver; Tabelle international.diplomatic_representation). Loader: src/ci/loader/ddr.py (gesperrt seit CI-172: Länderzuordnung über Namen, OVERRIDES-Liste, dann pycountry search_fuzzy). Rohdatei: data/raw/ddr/unbekannt/dataverse_files_Diplometric.zip (101 MB, mit den Werkzeugen nicht lesbar; geladen wird daraus Diplometrics_Diplomatic-Representation_1960-2024_20250825.xlsx). Dafür liegen im Referenzordner, von Claude am 30.11. unabhängig vom Loader aus dieser xlsx erzeugt: ddr_kontrolle_sender_jahr_2026-11-30.csv (je SendingCountry-Name und Jahr: Zeilen, Ziele, Summen Embassy und Focus, Mittel LOR) und ddr_kontrolle_namen_2026-11-30.csv (alle 207 Ländernamen mit Zeilen je Rolle und Jahresspanne); das Codebuch als ddr_codebook_V20230829.pdf (pdf_to_text). Die DB speichert sending_name und destination_name, damit lässt sich die Zuordnung per Abfrage prüfen. Pflichtfragen: (1) Bedeutung und Wertebereich von Embassy, Focus, EmbassyFocus und LOR laut Codebuch, mit Wortlaut. (2) Länderzuordnung: Welche Quellnamen landen auf welchem iso (GROUP BY sending_name bzw. destination_name), welche iso tragen mehrere Quellnamen (z. B. OVERRIDES wie USSR → RUS, Yugoslavia → SRB, Czechoslovakia → CZE, Yemen-Varianten → YEM, Kosovo → XKX), und was macht ON CONFLICT (sending_iso, destination_iso, year) DO NOTHING in diesen Fällen (erste Zeile gewinnt)? Zahl der betroffenen Paar-Jahre per Abfrage oder aus der Kontrolltabelle. (3) Welche Quellnamen fehlen in der DB ganz (Vergleich ddr_kontrolle_namen gegen DISTINCT sending_name/destination_name), mit Zeilenzahl; known_issue 45 per sql_query lesen. (4) Stichprobe DB gegen Kontrolltabelle für Bolivia, Germany, United States, Japan, Nigeria als Sender, je drei Jahre (z. B. 1970, 2000, 2024): Zeilen, Summe embassy, Summe focus, Mittel lor; Abweichungen mit Größe nennen. (5) Gesamtzahl: Rohdatei 453.775 Zeilen gegen die Tabelle; erklären, wo die Differenz bleibt (verworfene Namen, Kollisionen, leere Jahre). (6) Version und Stand der Quelle, Zitierweise und Nutzungsbedingungen (Harvard Dataverse) mit Beleg per WebFetch." "$G_DDR"

echo; echo "===== Zusammenfassung ($(date '+%d.%m. %H:%M')) =====" | tee -a "$LOG"
for z in "${ERG[@]}"; do echo "$z" | tee -a "$LOG"; done
echo "Rechnerische Kosten der Serie: $(kosten_serie) USD (Grenze $GRENZE_USD)" | tee -a "$LOG"
echo "Danach: python3 -m ci.agent.status; Leitfaden, Kasten (Vorsicht-Zeile) und befunde.md lesen. Kein review/apply nötig (kein metadata.sql)." | tee -a "$LOG"
echo "Leitfaden-Lauf erst NACH der Notion-Kontrolle (Seite neu abgerufen) mit status.py --erledigt abschließen." | tee -a "$LOG"
