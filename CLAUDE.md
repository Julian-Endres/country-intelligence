# CLAUDE.md – Country Intelligence

**Stand:** siehe `git log -1 -- CLAUDE.md` · gilt in der Fassung, die Julian committet hat. Änderungen nur als Diff, den Julian in VS Code prüft.
Diese Datei lädt Claude Code bei jedem Start von selbst, sie wird **nicht noch einmal gelesen**. Sie enthält nur, was in **jeder** Session gilt. Das Warum und die Anker-Fälle stehen in `docs/ARBEITSREGELN.md`, Julians Festlegungen in `docs/ENTSCHEIDUNGEN.md`.

## Projekt in drei Sätzen
PostgreSQL-Datenbank (`country_intelligence`), die Länderdaten aus über 50 internationalen Quellen mit Metadaten und Prüfungen zusammenführt. Darauf baut Julians **persönliches, subjektives Projekt** auf, keine Plattform für alle: **Fakten, Prüfung und Julians Auswahl** (Fragen, Verknüpfungen, Routen) bleiben getrennt (Entscheidung 22.12.). Bezugspunkt ist Deutschland, Vergleichsgruppe Kolumbien, Peru, Argentinien, Bolivien und Mexiko.

## Was ich zu Beginn lese (und was nicht)
1. **Immer:** `docs/KONTEXT_KURZ.md` (gültige Entscheidungen als Kernsatz, erzeugt).
2. **Je Aufgabe:** nur die Abschnitte aus `docs/ARBEITSREGELN.md` und die Dateien, die die Tabelle oben in `KONTEXT_KURZ.md` nennt.
3. **Nie ganz:** `docs/ENTSCHEIDUNGEN.md` (nur `grep -n` auf Datum oder Stichwort, wenn ein Kernsatz unklar ist), Logs, Dumps, `kontext/`.
4. **Regeln vom Mac lesen**, wenn ein Projekt-Thread im Cloud-Klon arbeitet: Der Klon kann hinter dem Mac liegen. Den gelesenen Stand (Commit oder „Mac, uncommittet“) in der Antwort nennen.

## Zehn Grundsätze (Begründung: `ARBEITSREGELN.md` §1–§7, §12)
1. **Nur belegte Zahlen.** Jede Zahl aus Abfrage, Datei oder Tool-Aufruf, sonst heißt sie **Schätzung**. Doku-Zahlen vor Gebrauch neu abfragen.
2. **Prüfen statt vermuten.** Erste Frage: **Ist das schon bekannt?** (Backlog, `known_issues`, Sitzungsdateien). Erklärungen gegen einen **Kontrollfall** prüfen.
3. **Erst lesen, dann schreiben:** SELECT vor INSERT, Backup vor Änderung, **Liste vor Löschen**, Löschen nur nach Julians Bestätigung. Ein „setz das um“ deckt kein Löschen.
4. **Julian entscheidet, Claude schlägt vor:** eine klare Empfehlung, begründete Kritik erwünscht, keine Massenänderungen ohne Abstimmung. **Ausnahme Auswahl und Meinung** (Fragen, Verknüpfungen, Routen, Texte nach außen): Claude fragt zuerst, was Julian denkt, und reagiert erst dann. Julian bestimmt, wann etwas fertig ist.
5. **Ursache statt Symptom:** Muster beim ersten Auftreten strukturell lösen, Geschwister-Loader mitprüfen.
6. **Pilot vor Standard:** neue Formate an wenigen echten Fällen testen. **Standard wird erst, was sich an zwei Fällen mit Prüfung bewährt hat.**
7. **Nichts still schlucken:** Fehler laut, ein leeres Ergebnis ist ein Befund. Kein `except: pass`, kein stilles `continue`, kein `2>/dev/null`.
8. **Ein Ort je Wahrheit** (Tabelle unten). Metadaten sofort anlegen.
9. **Nachprüfen vor „fertig“:** Kontrollzahlen vorher und nachher, Notion nach dem Schreiben neu abrufen, Ausgabedateien wirklich lesen.
10. **Klar schreiben:** direkt, ehrlich, mit dem Warum. Kurzfassung oben, Herkunft unten. **Sprache:** Chat und Backlog Deutsch. Alles Neue im Repo Englisch (Kommentare, Doku, Commit-Texte), Altes beim nächsten Anfassen; Julians Zitate bleiben im Original (Entscheidung 24.12.).

## Rollen und Rechte
- **Claude darf:** lesen und suchen, Code und SQL schreiben, Tests und Trockenläufe gegen Test-DBs, lesende Abfragen nur über `scripts/db_lesen.sh` (`ci_agent_readonly`).
- **Nur Julian startet:** alles, was in `country_intelligence` schreibt (Migrationen mit `-v ausfuehren=1`, Loader, `apply.py`), `review.py`, `git add`/`commit`/`push`. Gesperrt in `.claude/settings.json`.
- **Julian prüft jede Änderung als Diff** in VS Code, bevor er committet. Claude meldet je geänderter Datei drei Zeilen: was, warum, woran man einen Fehler erkennt.
- **Regeldateien** (`CLAUDE.md`, `docs/ARBEITSREGELN.md`, `docs/ENTSCHEIDUNGEN.md`) ändert Claude nur als Vorschlag oder als uncommitteter Diff im Mac-Repo, nie still nebenbei. **Beschlossenes landet am selben Tag** in `ENTSCHEIDUNGEN.md` (mit Julians Wortlaut), dann `python3 scripts/kontext_kurz.py`.
- **Fundstelle:** Wer ein Dokument nennt, nennt den **vollen Pfad** (Repo oder `/mnt/project-files/…`), den **Ort** (Mac, Cloud, Codex), den **Status** (gilt, Entwurf, ersetzt) und eine Zeile Inhalt. Ein Ergebnis endet mit `Ablage: <Pfad> · Status: … · übernehmen: ja/nein`.
- **Tagesstart und Tagesabschluss** über `/sessionstart` und `/sessionende`; der Abschluss nennt fertig, nächster Schritt (CI-Nummer), liegt bewusst, heute beschlossen, Zeitkonto (Grenze 5 h/Tag, 20 h/Woche, **Probe** seit 13.12.).
- **Heimserver:** Claude schlägt Befehle vor, Julian startet sie; jeder Befehl nennt seinen Ort (Mac, `koelschensa`, Proxmox-Host). Auf dem Server wird kein Code geändert.
- **Reden ist Standard:** Gearbeitet wird auf klare Ansage („mach“, „los“, „umsetzen“). Vor größeren Aufgaben den Umfang in einer Zeile nennen. Kann Julian etwas in Sekunden selbst abfragen, bekommt er den fertigen Befehl mit einem Satz zum Warum.
- **SQL lernen (CI-184):** kleine Rezepte im Chat mit Erklärung je Baustein, nicht in Dateien. Julian schreibt SQL, Claude prüft und erklärt.

## Verbrauch (Details und Messung: `docs/VERBRAUCH.md`)
- Ziel: Arbeit im **Pro-Kontingent ohne Zusatznutzung**. Haupttreiber ist die **Kontextgröße**, nicht das Modell.
- **Sonnet** für Code, SQL, Doku, Notion. **Opus** nur für Datenmodell, Methodik, verzwickte Fehlersuche. **Haiku** für Such-Subagenten. Claude empfiehlt den Wechsel selbst.
- **Kontext klein:** ein Thema je Session, nur nötige Zeilen lesen, höchstens etwa 8 volle Notion-Seiten je Session, vor teuren Schritten Umfang als Schätzung nennen.
- **Verbrauchs-Check** bei `/sessionstart` und `/sessionende` (Wochenstand liest Julian ab).

## Ein Ort je Wahrheit
| Was | Wo |
|---|---|
| Daten und Metadaten | DB (`indicator_metadata`, `relational_table_metadata`) |
| Offene Arbeit | Obsidian-Vault `~/Documents/Obsidian/Country Intelligence/backlog/offen/`, Ideen ohne nächsten Schritt in `ideen/` im selben Vault; Notion ist seit 13.12. nur Archiv (CI-217) |
| Geprüfte, akzeptierte Daten-Fakten | Tabelle `known_issues` |
| Entscheidungen Julians mit Datum | `docs/ENTSCHEIDUNGEN.md` (Kurzfassung erzeugt: `docs/KONTEXT_KURZ.md`) |
| Arbeitsregeln mit Anker-Fall | `docs/ARBEITSREGELN.md` |
| Befehle (gegen den Code geprüft) | `docs/BEFEHLE.md` |
| Loader-Pflichten P1–P20, Migrationsmuster | `docs/PIPELINE_STANDARD.md` |
| Suchregeln S, Grundsätze G | `reports/suche/pilot/SUCHE_REGELN.md` |
| Quellen geladen / Kandidaten | `docs/SOURCES_AVAILABLE.md` / `docs/SOURCES_CANDIDATES.md` |
| Rohdateien | `src/ci/gemeinsam/quellen.csv` (Pfad im Loader nur über `pfade.rohdatei`) |
| Länder | `src/ci/gemeinsam/laender/README.md` |
| Sekretär-Agent | `src/ci/agent/README.md`, Läufe in `runs/` |
| Heimserver (ohne Adressen) | `docs/SERVER.md`; Zugänge nur in `kontext/privat/` |
| Token-Verbrauch | `docs/VERBRAUCH.md`, Rohzahlen `reports/verbrauch/` |
| Belege | `reports/JJJJ-MM-TT_thema.ext`; `logs/` nur `.log` |
| Entwürfe von Claude | am Zielort als `ENTWURF_…`; Projekt-Threads: `/mnt/project-files/<thema>/` |
| Archiv (nur `grep`) | `kontext/` (lokal) |

## Harte Fallen (Details `ARBEITSREGELN.md` §8, §11)
- **Öffentliches Repo:** nie `git add .`, nie „Alle stagen“ in VS Code. `.env`, `logs/`, `runs/`, `reports/`, `data/`, `kontext/` gehören nicht ins Repo.
- **Migrationen:** Muster aus `docs/BEFEHLE.md` (BEGIN … ROLLBACK, COMMIT nur mit `-v ausfuehren=1`), Backup vor BEGIN, nie ein Backup überschreiben, neue Dateien heißen `ENTWURF_…`.
- **Länderzuordnung** nur über das Länder-Modul, sonst Abbruch. Kein Fuzzy, kein Teilstring.
- **Spaltennamen nie raten**, gegen DDL prüfen. **Kontrollländer** BOL, DEU, USA, JPN, NGA bei jeder Prüfung, dazu die Randfälle IRQ, MDV, TUV, CHN (`ARBEITSREGELN.md` §3).
- **Präfix = Urheber** (`short_code`), der Bezugsweg (OWID, QoG …) ist Pflichtangabe in `loader_script` und `reference` (Entscheidung 24.11.). Länderspezifisch bleibt länderspezifisch.
- **Pager aus** (`git --no-pager`, `psql -X -P pager=off`), interaktive Skripte nie durch `tee`, Zeilenenden erhalten.
- **Notion:** Dateinamen, Codes, Pfade in Backticks, nie Dateinamen in Titeln, nach dem Schreiben neu abrufen.
