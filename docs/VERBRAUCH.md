# Verbrauch – Country Intelligence

**Stand:** 01.12.2026 · Messung läuft seit 01.12. täglich automatisch (launchd eingeschaltet, Testlauf 01.12. ohne Fehler, 05.11.–30.11. nachgeholt). Nächste Auswertung: nach einigen Wochen Daten, gemeinsam mit Julian.

## Kurzfassung
- **Woche 25.11.–01.12. (nur lokale Claude-Code-Sessions):** 1873 Schritte in 110 Sessions, **117,72 USD rechnerisch** (≈ 101,55 € zum Faktor 0,86 €/USD, Schätzung aus einer Abrechnung).
- **Kontext kostet, nicht die Antworten:** Cache schreiben 51,26 USD + Cache lesen 41,63 USD = 79 %, Output 24,81 USD.
- **Opus entgegen der Modellregel** (Shell, Notion, Thread-Posts, Schreiben auf Opus): 61,34 USD = **52 %** der Woche. Dieselben Tokens auf Sonnet: 30,67 USD weniger (Schätzung).
- **Spitzen:** vier 5-Stunden-Fenster (30.11. 10 Uhr bis 01.12. 16 Uhr) = 77 % der Woche; die teuerste Session (01.12.) allein 40,09 USD.

## Lehren (Pilot, nach weiteren Wochen nachprüfen)
1. **Kontext vor Modell.** Derselbe Sonnet-Schritt kostet bei 213.000 Tokens Kontext 0,086 USD, bei 29.000 Tokens 0,023 USD (fast das Vierfache). Lange Threads sind der Haupttreiber.
2. **Projekt-Threads starten auf Opus.** Die Regel „Sonnet als Standard“ greift dort nicht. Opus nur für die Entscheidung selbst.
3. **Thread-Posts und Checklisten sind auf Opus der teuerste Schritttyp** (0,20 USD je Stück bei ~370.000 Tokens Kontext), weil jeder Post den ganzen Kontext neu liest.
4. **Große Lesebrocken:** Pflichtlektüre 50.000–61.000 Zeichen je Session, Notion-Backlog-Abruf +50.000 Tokens Kontext, mehrfach alte Sitzungsdateien aus `~/.claude/projects` gelesen. Übergeben an den Thread zum Regeln-Lesen.

## Messweise
- **Skript:** `scripts/token_abzug.py` liest `~/.claude/projects/**/*.jsonl` (nur lesend) und schreibt vier CSVs: `_token_schritte` (ein API-Aufruf = ein Schritt), `_token_muster` (Stichprobe: teuerste Schritte, Wiederholungen, große Ergebnisse, Kontextsprünge, Opus nur lesend), `_token_fenster` (5-Stunden-Fenster × Modell × Befehlsart, mit Vergleich zur Modellregel), `_token_threads` (je Session: Schritte, USD, größter Kontext im Hauptzweig, Opus-Anteil, Titel; seit 03.12.).
- **Automatik:** launchd täglich 12:00 (`scripts/launchd/de.julian.ci-token-abzug.plist`), je fehlendem Tag bis gestern eine Datei je Art in `reports/verbrauch/`, Log `logs/token_abzug.log`. Holt bis 30 Tage nach.
- **Grenzen:** Nur lokale Sessions. claude.ai-Chats und Cloud-Threads fehlen, obwohl sie vom selben Kontingent ziehen. `usd_rechnerisch` = Tokens × Listenpreis, kein Abo-Verbrauch; Prozent des Pro-Limits sind nicht berechenbar (Anthropic nennt das Limit nicht in Tokens). Der Wochenstand aus `/usage` bleibt die Referenz.
- **Dateiformat (geprüft am echten Lauf 01.12.):** Claude Code schreibt eine Antwort in mehrere Zeilen mit gleicher `message.id`/`requestId` (6141 Doppelzeilen in 30 Tagen, zusammengefasst); `<synthetic>`-Zeilen sind keine API-Aufrufe (4). Bei rund 40 % der Schritte bleibt der Titel in `_token_schritte` leer, weil Thread-Sessions mit einer Systemnachricht beginnen. `_token_threads` nimmt deshalb zuerst die Zeilen `custom-title` und `ai-title` (Spalte `titel_quelle`), ab 03.12.
- **Umfang:** Der automatische Lauf zählt alle lokalen Projekte (kein `--projekt`-Filter), die Wochenauswertung 25.11.–01.12. nur `country-intelligence`.
- **Preise:** im Skript (`PREISE`), Anthropic-Liste Stand 03.11.2026. Cache-Lesen Haiku 5.5 als Regelfall 0,1 × Input angesetzt (Schätzung).

## Verlauf
| Zeitraum | Schritte | USD rechnerisch | Opus-Anteil USD | Abweichung Modellregel | Quelle |
|---|---|---|---|---|---|
| 25.11.–01.12. (nur `country-intelligence`) | 1873 | 117,72 | 55 % | 52 % | `reports/2026-12-01_token_*.csv` |
| 05.11.–30.11. (alle lokalen Projekte, Nachholung) | 3280 | 155,12 | 46 % | 43 % | `reports/verbrauch/` |

---
Herkunft: Lauf `scripts/token_abzug.py --von 2026-11-24 --projekt country-intelligence` am 01.12.2026 (Julian), Auswertung der drei CSVs in `reports/` am 01.12.; erster automatischer Lauf am 01.12. (`logs/token_abzug.log`, Summen aus den Fenster-CSVs); Umrechnung € aus ARBEITSREGELN Abschnitt 13 (IMDB-Lauf 29.11.).
