#!/usr/bin/env bash
# Sekretär-Serie 30.11.2026: neue Kästen (Kasten-Modus) für sechs B2-Quellen. Entwurf Claude 30.11.2026, von Julian zu prüfen.
# Grund: Die Kästen dieser Leitfäden-Läufe (25./26.11.) sind vor der Kasten-Regel vom 27.11. entstanden
# (alte Befunde gelten als veraltet, Zustand bei uns im selben Lauf per Abfrage). Bericht: reports/notion_kontrollrunde_2026-11-30.md.
#
# Auswahl (sinnvolle Kandidaten): GHI, PWT, MADDISON, SIPRI, IMDB, COW.
#   Bedingungen: Loader nicht gesperrt, keine offene Bereinigung, Kasten-Zahlen = DB (Abfrage 30.11.: Codes/Länder/Werte gleich).
#   SIPRI zusätzlich: DB gegen OWID-CSV 30.11. (Claude, ci_agent_readonly) 8.523 gleich, 0 abweichend, 0 nur DB, 0 nur Roh.
# Bewusst NICHT dabei:
#   IGO (Ladefehler CI-186 offen: jedes Paar nur einmal), SAMAYO (Loader gesperrt, CI-172), OPENMETEO (nur 48 Länder, Teil-Ladung),
#   GBIF und EPR (Neuaufbau), FAO_LAND/FAO_FOOD (FAO zurückgestellt, Loader nicht bereinigt), EMBER/EIA (Energie-Aufteilung offen),
#   WB (erst nach dem Neuaufbau CI-106), FSI/UNODC/COMTRADE/DDR/EI (Kasten schon nach der Regel vom 27.11.).
# Gelerntes aus dem Kasten-Tausch 30.11.: Der neue Kasten hat bei VDEM, ATOP, OWID_CO2 wichtige Hinweise des alten verloren.
#   Deshalb bekommt jeder Lauf die alten Vorsicht-Punkte als zu prüfende Vermutungen mit (nicht ungeprüft übernehmen).
#
# Schreibt nichts in die DB, kein review/apply. Ergebnisse nur in runs/. Budget je Kasten 0,5 USD, Summe höchstens 3,0 USD
# (rechnerisch, Obergrenze; Erfahrung 28.11.: 17 Kästen in 7 Minuten, Kosten damals nicht protokolliert).
#
# Start (Shell, Repo-Wurzel, venv aktiv):
#   TROCKEN=1 bash scripts/serien/serie_2026-11-30_kaesten_b2.sh   → nur Vorprüfung, startet nichts
#   caffeinate -i bash scripts/serien/serie_2026-11-30_kaesten_b2.sh 2>&1 | tee -a logs/sekretaer_serie_2026-11-30_kaesten_b2_konsole.log
# Wiederholbar: saubere Kästen werden nicht neu geschrieben. Am Nutzungslimit: Lauf verwerfen, 40 min warten, höchstens 3 Versuche.
# NICHT parallel zu einer anderen Serie starten.
export LC_ALL=C
cd "$(dirname "$0")/../.." || exit 1
LOG="logs/sekretaer_serie_2026-11-30_kaesten_b2.log"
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

kasten GHI ghi_leitfaden "Alter Kasten: nur innerhalb einer Ausgabe vergleichbar (nur Bericht 2025 geladen); 61 von 493 Werten sind der Platzhalter 2,5 für '<5' (obs_status E, known_issue 10); reiche Länder (z. B. DEU, USA, JPN) und 10 Länder ohne Wert fehlen."
kasten PWT pwt_leitfaden "Alter Kasten: Dollarwerte in 2021-US$ (PWT 11.0, Version 10.x in 2017-US$), Versionen nicht mischen; csh_m ist durchgehend negativ; Bermuda 2000 hat Anteilswerte weit über 1, die Ausreißer-Flags der Quelle lädt der Loader nicht."
kasten MADDISON maddison_leitfaden "Alter Kasten: Einheit von MADDISON:pop prüfen (Metadaten heute 'thousands of persons', alter Kasten: Loader-Text sagt millions); frühe Jahrhunderte nur für wenige Länder; PPP-Basis 2011 (ältere Ausgaben 1990)."
kasten SIPRI sipri_leitfaden "Alter Kasten: Schätzungs- und Unsicherheitsmarkierungen von SIPRI fehlen in der OWID-CSV und bei uns; 180 Werte exakt 0; höchster Wert 117,3 % (Kuwait 1991); Kosovo (OWID_KOS) und ehemalige Staaten fehlen. Bezugsweg OWID nennen."
kasten IMDB imdb_leitfaden "Alter Kasten: Land = Region der Titelversion (akas), nicht Produktionsland, 'Produced' im Namen trägt nicht; ein Titel zählt in jedem Land mit Titelversion, Summen über Länder doppeln."
kasten COW cow_leitfaden "Alter Kasten: Werte nur im Startjahr eines Krieges, nicht für laufende Jahre; Gefechtstote gelten für den ganzen Krieg, auf das Startjahr gebucht; intrastate_wars und total_wars haben keine Werte (deprecated, known_issues 21 und 22)."

echo; echo "===== Zusammenfassung =====" | tee -a "$LOG"
for z in "${ERG[@]}"; do echo "$z" | tee -a "$LOG"; done
