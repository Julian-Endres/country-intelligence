#!/usr/bin/env bash
# Sekretär-Serie 01.12.2026: neuer WB-Kasten (Kasten-Modus) nach dem WB-Neuaufbau vom 29.11. (CI-106).
# Entwurf Claude 01.12.2026, Auftrag Julian 01.12. („sekretär lauf vorbereiten“).
# Warum WB: einzige B1-Quelle; der Kasten vom 28.11. stammt von vor dem Neuaufbau (Zahlen „bei uns“ veraltet),
# die Daten sind seit 29.11. sauber (Nachprüfung: 2.163.583 gleich, 0 neu, 0 geändert, 2.600 nur in der DB = known_issue).
# Ablauf: 1) Datenabgleich Rohdatei gegen DB (wdi.py --trocken, offline aus data/raw/wb/2026-11-29, nur lesend),
#            Abbruch bei jeder Abweichung vom Stand 29.11.  2) Kasten-Lauf aus dem Leitfaden 2026-11-10_1457.
# Alte Vorsicht-Punkte gehen als zu prüfende Vermutungen mit (bewährt in den Serien 30.11./01.12.).
# Schreibt nichts in die DB, kein review/apply. Budget 0,5 USD (Erfahrung WB-Kasten 26./28.11.: 0,13–0,14 USD).
#
# Start (Shell, Repo-Wurzel, venv aktiv):
#   TROCKEN=1 bash scripts/serien/serie_2026-12-01_wb_kasten.sh   → nur Vorprüfung + Datenabgleich, startet keinen Agenten
#   caffeinate -i bash scripts/serien/serie_2026-12-01_wb_kasten.sh 2>&1 | tee -a logs/sekretaer_serie_2026-12-01_wb_kasten_konsole.log
export LC_ALL=C
cd "$(dirname "$0")/../.." || exit 1
LOG="logs/sekretaer_serie_2026-12-01_wb_kasten.log"
[ -n "$TROCKEN" ] && LOG=/dev/null   # Trockenlauf schreibt nichts ins Serien-Log (Fall 30.11.)
DLOG="logs/2026-12-01_wb_trocken.log" # Datenabgleich, auch im Trockenlauf
OUT="runs"
NACH="2026-11-30"                     # ältere Kasten-Läufe (vor dem Neuaufbau 29.11.) zählen nicht als „schon sauber“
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

kasten() {  # $1 Präfix, $2 Thema des Leitfadens (z. B. wb_leitfaden), $3 Zusatz zum Auftrag
  local p="$1" quelle t d v last
  t="$(echo "$2" | sed 's/_leitfaden$//')_kasten"
  for d in $(ls -d "$OUT"/*_sekretaer_"$t" 2>/dev/null | sort -r); do
    [[ "$(basename "$d")" < "$NACH" ]] && continue   # vor dem Neuaufbau: zählt nicht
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

# --- Daten zuerst: Rohdatei gegen DB (nur lesend, ci_agent_readonly) ---
# wdi.py --trocken schreibt seinen Bericht nach reports/<rohdaten-datum>_wb_trocken/ und würde den Beleg vom 29.11.
# überschreiben. Deshalb vorher sichern; eine vorhandene Sicherung wird nie überschrieben.
BER="reports/2026-11-29_wb_trocken"
SICH="reports/2026-11-29_wb_trocken_beleg_29-11"
[ -f "$BER/je_code.csv" ] || { echo "Beleg $BER/je_code.csv fehlt – Abbruch."; exit 1; }
if [ ! -e "$SICH" ]; then cp -Rp "$BER" "$SICH" || { echo "Sicherung $SICH fehlgeschlagen – Abbruch."; exit 1; }
  echo "Beleg 29.11. gesichert nach $SICH"; fi
echo "=== $(date +%H:%M) Datenabgleich WB (wdi.py --trocken --rohdaten 2026-11-29)" | tee -a "$LOG"
python3 -u -m ci.loader.wb.wdi --trocken --rohdaten 2026-11-29 2>&1 | tee -a "$DLOG" | tail -3
[ "${PIPESTATUS[0]}" -eq 0 ] || { echo "Datenabgleich fehlgeschlagen (siehe $DLOG) – kein Kasten-Lauf."; exit 1; }
python3 - "$BER/je_code.csv" <<'PY' 2>&1 | tee -a "$LOG"
import csv, sys
r = list(csv.DictReader(open(sys.argv[1], encoding="utf-8")))
s = {k: sum(int(x[k] or 0) for x in r) for k in ("neu", "wert_geaendert", "nur_status_geaendert", "gleich", "nur_in_db")}
soll = {"neu": 0, "wert_geaendert": 0, "nur_status_geaendert": 0, "gleich": 2163583, "nur_in_db": 2600}
print(f"Datenabgleich: {len(r)} Codes · ist {s}")
if len(r) != 246 or s != soll:
    print(f"ABWEICHUNG vom Stand 29.11. (soll 246 Codes, {soll}) – kein Kasten-Lauf, erst klären.")
    sys.exit(1)
print("Datenabgleich: alles wie 29.11. (0 neu, 0 geändert, 2.600 nur in der DB).")
PY
[ "${PIPESTATUS[0]}" -eq 0 ] || exit 1

# Gemeinsamer Zusatz: was der Kasten-Tausch vom 30.11. gelehrt hat
Z="Die Punkte unter 'Alter Kasten' stammen aus dem Kasten vom 28.11. (vor dem Neuaufbau) und sind Vermutungen: jeden per Abfrage oder Rohdatei prüfen, gültige behalten (wichtige Fallstricke nicht weglassen), erledigte streichen. Zahlen bei uns nur aus Abfragen dieses Laufs."

kasten WB wb_leitfaden "Hinweis: rund 250 Codes, viele Kategorien – im Was die Breite benennen, nicht einzelne Reihen. Stand der Daten (Vermutung, prüfen): Neuaufbau am 29.11. (CI-106) mit einem Loader src/ci/loader/wb/wdi.py, Zeitraum ab 1960, lädt mit DO UPDATE über das Länder-Modul; der Abgleich direkt vor diesem Lauf zeigt alle gelieferten Werte gleich. 2.600 Werte stehen nur in der DB, weil die Weltbank sie nicht mehr liefert (bleiben stehen, als known_issue geführt, u. a. TX/TM.QTY.MRCH.XD.WD 2000–2004 und BM.TRF.PWKR.CD.DT). Die sechs WGI-Codes (WB:CC.EST, GE, PV, RL, RQ, VA) sind Stand Mai 2026 aus dem WDI-Archiv und über die API nicht mehr aktualisierbar (CI-118, known_issue). Channel Islands (CHI) und Kosovo (XKX) werden verworfen. WB:poverty_3_day ist deprecated. Alter Kasten: Die Weltbank versteht die Zahlen als Hinweis auf Trends und große Unterschiede, nicht als exakte Messung. Unter einem Code kann sich die Definition ändern (z. B. SI.POV.DDAY: früher 2,15 US\$, heute 3,00 US\$). WB:EG.ELC.RNWX.ZS enthält 268 negative Anteile (56 Länder, min −71,06), so geliefert."

echo; echo "===== Zusammenfassung =====" | tee -a "$LOG"
for z in "${ERG[@]}"; do echo "$z" | tee -a "$LOG"; done
