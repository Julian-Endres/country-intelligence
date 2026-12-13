#!/usr/bin/env bash
# Sekretär-Serie UNODC + COMTRADE 30.11.2026. Entwurf Claude 30.11.2026, von Julian zu prüfen.
# 1) UNODC: Leitfaden + Kasten, danach Metadaten für genau die 4 Codes ohne Beschreibung (Readiness R4.1, 30.11.).
# 2) COMTRADE: Leitfaden + Kasten für die relationalen Tabellen trade.trade_products und trade.trade_partners
#    (COMTRADE hat 0 Indikator-Codes, also kein Metadatenlauf). CI-153 stand auf „Zurückgestellt (Konzept nötig)“;
#    als Konzept dient das Tabellen-Format der Nachtserie 30.11. (COLDAT/MARPOR/DASID: Abschnitt 7 = Tabellenbeschreibung).
# Schreibt nichts in die DB, kein apply, kein review. Der Agent liest nur als ci_agent_readonly, Ergebnisse nur in runs/.
#
# Stand vor der Serie (Abfragen Claude 30.11. als ci_agent_readonly):
#   UNODC: 4 Codes, alle status active, ohne description, metadata_reviewed_at leer; 10.806 Werte. DB gegen die
#          OWID-CSV in data/raw/owid/unbekannt/: alle 10.806 Werte gleich, 0 Abweichungen, 0 nur in DB, 0 nur in Roh.
#   COMTRADE: trade_products 8.163.977 Zeilen, trade_partners 1.279.868, je 201 Länder, 2000–2025;
#          relational_table_metadata für beide Tabellen vorhanden (CI-81, 30.11.).
#
# Start (Shell, Repo-Wurzel):
#   TROCKEN=1 bash scripts/serien/serie_2026-11-30_unodc_comtrade.sh   → nur Vorprüfung, startet nichts
#   caffeinate -i bash scripts/serien/serie_2026-11-30_unodc_comtrade.sh | tee -a logs/sekretaer_serie_2026-11-30_unodc_comtrade_konsole.log
#   Nur eine Quelle: NUR=UNODC oder NUR=COMTRADE davorsetzen.
# Wiederanlauf am Nutzungslimit: Lauf verwerfen, 40 min warten, höchstens 3 Versuche. Gesamtgrenze GRENZE_USD (Standard 2.5,
# rechnerisch, Summe aus kosten.json aller Läufe dieser Serie, verworfene eingeschlossen); danach startet kein Lauf mehr.
# LC_ALL=C: awk und Zahlen mit Punkt als Dezimalzeichen (Nachtserie 30.11.: awk las „0.43“ als 0, die Grenze griff nicht).
# Die Kostensumme rechnet zusätzlich Python aus kosten.json, nicht awk.
# Metadaten UNODC NICHT über „batch.py UNODC“ (kennt keinen Statusfilter, würde deprecated Codes mitnehmen), sondern
# mit fester Code-Liste; die Vorprüfung bricht ab, wenn die Liste nicht genau den offenen, aktiven Codes entspricht.
# NICHT parallel zu einer anderen Serie starten.
export LC_ALL=C
cd "$(dirname "$0")/../.." || exit 1
LOG="logs/sekretaer_serie_2026-11-30_unodc_comtrade.log"
OUT="runs"
WARTE_MIN=40
GRENZE_USD="${GRENZE_USD:-2.5}"
NUR="${NUR:-}"
MARKE="logs/.serie_2026-11-30_unodc_comtrade.start"
UNODC_CODES="UNODC:homicide_count,UNODC:homicide_rate,UNODC:prison_occupancy,UNODC:prison_rate"
declare -a ERG=()

case "$NUR" in ""|UNODC|COMTRADE) ;; *) echo "NUR muss leer, UNODC oder COMTRADE sein (ist: $NUR)"; exit 1;; esac
mache() { [ -z "$NUR" ] || [ "$NUR" = "$1" ]; }

[ -z "$VIRTUAL_ENV" ] && { [ -f venv/bin/activate ] && source venv/bin/activate || { echo "venv fehlt"; exit 1; }; }

# --- Vorprüfung (nichts still schlucken) ---
fehler=0
pruefe() { [ -e "$1" ] || { echo "FEHLT: $1"; fehler=1; }; }
pruefe src/ci/agent/secretary.py; pruefe src/ci/agent/batch.py
if mache UNODC; then
  pruefe src/ci/loader/owid/who_unodc_sipri.py
  for f in owid_homicide_count owid_homicide_rate owid_prison_occupancy_capacity owid_prison_population_rate; do
    pruefe "data/raw/owid/unbekannt/$f.csv"; done
fi
if mache COMTRADE; then
  pruefe src/ci/loader/comtrade.py
  pruefe data/raw/comtrade/referenzlisten/Reporters.json; pruefe data/raw/comtrade/referenzlisten/partnerAreas.json
fi
python3 -c "import ci.agent.secretary, ci.agent.batch" 2>&1 | tail -3 | grep -q . && { echo "Import ci.agent.secretary/batch schlägt fehl (venv?)"; fehler=1; }
if pgrep -f "ci\.agent\.(secretary|batch)" >/dev/null; then echo "Es läuft schon ein Sekretär-Lauf, nicht parallel starten."; fehler=1; fi
if mache UNODC; then  # feste Code-Liste gegen die DB: aktiv, ohne Review, nicht in offenen Läufen; übrige UNODC-Codes werden genannt
  python3 - "$UNODC_CODES" <<'PY' || fehler=1
import sys
from ci.agent import batch
from ci.agent.lib import tools
soll = sorted(sys.argv[1].split(","))
conn = tools.connect()
try:
    with conn.cursor() as cur:
        cur.execute("SELECT indicator_code, status, metadata_reviewed_at IS NULL FROM indicator_metadata "
                    "WHERE indicator_code LIKE 'UNODC:%' ORDER BY 1")
        alle = cur.fetchall()
finally:
    conn.rollback(); conn.close()
offen = sorted(c for c, st, ohne in alle if st == "active" and ohne)
andere = [(c, st) for c, st, ohne in alle if c not in soll]
if andere: print(f"Hinweis: weitere UNODC-Codes, NICHT im Auftrag: {andere}")
belegt = sorted(set(soll) & batch.codes_in_open_runs())
if offen != soll or belegt:
    print(f"UNODC-Liste passt nicht: soll {soll}, offen+aktiv {offen}, schon in offenen Läufen {belegt}")
    sys.exit(1)
print(f"UNODC-Codes geprüft: {len(soll)} aktiv, ohne Review, in keinem offenen Lauf.")
PY
fi
[ "$fehler" -ne 0 ] && { echo "Vorprüfung NICHT ok, Abbruch (nichts gestartet)."; exit 1; }
echo "Vorprüfung ok${NUR:+ (nur $NUR)}."
[ -n "$TROCKEN" ] && { echo "TROCKEN: nichts gestartet."; exit 0; }
mkdir -p logs; touch "$MARKE"
echo "=== $(date '+%d.%m. %H:%M') Serie UNODC/COMTRADE startet${NUR:+ (nur $NUR)}" | tee -a "$LOG"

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

metadaten_unodc() {  # $1 Budget: genau die 4 Codes aus UNODC_CODES, Auftrag über batch.task_for (Leitfaden-Hinweis inklusive)
  local budget="$1" rc=1 v last
  for v in 1 2 3; do
    if grenze_erreicht; then ERG+=("  UNODC: Metadaten NICHT gestartet, Gesamtgrenze erreicht"); return 1; fi
    echo "=== $(date +%H:%M) Metadaten UNODC (Versuch $v, Serie bisher $(kosten_serie) USD)" | tee -a "$LOG"
    python3 -u - "$UNODC_CODES" "$budget" <<'PY' 2>&1 | tee -a "$LOG"; rc=${PIPESTATUS[0]}
import asyncio, sys
from datetime import datetime
from ci.agent import batch, secretary
codes = sys.argv[1].split(",")
thema = f"unodc_batch_{datetime.now():%H%M}_1"
res = asyncio.run(secretary.main(batch.task_for("UNODC", codes, 1), thema, float(sys.argv[2]), 150, "sonnet"))
print(f"{res['run_dir'].name}: {res.get('subtype')}, {res.get('kosten')} USD, Auto-Prüfung {res.get('pruefung')}")
sys.exit(0 if res.get("subtype") == "success" else 1)
PY
    [ "$rc" -eq 0 ] && break
    last=$(ls -d "$OUT"/*_sekretaer_unodc_batch_* 2>/dev/null | sort | tail -1)
    if limit_abbruch "$last" && [ "$v" -lt 3 ]; then verwerfen_und_warten "$last"; else break; fi
  done
  ERG+=("  UNODC: Metadaten Exit $rc")
}

G_UNODC="Schreibe den Quellen-Leitfaden (leitfaden.md und leitfaden_belege.md), kasten.md und befunde.md mit Länder-Stichprobe DB gegen Rohdatei für BOL, DEU, USA, JPN, NGA (wo vorhanden; je Code mindestens zwei Land-Jahre, Abweichungen mit Größe nennen). Keine metadata.sql. Lies zuerst den Loader (read_text, src/ci/loader/owid/who_unodc_sipri.py), damit du weißt, was genau geladen wird, und prüf per sql_query, welche Codes, Jahre und wie viele Länder in der DB stehen. Methodik nur mit Beleg (Datei und Zeile oder abgerufene URL), nicht aus dem Gedächtnis; was nicht belegt ist, als offen markieren. Belege außerhalb des Referenzordners mit Pfad ab Repo-Wurzel angeben. Abschnitt 7: ein Steckbrief je DB-Code mit dem Wortlaut von UNODC, soweit belegt. Zustand bei uns nur aus Abfragen dieses Laufs, nie aus Dokumentation oder älteren Befunden."

G_COMTRADE="Schreibe den Quellen-Leitfaden (leitfaden.md und leitfaden_belege.md), kasten.md und befunde.md. Keine metadata.sql. Lies zuerst den Loader (read_text, src/ci/loader/comtrade.py), damit du weißt, welche API-Parameter, Filter und Länderzuordnung er nutzt, und prüf per sql_query, welche Zeilen, Jahre und wie viele Länder in den Tabellen stehen (Abfragen mit GROUP BY und LIMIT, keine Volltabellen lesen: trade_products hat Millionen Zeilen). Abschnitt 7: statt Indikator-Steckbriefen eine Beschreibung je Tabelle (Spalten, Schlüssel, Bedeutung der Werte mit Wortlaut von UN Comtrade, soweit belegt; relational_table_metadata per sql_query lesen). Methodik nur mit Beleg (Datei und Zeile oder abgerufene URL), nicht aus dem Gedächtnis; was nicht belegt ist, als offen markieren. Belege außerhalb des Referenzordners mit Pfad ab Repo-Wurzel angeben. Zustand bei uns nur aus Abfragen dieses Laufs, nie aus Dokumentation (die Zeile zu COMTRADE in docs/SOURCES_AVAILABLE.md kann veraltet sein) oder älteren Befunden."

if mache UNODC; then
  leitfaden unodc UNODC 1.0 "UNODC (UN Office on Drugs and Crime; 4 Codes: UNODC:homicide_rate, UNODC:homicide_count, UNODC:prison_rate, UNODC:prison_occupancy). Bezugsweg Our World in Data: Der Loader src/ci/loader/owid/who_unodc_sipri.py liest OWID-CSV-Exporte (Präfix = Urheber UNODC, Entscheidung 24.11.). Rohdateien (Stand Mai 2026, Version unbekannt): data/raw/owid/unbekannt/owid_homicide_rate.csv, owid_homicide_count.csv, owid_prison_population_rate.csv, owid_prison_occupancy_capacity.csv (klein, mit read_text lesbar). Beachte im Loader: ISO3 direkt über countries, OWID-Aggregate und Kosovo (OWID_KOS) fallen weg, ON CONFLICT DO NOTHING; prüf per Abfrage, welche Länder der Rohdatei fehlen. Pflichtfragen: (1) Originalquelle bei UNODC (dataunodc.un.org) und was OWID daran verändert, mit Beleg (OWID-Grapher-Seite bzw. Metadaten per WebFetch). (2) Definition Tötungsdelikt (intentional homicide) und Gefängnisbelegung je Code, mit Wortlaut. (3) Warum hat UNODC:prison_occupancy je Land nur ein Jahr (DB-Zählung), und was bedeutet das Jahr 2026 bei prison_rate und prison_occupancy? (4) Passen homicide_count und homicide_rate zusammen (Stichprobe: count / Bevölkerung)? (5) Gemeldete Zahl oder Schätzung; obs_status in der DB ist überall A. (6) Nutzungsbedingungen von UNODC und OWID mit Beleg." "$G_UNODC"
  [ -n "$(ok_leitfaden unodc_leitfaden)" ] && metadaten_unodc 0.6
fi

if mache COMTRADE; then
  leitfaden comtrade COMTRADE 1.2 "COMTRADE (UN Comtrade, UN Statistics Division; Warenhandel, Tabellen trade.trade_products = HS4-Produkte mit Partner Welt und trade.trade_partners = Gesamthandel nach Partner, Entscheidung 25.05.: zwei getrennte Strukturen, kombinierte Aussagen nur als gekennzeichnete Annahme). Loader: src/ci/loader/comtrade.py (v2, Neuaufbau 13./14.11. nach Backlog #88; Melder-Codes über data/raw/comtrade/referenzlisten/Reporters.json, z. B. USA 842 statt ISO 840). Die API-Antworten des Ladelaufs sind nicht gespeichert; es gibt keine Rohdatei für eine Stichprobe. Stichprobe DB gegen Quelle deshalb über die öffentliche Vorschau-API ohne Schlüssel (download_file oder WebFetch), z. B. https://comtradeapi.un.org/public/v1/preview/C/A/HS?reporterCode=276&period=2020&partnerCode=0&cmdCode=TOTAL&flowCode=X ; für BOL (68), DEU (276), USA (842), JPN (392), NGA (566) je zwei Jahre den Gesamtwert X und M mit der DB vergleichen (trade_partners Partner Welt bzw. Summe trade_products), Abweichungen mit Größe nennen. Ist die Vorschau-API nicht erreichbar, ist das ein Befund, kein Grund zu raten; nie den Schlüssel aus .env verwenden. Pflichtfragen: (1) Bedeutung von fob_value (primaryValue: FOB bei Exporten, CIF bei Importen?), qty, net_weight, mit Beleg. (2) Revisionen: Wie oft ändert Comtrade gemeldete Jahre, was heißt das für Werte vom 14.11.? (3) Spiegeldaten: Melder- statt Partnerangaben, Länder ohne Meldung in einzelnen Jahren (per Abfrage zählen, NGA zeigt nur 24 von 26 Jahren). (4) Partner, die keine Länder sind (Aggregate, Bunkers, Freizonen, nes-Gebiete; Backlog CI-94: 16 partner_iso nicht in countries): Liste per sql_query und Folgen für Summen. (5) Ist die Summe der HS4-Produkte gleich dem Gesamtwert gegen Welt (Stichprobe)? (6) Nutzungsbedingungen von UN Comtrade (Free Tier) mit Beleg." "$G_COMTRADE"
fi

echo; echo "===== Zusammenfassung ($(date '+%d.%m. %H:%M')) =====" | tee -a "$LOG"
for z in "${ERG[@]}"; do echo "$z" | tee -a "$LOG"; done
echo "Rechnerische Kosten der Serie: $(kosten_serie) USD (Grenze $GRENZE_USD)" | tee -a "$LOG"
echo "Danach: python3 -m ci.agent.status; Leitfaden, Kasten (Vorsicht-Zeile) und befunde.md lesen, dann review.py und apply.py (UNODC-Metadaten)." | tee -a "$LOG"
echo "Leitfaden-Läufe erst NACH der Notion-Kontrolle (Seite neu abgerufen) mit status.py --erledigt abschließen." | tee -a "$LOG"
