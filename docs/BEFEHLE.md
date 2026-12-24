# Befehle – Country Intelligence

**Stand:** 29.11.2026 · freigegeben von Julian am 29.11.2026. Jeder Befehl ist gegen den Code geprüft (Skriptkopf, `argparse` bzw. `sys.argv`, Kopf der SQL-Datei). Wo etwas nur aus einer Chat-Doku stammt, steht es dabei.

**Platzhalter:** `<lauf>`, `<datei>` usw. vor dem Ausführen durch den echten Namen ersetzen. Bleiben sie stehen, liest die Shell `<` als Umleitung und bricht ab; es passiert nichts. Wo ein Befehl schreibt, stehen stattdessen Variablen mit Prüfung.

**Wo läuft was:** *Shell* = Terminal auf dem Mac, im Repo-Stamm `~/Projekte/country-intelligence`, mit aktivem venv (Prompt zeigt `(venv)`). *psql* = innerhalb von `psql` nach dem Verbinden. Loader und Agent mit `python3 -m ci.…` starten, Betriebsskripte mit `python3 scripts/…`.

> **Vorsicht, zwei Arten von Loadern.** Die neuen Loader (Tabelle in Abschnitt 4) machen ohne Option nur einen **Trockenlauf** und schreiben erst mit `--schreiben`. **Die übrigen 50 Loader haben keine Optionen und schreiben sofort** (alle enthalten `commit()`). 17 Loader sind wegen CI-172 gesperrt und brechen mit Meldung ab.

## 0. Grundlagen (Shell)
- `cd ~/Projekte/country-intelligence` – in den Repo-Stamm wechseln.
- `source venv/bin/activate` – Python-Umgebung des Projekts einschalten; `deactivate` schaltet sie aus. Ohne venv: `ModuleNotFoundError`.
- `caffeinate -i python3 -u <skript> | tee -a logs/<name>.log` – lange Läufe: Mac schläft nicht ein (`caffeinate -i`), Ausgabe sofort sichtbar (`-u`) und zugleich im Log (`tee -a`). **Nicht für `review.py`/`apply.py`** (interaktiv).

## 1. Datenbank
- `psql -d country_intelligence` – Shell: interaktiv mit der DB verbinden; `\q` beendet.
- `psql -d country_intelligence -X -c "SELECT count(*) FROM indicators;"` – Shell: eine Abfrage ohne interaktive Sitzung. `-X` lässt `~/.psqlrc` weg (wichtig in Skripten und Dateiausgaben).
- `psql -d country_intelligence -X -f <datei>.sql > reports/<bereich>/<name>.txt 2>&1` – Shell: SQL-Datei ausführen, Ausgabe **und Fehler** (`2>&1`) in eine Datei.
- `scripts/db_lesen.sh "SELECT …"` oder `scripts/db_lesen.sh -f <datei>.sql` – Shell: nur lesender Zugang als `ci_agent_readonly` (für Claude Code, CI-23). Lehnt Backslash-Befehle ab. Stand 28.11.: Ablehnungen mit Attrappe statt `psql` geprüft; Abfrage gegen die DB von Julian ausgeführt (`current_user` = `ci_agent_readonly`).
- **DBeaver** (eigene SELECT-Abfragen, Entscheidung 13.12.): Neue Verbindung → PostgreSQL; Host, Port und Datenbank wie in `.env` (`DB_HOST`, `DB_PORT`, `DB_NAME`), Benutzer `ci_agent_readonly`, Passwort = `DB_AGENT_PASSWORD` aus `.env`. Unter „Verbindungseinstellungen → Allgemein“ **„Schreibgeschützte Verbindung“** (Read-only connection) anhaken; unter „Treibereigenschaften“ `options` = `-c default_transaction_read_only=on -c statement_timeout=60000` (wie `db_lesen.sh`). Prüfen: `SELECT current_user, current_setting('transaction_read_only');` muss `ci_agent_readonly | on` zeigen. Abfrage ausführen mit `Cmd+Enter`. Migrationen nie in DBeaver.
- In psql: `\dt politics.*` (Tabellen eines Schemas), `\d indicators` (Spalten einer Tabelle), `\x` (breite Zeilen untereinander), `\pset pager off` (Pager aus; steht schon in `~/.psqlrc`).
- `REFRESH MATERIALIZED VIEW indicator_coverage;` – psql: Abdeckungs-Übersicht nach jedem Laden neu berechnen.
- **Readiness-Check v7 und historische Einheiten** (nur lesend, Sitzung read only) – Shell, Repo-Wurzel. Erste Zeile **einzeln** laufen lassen: Nur bei „accepting connections“ weiter (sonst z. B. alte `postmaster.pid` nach Neustart). Danach beide Läufe mit Git-Stand im Bericht. Letzte Zeile: zählt `ERROR` je Bericht, Soll **0** (der Readiness-Check läuft bei einem Fehler bewusst weiter, der Fehler steht dann nur in der Datei):

      pg_isready -d country_intelligence
      T=$(date +%Y%m%d_%H%M); C=$(git rev-parse --short HEAD)
      psql -d country_intelligence -X -v commit="$C" -f sql/checks/2026-11-15_readiness_check.sql > reports/readiness/stand_$T.txt 2>&1; echo "Exit stand: $?"
      psql -d country_intelligence -X -v commit="$C" -v ON_ERROR_STOP=1 -f sql/checks/2026-12-12_historische_einheiten_check.sql > reports/readiness/hist_$T.txt 2>&1; echo "Exit hist: $?"
      grep -c ERROR reports/readiness/stand_$T.txt reports/readiness/hist_$T.txt

## 2. Backup (vor jeder Migration und jedem schreibenden Loader)
- Voll-Backup – Shell. Die erste Zeile setzt das Thema, `test ! -e` verhindert, dass ein vorhandenes Backup überschrieben wird:

      THEMA=ci177; F="../country-intelligence-backups/db_backup_$(date +%Y%m%d)_vor_${THEMA}.dump"; test ! -e "$F" && pg_dump -Fc -U postgres country_intelligence > "$F" && ls -l "$F"

- `bash scripts/backup_drive.sh` – Shell: Wochen-Backup von Hand anstoßen (Dump in den Drive-Ordner; löscht nichts).
- Zeitplan: launchd, **sonntags 20:00** (`scripts/launchd/de.julian.ci-backup.plist`). `launchctl start de.julian.ci-backup` testet ihn sofort (so laufen Hintergrundprozesse mit ihren echten Rechten); `launchctl load` / `unload ~/Library/LaunchAgents/de.julian.ci-backup.plist` schaltet ihn ein oder aus. Log: `logs/backup.log`.
- **Wiederherstellen** – Shell auf dem Mac, immer zuerst in eine **Test-DB**, nie über `country_intelligence`. Die Rolle `ci_agent_readonly` muss es vorher geben, sonst fehlen die Leserechte (108 übergangene Fehler, Probelauf 23.12.). Auf dem Mac gibt es sie schon, auf einem neuen Rechner einmal in psql: `CREATE ROLE ci_agent_readonly LOGIN;` (Passwort danach mit `\password ci_agent_readonly`).

      F=../country-intelligence-backups/<dump>; ls -l "$F"
      createdb ci_restore_test
      pg_restore -j 4 --no-owner --exit-on-error -d ci_restore_test "$F"; echo "Exit $?"
      psql -X -P pager=off -d ci_restore_test -c "SELECT (SELECT count(*) FROM indicators) AS werte, (SELECT count(*) FROM indicator_metadata) AS codes, (SELECT count(*) FROM trade.trade_products) + (SELECT count(*) FROM trade.trade_partners) AS handelszeilen"

  Soll: `Exit 0` und dieselben drei Zahlen wie in der DB zum Zeitpunkt des Dumps. Dump vom 22.12.: 5.566.772 Werte, 757 Codes, 9.443.845 Handelszeilen. Die Test-DB danach mit `dropdb ci_restore_test` entfernen (Name genau lesen). Die echte DB aus einem Dump ersetzen: nur nach Absprache.

## 3. Migrationen (`sql/migrations/`)
Muster seit 24.11.: Die Datei setzt `ON_ERROR_STOP`, öffnet `BEGIN` selbst und macht ohne Variable **ROLLBACK**. Neue Dateien heißen `ENTWURF_…`, bis Julian sie geprüft hat.
- **Datei festlegen** – Shell, einmal je Migration (Beispiel: die CI-171-Migration; Namen anpassen). Die Logdatei bekommt den Migrationsnamen und die Laufzeit, damit nichts überschrieben wird:

      M=sql/migrations/2026-11-24_ci171_kleinpunkte.sql; L="reports/migrations/$(basename "$M" .sql)_lauf_$(date +%Y%m%d_%H%M)"; test -f "$M" && echo "$M → $L"

- **Vorher lesen und vorhersagen** (`docs/ARBEITSREGELN.md` §14): die Datei in VS Code öffnen, die Lesekarte oben lesen und die erwarteten Kontrollzahlen (vorher, nachher, Differenz) notieren. Nach dem Lauf stehen erwartet, Probe und nachher in der Commit-Nachricht. *Neu 13.12., Pilot an M1–M3 von DB 1.5.*
- **Probelauf** (zeigt alle Kontrollzahlen, speichert nichts) – Shell: `psql -d country_intelligence -X -f "$M" > "${L}_probe.txt" 2>&1`
- **Ausführen** (COMMIT) – Shell, erst nach Backup und gelesenem Probelauf: `psql -d country_intelligence -X -v ausfuehren=1 -f "$M" > "$L.txt" 2>&1`
- Danach: Log lesen, die mitgelieferte Kontrollabfrage laufen lassen, `REFRESH MATERIALIZED VIEW indicator_coverage;`, Statistik auffrischen (Shell: `psql -d country_intelligence -X -c "ANALYZE;"`, ändert keine Daten), Readiness-Check.
- *Ältere Migrationen bis 15.11.* stehen mit `-v ON_ERROR_STOP=1 --single-transaction` im Kopf; für die gilt ihr eigener Kopf.

## 4. Loader (`src/ci/loader/`)
**Neue Loader mit Trockenlauf** (ohne Option: lesen, mit der DB vergleichen, nichts schreiben):

| Loader (`python3 -m ci.loader.…`) | Schreiben | weitere Optionen |
|---|---|---|
| `fh` | `--schreiben` | `--datei`, `--ohne-1982-1989` (Altverhalten) |
| `henley`, `kof` | `--schreiben` | `--datei` |
| `fsi`, `gitoc`, `polity5` | `--schreiben` | `--datei` |
| `ti`, `whr`, `hofstede`, `ghi` | `--schreiben` | `--datei` |
| `who.who` (CI-174, liest direkt aus der WHO-API) | `--schreiben` | `--codes`, `--rohdaten ORDNER` (beim Schreiblauf angeben, P1) |

**Länder-Modul** (`src/ci/gemeinsam/laender/`, Regeln im README dort):
- `python3 -m ci.gemeinsam.laender.countries` – Shell: vergleicht `stamm/countries.csv` Spalte für Spalte mit der Tabelle `countries`, schreibt nichts; `--schreiben` übernimmt neue und geänderte Länder (löscht nie).
- `python3 -m ci.gemeinsam.laender.zuordnung FH` – Shell: prüft die Liste einer Quelle gegen `countries` (nur lesend); bei eigenen Kürzeln `--art eigen` (POLITY5, HOFSTEDE).

**Rohdaten** (`data/raw/<kürzel>/<version>/`, Kürzel und Version in `src/ci/gemeinsam/quellen.csv`):
- `python3 scripts/rohdaten_index.py` – Shell: erzeugt `data/raw/INDEX.md` und die Themen-Ansicht `data/nach_thema/` neu, nach jeder Änderung an `quellen.csv`.

**Mit eigenem Ablauf:**
- `python3 -m ci.loader.ilo --trocken` – lädt Rohdaten nach `data/raw/ilo/<datum>/` und vergleicht mit der DB. `… --trocken --rohdaten <datum>` vergleicht erneut mit schon geladenen Rohdaten, `… --rohdaten <datum>` schreibt aus genau diesen Rohdaten.
- `python3 -m ci.loader.comtrade --laender USA,DEU,BOL --jahre 2008-2012 --trocken` – Testlauf (Beispiel vom 11.11.); weitere Optionen `--pipeline`, `--state`. Tageslimit der API, Fortsetzung über `data/state/comtrade_v2.json` (Test- und Trockenläufe: `comtrade_v2_test.json`).
- `ci.loader.cow` (`--interstate`, `--intrastate`), `ci.loader.ndgain` (`--gain`, `--vulnerability`, `--readiness`): Optionen wählen Dateien, **kein Trockenlauf**.

**Tests** (Länder-Modul und WHO) – Shell: `python3 -m pytest tests/laender tests/loader/test_who.py -q`

## 5. Sekretär-Agent (`src/ci/agent/`, liest die DB nur als `ci_agent_readonly`)
Ablauf: **Lauf → Auto-Prüfung → `review.py` (Julian) → `apply.py` (Julian)**. Der Lauf-Name ist der Ordnername unter `runs/`; ein eindeutiger Anfang reicht (z. B. `2026-11-25_2116`).
- `python3 -m ci.agent.status` – offene Läufe mit dem nächsten Befehl je Lauf. `--alle` alle Läufe; `status.py <lauf>` Verlauf eines Laufs.
- `python3 -m ci.agent.status <lauf> --erledigt "Notiz"` – Lauf ohne SQL abschließen. Bei Leitfaden-Läufen Pflicht: `--notion <url>` der Datensatz-Seite und `leitfaden_notion.md` im Lauf-Ordner.
- `python3 -m ci.agent.status <lauf> --notion-offen "Notiz"` – Leitfaden geprüft, Notion-Seite steht aus; bleibt in der offenen Liste und holt einen ohne URL erledigten Lauf zurück.
- `python3 -m ci.agent.status <lauf> --verwerfen "Grund"` – Lauf verwerfen.
- `python3 -m ci.agent.secretary "Auftrag" --thema <thema> --budget 1.0` – freier Auftrag (Standard: `--model sonnet`, `--max-turns 80`). Leitfaden: `--thema <quelle>_leitfaden`. Kasten-Modus: `--kasten-aus <leitfaden-lauf> [--praefix <PRÄFIX>]`.
- `python3 -m ci.agent.batch WB --vorschau` – zeigt, welche Indikatoren dran wären; `batch.py WB --paket 40 --anzahl 3` startet Pakete (`--domain`, `--budget` 4.0, `--model sonnet`). Stoppt beim ersten nicht sauberen Lauf.
- `python3 -m ci.agent.check <lauf>` – Auto-Prüfung von Hand wiederholen.
- `python3 -m ci.agent.review <lauf>` – **Julian**: Prüfung, Tasten **j** (übernehmen) · **k** (übernehmen + Datenproblem nach `known_issues`) · **n** (verwerfen) · **a** (abbrechen). Nicht durch `tee`.
- `python3 -m ci.agent.apply <lauf>` – **Julian**: einziges schreibendes Skript (Backup, Transaktion, Kontrolle vor und nach COMMIT). Nicht durch `tee`.
- `python3 -m ci.agent.beschreibung <lauf>` – nur `description` eines Laufs neu formulieren; `… --uebernehmen` übernimmt sie.
- `python3 -m ci.agent.helpers.leitfaden_notion <lauf>` – Leitfaden in Notion-Format umwandeln.
- **Serien** (mehrere Läufe nacheinander, nie zwei parallel): `caffeinate -i bash scripts/serien/serie_<datum>.sh`. Jede Serie beschreibt im Kopf, was sie tut; Log in `logs/sekretaer_serie_<datum>.log`. Vorlage mit den Bausteinen: `src/ci/agent/README.md`, Abschnitt „Serien (Vorlage)“ (die alten sechs Serien-Skripte sind seit 29.11.2026 entfernt).
- Helfer, nur lesend: `python3 -m ci.loader.wb.abgleich` (WB-Werte gegen API; `--von 2015 --bis 2024 --limit --neu`), `python3 -m ci.loader.who.dims_check [CODE …]` (WHO-Dimensionen je Code).

## 6. Quellenverzeichnis
- `python3 scripts/check_sources.py` – prüft `docs/SOURCES_AVAILABLE.md` und `SOURCES_CANDIDATES.md` (Aufbau, Eindeutigkeit); `--db` gleicht zusätzlich mit der DB ab (nur lesend).
- Neu erzeugen: erst das Inventar (`psql … -f sql/checks/2026-11-10_quelleninventar.sql > <inventar>.txt 2>&1`), dann `python3 scripts/gen_sources_available.py <inventar>.txt docs/SOURCES_AVAILABLE.md`. *Ablageort des Inventars seit 29.11.2026: `reports/` (Stufe A von CI-188, vorher `scripts/agent/output/`).*

## 6a. Datenkarte (`docs/DATENKARTE.md`, `docs/datenkarte/`)
- **Neu erzeugen** – Shell, venv aktiv, nach jeder Migration und bei `/sessionende`: `PYTHONPATH=src python3 scripts/datenkarte.py`. Liest nur als `ci_agent_readonly`; bricht ab, wenn `indicator_coverage` nicht zum Bestand passt (dann erst in psql `REFRESH MATERIALIZED VIEW indicator_coverage;`).
- **Prüfen, ob aktuell** – Shell: `PYTHONPATH=src python3 scripts/datenkarte.py --pruefen` (Exit 1 = veraltet).
- **Standard-Abzug** je Indikator (Grundlage für Karte, PDF-Karten, Übersichtsseite) – Shell: `scripts/db_lesen.sh -f sql/queries/standard_abzug_indikatoren.sql`.

## 7. Git (öffentliches Repo)
- **Standardweg ist VS Code, Source Control** (`Ctrl+Shift+G`, Ablauf `docs/ARBEITSREGELN.md` §14): je Datei den Diff ansehen, einzeln mit dem „+“ an der Datei stagen (nur Zeilen: markieren → Rechtsklick „Ausgewählte Bereiche stagen“), Nachricht selbst schreiben, Commit, dann Push. **Nie** das „+“ an der Gruppe „Änderungen“ (= alles stagen) und **nie** „Änderungen verwerfen“ (löscht neue Dateien endgültig). Die Befehle unten bleiben für das Terminal.
- `git status` – was geändert oder neu ist. **Vor jedem Commit.**
- `git --no-pager diff <datei>` – Änderungen ansehen, ohne Pager (in `less` würde eingefügter Text Befehle starten; Beenden dort mit `q`).
- `git --no-pager log --oneline -10` – letzte Commits.
- `git add <datei1> <datei2>` und `git commit -m "…"` – **Dateien einzeln adden, nie `git add .`**; `git push` danach. Commit und Push macht Julian.

## 8. Claude Code
- `python3 scripts/token_abzug.py --von 2026-11-24 --projekt country-intelligence` (Shell, Repo-Wurzel, ohne venv) – Token-Verbrauch je Arbeitsschritt aus den lokalen Sitzungsdateien, drei CSVs nach `reports/`. Täglich automatisch: `--tageweise --ziel reports/verbrauch` per launchd (`scripts/launchd/de.julian.ci-token-abzug.plist`, 12:00); `launchctl start de.julian.ci-token-abzug` testet sofort, Log `logs/token_abzug.log`.
- `/model` zeigt das aktive Modell, `/model sonnet` bzw. `/model opus` wechselt (wird als Standard gespeichert). `/status` zeigt Sitzung und Modell, `/usage` den Verbrauch gegen die Limits (nur lokaler Verlauf dieses Rechners). `/clear` leert den Kontext zwischen unabhängigen Aufgaben.

---
Herkunft: Skriptköpfe und Optionen per `grep` am 28.11.2026 (`scripts/agent/*.py`, `scripts/agent/helpers/*.py`, `scripts/pipeline/**/load_*.py`, `scripts/check_sources.py`, `scripts/gen_sources_available.py`, `scripts/backup_drive.sh`, `scripts/launchd/de.julian.ci-backup.plist`), Köpfe von `sql/checks/2026-11-15_readiness_check.sql` und `sql/migrations/2026-11-24_ci171_kleinpunkte.sql`, Prüfung „Loader ohne Optionen enthalten `commit()`“ (50 von 50) und Sperrvermerke CI-172 per `grep`; Restore-Weg und Comtrade-Beispiel aus den Chat-Dokus 25.10. und 11.11.; Claude-Code-Befehle aus CLAUDE.md (Doku code.claude.com, abgerufen 27.11.).
