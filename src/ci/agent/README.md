# Sekretär-Agent (v1)

Der Sekretär beschreibt Indikatoren und Quellen der Datenbank: Metadaten nach Format v3,
Quellen-Leitfäden und Befunde zu Datenproblemen. **Er ändert die Datenbank nie selbst.**
Er liest nur (Rolle `ci_agent_readonly`) und legt Vorschläge ab. Julian prüft und überträgt.

Läuft über das Pro-Abo (Claude Agent SDK), keine API-Credits nötig.
Standardmodell ist **Sonnet** (`--model sonnet`, Entscheidung 14.11.); anderes Modell mit `--model opus`.

## Ablauf in vier Schritten

| Schritt | Wer | Befehl | Ergebnis / Status |
|---|---|---|---|
| 1. Lauf | Agent | `secretary.py "Auftrag" --thema x` | Vorschläge im Lauf-Ordner, Selbstprüfung mit `self_check` |
| 2. Auto-Prüfung | Skript, ohne KI | läuft automatisch (von Hand: `check.py <lauf>`) | `pruefung.md`, Status **geprüft** |
| 3. Prüfung | Julian | `review.py <lauf>` | `review.json`, Status **freigegeben** |
| 4. Übertragung | Julian | `apply.py <lauf>` | DB geändert, Status **übertragen** |

Alle Befehle aus der Repo-Wurzel, venv aktiv (`source venv/bin/activate`).
`<lauf>` = Ordnername in `runs/` oder sein eindeutiger Anfang (z. B. `2026-11-10_1440`).

```bash
# Überblick: offene Läufe und der jeweils nächste Befehl
python3 -m ci.agent.status            # --alle für alle, <lauf> für den Verlauf

# 1. Lauf (Beispiel)
python3 -m ci.agent.secretary "VDEM: Beschreibe 5 Indikatoren nach Metadaten v3 (metadata.sql und befunde.md mit Länder-Stichprobe). Nimm v2x_libdem, v2x_polyarchy, v2x_regime, v2x_corr und v2x_rule." --thema vdem_v3 --budget 2.0

# 3. Prüfen: ⚠️ und 3 zufällige ✅ ansehen, j / n / k, am Ende speichern
python3 -m ci.agent.review <lauf>

# 4. Übertragen: "ja" tippen
python3 -m ci.agent.apply <lauf>

# Mehrere Pakete nacheinander, nebenbei (Mac bleibt wach dank caffeinate)
python3 -m ci.agent.batch WB --vorschau                       # was wäre dran?
caffeinate -i python3 -m ci.agent.batch WB --paket 40 --anzahl 3

# Läufe ohne SQL (Leitfaden) abschließen bzw. Läufe ablegen
python3 -m ci.agent.status <lauf> --notion-offen "geprüft"      # Leitfaden geprüft, Seite steht noch aus
python3 -m ci.agent.status <lauf> --erledigt "in Notion übernommen" --notion <url>
python3 -m ci.agent.status <lauf> --verwerfen "Grund"
```

Tasten in `review.py`: **j** übernehmen · **n** verwerfen (Grund Pflicht) · **k** übernehmen und das
Datenproblem zusätzlich in `known_issues` festhalten · **a** abbrechen (nichts gespeichert).
Lehnst du eine Stichprobe ab, zeigt das Skript alle übrigen ✅-Vorschläge.

**Nur die Beschreibungen neu formulieren** (z. B. nach einer Regeländerung, vor dem Review):

```bash
python3 -m ci.agent.beschreibung <lauf>                 # Vorschlag: beschreibungen.md (alt/neu), ändert nichts
python3 -m ci.agent.beschreibung <lauf> --uebernehmen   # Backup, nur description ersetzt, Auto-Prüfung neu
```
Geht nur, solange es keine `review.json` gibt (sonst passt der Fingerabdruck für `apply.py` nicht mehr).

## Was ein Lauf erzeugt

`runs/JJJJ-MM-TT_HHMM_sekretaer_<thema>/` (von Git ignoriert):

- `metadata.sql`: Vorschläge, ein UPDATE pro Indikator mit allen 14 Feldern, Belegen und Sicherheit
- `befunde.md`: Datenprobleme, Pflicht-Länder-Stichprobe (DB gegen Originaldatei)
- `leitfaden.md` + `leitfaden_belege.md`: Quellen-Leitfaden (nur wenn beauftragt)
- `protokoll.md`: Auftrag, Zusammenfassung, Werkzeug-Aktionen, alle SQL-Abfragen
- `pruefung.md` / `.json`: Auto-Prüfung · `review.json`: deine Entscheidungen
- `uebertragung.md`, `rueckgaengig.sql`: nach apply.py

Status: `neu → geprüft → freigegeben → übertragen`, dazu `erledigt` (ohne SQL) und `verworfen`.

## Sicherungen

- Agent: nur Lesezugriff auf die DB, Schreiben nur im eigenen Lauf-Ordner und in `data/reference/` (bis 29.11.2026 `data/raw/reference/`).
- `apply.py` führt die SQL-Datei des Agenten **nie** aus. Es baut jedes UPDATE selbst, nur für erlaubte
  Spalten, und nur für Vorschläge, die in `review.json` freigegeben sind.
- Fingerabdruck: Wird die Datei nach der Prüfung geändert, bricht `apply.py` ab.
- Sperre: Steht in der DB nicht mehr genau der alte Wert aus der Prüfung, bricht `apply.py` ab.
- Eine Transaktion, jedes UPDATE genau 1 Zeile, Kontrolle vor und nach dem COMMIT.
- Backup der ganzen Tabelle `indicator_metadata` nach `../country-intelligence-backups/agent/` (bis 29.11.2026 `backups/agent/`) (die letzten 5 bleiben)
  und `rueckgaengig.sql` im Lauf-Ordner (alte Werte; `-- COMMIT;` erst bewusst einkommentieren).
- `apply.py` setzt `metadata_reviewed_at`. Schon freigegebene Indikatoren zeigt `review.py` immer an.

## Metadaten v3 (Regeln, Kurzfassung)

Die Regeln stehen als Spaltenkommentare in der DB und werden von der Auto-Prüfung kontrolliert:

- `description`: genau ein Satz, höchstens 200 Zeichen, sachlich mit gängigen Fachwörtern (prevalence, share,
  per capita), keine Alltagssprache; Schwellen und Methode in `key_info`; hoher Wert = „mehr davon“
- `data_origin`: Beruht der Wert auf einer eigenen Beobachtung dieses Land-Jahres? Ja → Art der Beobachtung,
  nein → `model_estimate`. Nur wenn eindeutig, sonst leer. Zählt nicht für die Sicherheitsstufe.
- `key_info`: 1 bis 5 Kernpunkte, jeder belegt; eigene Hinweise beginnen mit „Note:“
- `producer_definition`: wörtlich aus der Quelle, sonst leer
- `unit`: nur echte Maßeinheit ohne Wertebereich, bei Indizes/Stufen leer
- `scale_type`, `direction`, `data_origin`, `temporal_type`: feste Wertelisten
- `scale_min`/`scale_max`: nur wenn von der Quelle genannt oder mathematisch fest
- `value_labels`: nur bei ordinal/binary/categorical, Format `0 = …; 1 = …`
- `reference`: Abschnitt, nicht Seite · `keywords`: 3–8, Deutsch und Englisch

Schema eingefroren bis 5 Quellen vollständig beschrieben sind. Neue Ideen in den Backlog.

## Leitfaden nach Notion

```bash
python3 -m ci.agent.helpers.leitfaden_notion <lauf>   # erzeugt leitfaden_notion.md mit ausklappbaren Abschnitten
```
Die Übertragung auf die Notion-Seite der Quelle erledigt Claude im Chat, ruft die Seite danach neu ab und prüft, dass der Laufname unter „Herkunft und Belege“ steht. Erst dann den Lauf mit `--erledigt "Notiz" --notion <url>` abschließen. Ohne URL und `leitfaden_notion.md` bricht der Befehl ab. Bis dahin bleibt der Lauf mit `--notion-offen` in der offenen Liste.

## Dateien

| Datei | Zweck |
|---|---|
| `secretary.py` | Agent starten (Prompt mit allen Regeln) |
| `check.py`, `review.py`, `apply.py`, `status.py` | Schritte 2 bis 4 und Überblick |
| `batch.py` | Mehrere Pakete einer Quelle nacheinander (feste Code-Listen, nichts doppelt) |
| `beschreibung.py` | Nur `description` eines Laufs nach der aktuellen Regel neu formulieren |
| `lib/tools.py` | Werkzeuge des Agenten (SQL nur lesend, Dateien, Download, PDF-Text) |
| `lib/selfcheck.py` | Werkzeug `self_check` (Auto-Prüfung für den Agenten) |
| `lib/checks.py` | Auto-Prüfung (Regeln v3, Belege, Datenauffälligkeiten) |
| `lib/sqlfile.py` | Liest Vorschlagsdateien (Texte, Zahlen, Listen, NULL) |
| `lib/decisions.py`, `lib/runs.py` | Entscheidungen (`review.json`) und Lauf-Ordner/Status |
| `../gemeinsam/db.py` | Verbindungen; `connect_write` nur für `apply.py` |
| `helpers/` | Einmal- und Hilfsskripte (Weltbank-API, Leitfaden → Notion) |

## Serien (Vorlage)

Mehrere Läufe nacheinander, nie zwei Serien parallel. Bis 29.11.2026 gab es dafür je Serie ein eigenes Skript `serie_<datum>.sh` (sechs Stück, entfernt, in der Git-Historie unter `scripts/agent/`). Alle teilten sich dieselben Bausteine; hier steht die Vorlage aus der letzten Serie (26.11.2026, Leitfäden und Kästen). Eine neue Serie legt Julian als `scripts/serien/serie_<datum>.sh` an (Start: `caffeinate -i bash scripts/serien/serie_<datum>.sh`), mit diesen Bausteinen, einem Kopfkommentar (was läuft, wann Stopp) und den Aufrufen am Ende. Die Variable `G` ist der gemeinsame Auftragstext für Leitfäden und gehört vor die Aufrufe.

```bash
# Ablage: scripts/serien/serie_<datum>.sh (zwei Ebenen unter der Repo-Wurzel)
cd "$(dirname "$0")/../.." || exit 1
LOG="logs/sekretaer_serie_<datum>.log"
OUT="runs"
WARTE_MIN=40
GRENZE_USD="${GRENZE_USD:-2.5}"   # Gesamtgrenze der Serie in USD (rechnerisch), Punkt als Dezimalzeichen
MARKE="logs/.serie_<datum>.start"  # Läufe mit protokoll.md neuer als diese Datei gehören zur Serie
declare -a ERG=()
mkdir -p logs; touch "$MARKE"

# Kosten und Grenze nur über ci.agent.serie, nie mit awk oder printf rechnen (CI-205: awk las unter
# de_DE.UTF-8 „0.43“ als 0, die Grenze griff nie). Jeder Exit ungleich 0 von budget_frei heißt „nicht starten“.
kosten_serie() { python3 -m ci.agent.serie kosten --seit "$MARKE"; }
budget_frei()  { python3 -m ci.agent.serie frei --seit "$MARKE" --grenze "$GRENZE_USD"; }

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

leitfaden() {  # $1 Thema (ohne _leitfaden), $2 Präfix, $3 Budget, $4 Auftrag
  local t="$1_leitfaden" p="$2" budget="$3" auftrag="$4" d v last
  d=$(ok_leitfaden "$t")
  if [ -n "$d" ]; then ERG+=("$t: schon fertig ($(basename "$d")), nicht neu geschrieben"); return; fi
  for v in 1 2 3; do
    if ! budget_frei; then ERG+=("$t: NICHT gestartet, Grenze $GRENZE_USD USD (bisher $(kosten_serie))"); return 1; fi
    echo "=== $(date +%H:%M) Leitfaden $t (Versuch $v, Serie bisher $(kosten_serie) USD)" | tee -a "$LOG"
    python3 -m ci.agent.secretary "$auftrag $G" --thema "$t" --budget "$budget" --max-turns 120 2>&1 | tee -a "$LOG"
    d=$(ok_leitfaden "$t"); [ -n "$d" ] && break
    last=$(ls -d "$OUT"/*_sekretaer_"$t" 2>/dev/null | sort | tail -1)
    if limit_abbruch "$last" && [ "$v" -lt 3 ]; then verwerfen_und_warten "$last"; else break; fi
  done
  if [ -z "$d" ]; then ERG+=("$t: Leitfaden NICHT fertig"); return; fi
  if kasten_ok "$d" "$p"; then ERG+=("$t: Leitfaden + Kasten ok ($(basename "$d"))")
  else ERG+=("$t: Leitfaden ok, Kasten NICHT sauber – pruefung.md ansehen ($(basename "$d"))"); fi
}

kasten() {  # $1 Präfix, $2 Thema des alten Leitfadens (z. B. wb_leitfaden), $3 Zusatz zum Auftrag (optional)
  local p="$1" quelle t d v last
  t="$(echo "$2" | sed 's/_leitfaden$//')_kasten"
  for d in $(ls -d "$OUT"/*_sekretaer_"$t" 2>/dev/null | sort -r); do
    if kasten_ok "$d" "$p" && ! grep -q '"status": "verworfen"' "$d/status.json"; then
      ERG+=("$t: schon sauber ($(basename "$d")), nicht neu geschrieben"); return 0; fi
  done
  quelle=$(ok_leitfaden "$2")
  if [ -z "$quelle" ]; then ERG+=("$t: KEIN fertiger Leitfaden-Lauf für $2 gefunden"); return 1; fi
  for v in 1 2 3; do
    if ! budget_frei; then ERG+=("$t: NICHT gestartet, Grenze $GRENZE_USD USD (bisher $(kosten_serie))"); return 1; fi
    echo "=== $(date +%H:%M) Kasten $t aus $(basename "$quelle") (Versuch $v, Serie bisher $(kosten_serie) USD)" | tee -a "$LOG"
    python3 -m ci.agent.secretary "$p. ${3:-}" --thema "$t" --kasten-aus "$(basename "$quelle")" --praefix "$p" \
      --budget 0.5 --max-turns 40 2>&1 | tee -a "$LOG"
    last=$(ls -d "$OUT"/*_sekretaer_"$t" 2>/dev/null | sort | tail -1)
    if limit_abbruch "$last" && [ "$v" -lt 3 ]; then verwerfen_und_warten "$last"; else break; fi
  done
  if kasten_ok "$last" "$p"; then ERG+=("$t: Kasten ok ($(basename "$last"))"); return 0; fi
  ERG+=("$t: Kasten NICHT sauber – pruefung.md ansehen ($(basename "$last"))"); return 1
}

G="<gemeinsamer Auftragstext für Leitfäden>"

# Aufrufe: leitfaden <thema> <PRÄFIX> <Budget> "<Auftrag>"   und   kasten <PRÄFIX> <thema_leitfaden> ["<Zusatz>"]
leitfaden ghi GHI 0.8 "GHI (Global Hunger Index, 1 Code GHI:*). Loader: <Pfad>. $G"
kasten KOF kof_leitfaden

echo; echo "===== Zusammenfassung =====" | tee -a "$LOG"
for z in "${ERG[@]}"; do echo "$z" | tee -a "$LOG"; done
echo "Rechnerische Kosten der Serie: $(kosten_serie) USD (Grenze $GRENZE_USD)" | tee -a "$LOG"
```

Wiederanlauf am Nutzungslimit: Lauf verwerfen, 40 Minuten warten, höchstens drei Versuche je Schritt. Gesamtgrenze: Vor jedem Versuch prüft `budget_frei` die Summe aller Läufe seit der Startmarke (`python3 -m ci.agent.serie`, Punkt als Dezimalzeichen unabhängig von der Locale; Test: `LC_ALL=de_DE.UTF-8 python3 -m pytest tests/test_serie.py -q`). Wiederholbar: Fertige Leitfäden und saubere Kästen werden nicht neu geschrieben.

## Wenn etwas hakt

- `ModuleNotFoundError` → venv nicht aktiv: `source venv/bin/activate`
- SQL in der Shell getippt (`syntax error near unexpected token`) → `psql -d country_intelligence -c "…"`
- `apply.py` bricht ab → nichts ist passiert (Rollback). Meldung lesen, meist hilft `review.py` neu.
- Agent-Lauf zu teuer oder hängt → `--budget` und `--max-turns` begrenzen beides.
- Richtwert (WB, 10.11., rechnerisch): ≈ 0,07 USD je Indikator, ein 40er-Paket 2,70–3,20 USD. Sonnet-Pilot 11.11.: ≈ 0,057 USD je Vorschlag. Laufende Zahlen: Notion „Sekretär – Performance“.
