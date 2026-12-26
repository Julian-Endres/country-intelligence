# Kontext-Kurzfassung – Country Intelligence

<!-- ERZEUGT von scripts/kontext_kurz.py, nicht von Hand ändern. Quelle: docs/ENTSCHEIDUNGEN.md. Quellen-Fingerabdruck: 31ea2a17ed14b94d -->

Pflichtlektüre neben `CLAUDE.md` (automatisch geladen). Hier steht je Entscheidung **Datum, Kernsatz und Backlog-Nummer**. Begründung und Zusammenhang stehen in `docs/ENTSCHEIDUNGEN.md`: bei Widerspruch oder Unklarheit dort nachschlagen (`grep -n` auf Datum oder Stichwort). Abgelöste Einträge fehlen hier. Neue Entscheidungen kommen nur in `docs/ENTSCHEIDUNGEN.md`, danach `python3 scripts/kontext_kurz.py`.

## Zuordnung: Aufgabe → was zusätzlich lesen

Aus `docs/ARBEITSREGELN.md` nur die genannten Abschnitte lesen (`grep -n '^## ' docs/ARBEITSREGELN.md` zeigt die Zeilen).

| Aufgabe | Abschnitte in `ARBEITSREGELN.md` | Weitere Dateien |
|---|---|---|
| Sekretär-Agent, Serien, Kästen, Leitfäden | §9 Sekretär-Agent, §2 Belegte Zahlen und Ehrlichkeit | `src/ci/agent/README.md` |
| Migration, Löschen, Backup | §4 Erst lesen, dann schreiben, §5 Ursache statt Symptom, §8 Datenarbeit | `docs/PIPELINE_STANDARD.md`, `docs/BEFEHLE.md` |
| Loader, neue Quelle, Länderzuordnung | §8 Datenarbeit, §5 Ursache statt Symptom, §7 Nichts still schlucken | `docs/PIPELINE_STANDARD.md`, `src/ci/gemeinsam/laender/README.md` |
| Datenprüfung, Analyse, Zusammenhänge | §2 Belegte Zahlen und Ehrlichkeit, §3 Prüfen statt vermuten, §8 Datenarbeit | `docs/DATENKARTE.md`, dann eine Datei in `docs/datenkarte/`; `docs/SOURCES_AVAILABLE.md` (Stand per Abfrage prüfen) |
| Suche, Begriffsebene | §3 Prüfen statt vermuten, §7 Nichts still schlucken | `src/ci/suche/README.md`, `docs/SUCHE_REGELN.md`, `docs/ROLLEN_REGELN.md` |
| Notion (Backlog, Datensatz-Seiten) | §10 Notion | Notion-Regeln in `CLAUDE.md` |
| Skripte, Terminal, Befehle für Julian | §11 Terminal und Technik | `docs/BEFEHLE.md` |
| Verbrauch, Modellwahl, Session-Planung | §13 Verbrauch | `docs/VERBRAUCH.md` |
| Zusammenarbeit, Schreibstil, Antworten | §1 Zusammenarbeit und Rollen, §12 Schreiben | - |

## Meilenstein und Ausrichtung
- 10.07. International Relations als Encyclopedia-Domain bewusst zurückgestellt;
- 10.11. Neuausrichtung: Die Datenbank ist das Fundament („etwas fürs Leben“), aktueller Fokus Aufräumen *[teilweise ersetzt: Teilweise ersetzt durch 22.12.: Die Plattform ist nicht mehr das Hauptziel.]*
- 10.11. Karriere- und Weiterbildungsthemen stehen nicht im Backlog, sondern in Julians Aufgaben-App.
- 15.11. Meilenstein „DB v1.0“ mit 6 Prüfpunkten (Ladefehler, Zuordnung, Struktur, Metadaten, dokumentierte Grenzen, Sicherung)
- 15.11. Regel gegen das Nachwachsen: Neue Befunde kommen nur in v1.0, wenn sie Datenfehler in bereits geladenen Werten sind.
- 23.11. Deadline DB v1.0 ist der 01.12.2026.
- 24.11. Taxonomie (Domain → Category → Dimension) ist nicht Teil von v1.0.
- 25.11. Nach v1.0: Daten kennenlernen über Zusammenhänge (CI-184, CI-185) *[teilweise ersetzt: Bolivien als Faden ersetzt durch den Länderfokus vom 29.11.]*
- 29.11. Neuer Länderfokus: Deutschland ist der Bezugspunkt (macht Projekte für andere nachvollziehbarer), die Lateinamerika-Auswahl Kolumbien, Peru, Argentinien, Bolivien und...
- 02.12. DB v1.0 erreicht (Julian: „technischer Stand für V1 durch“)
- 11.12. Thema Gold wird der erste offizielle Output des Projekts *[teilweise ersetzt: Teilweise ersetzt durch 22.12.: Peru erscheint zuerst.]*
- 13.12. DB 1.5 bis 30.12.: Readiness-Check v7 auf Soll, jeder A-Fehler behoben oder mit Warnung als known_issue dokumentiert, Abschluss mit Tag db-v1.5 (CI-103, CI-110, CI-166, CI-206, CI-243) *[teilweise ersetzt: Teilweise ersetzt durch 25.12.: kein festes Datum mehr, weitere Punkte vor dem Abschluss.]*
- 15.12. Basislinie DB 1.5 gilt ab dem Lauf vom 15.12. (CI-103, CI-110, CI-166, CI-206, CI-243)
- 19.12. Gegen Wachstum bis 31.01.2027: DB 1.5 fertig machen, nur gezielt hinzufügen und stabilisieren *[teilweise ersetzt: Teilweise ersetzt durch 25.12.: Neue Daten kommen direkt am Anfang von 2.0.]*
- 19.12. DB 1.5 schließt nach Weihnachten, P3 (Loader-Kleinkorrekturen UNESCO_ICH, HENLEY, MADDISON) geht in den Januar; nach dem 22.12. bleibt die DB bis 28.12. unverändert (CI-175, CI-176, CI-183)
- 22.12. Country Intelligence ist ein subjektives Projekt auf geprüften Fakten, keine Plattform für alle
- 22.12. Auswahl und Meinung kommen von Julian: Er sagt zuerst, was er denkt, Claude reagiert darauf
- 22.12. Die Suche-Beta zum 30.12. ist gestrichen, stattdessen werden die Verknüpfungen gepflegt (CI-252, CI-254, CI-256)
- 22.12. Die erste Veröffentlichung ist die Peru-Seite, Gold folgt danach (CI-263) *[teilweise ersetzt: Teilweise ersetzt durch 24.12.: Gold ist nur noch eine Idee.]*
- 24.12. Gold is only an idea now, no longer the planned second output; Julian prefers small, quick, finished pieces over carrying big topics along
- 24.12. No more tools for the selection layer: Julian works with a one-pager and plain raw-data tables, and ideas carry no deadline (CI-37, CI-252, CI-291, CI-297)
- 24.12. A private piece only becomes public after a licence check and a fresh check of its values, and every piece shows its known data problems in a small box (CI-263)
- 23.12. Relationale Daten sind das Verbindungsstück des Projekts, gleichrangig neben den Kennzahlen, und der Bereich darf wachsen
- 25.12. DB 1.5 closes when the tidying is done, without a fixed date; then 2.0 starts and runs roughly until May, with a flexible end (CI-136, CI-196, CI-198, CI-274, CI-279, CI-285, CI-296)
- 25.12. The motto of 2.0 is „Von der Theorie zur Praxis“, and its core is the argument base: simple questions, facts for and against, and the process is settled by doing it
- 25.12. The readiness check for 2.0 has two halves, quality and practice (CI-110, CI-237, CI-280, CI-281, CI-282, CI-283, CI-300, CI-301)
- 25.12. 2.0 starts with the usage review and new data: trade, further sources and UCDP; the refreshed secretary comes early, then the 34 new indicators (CI-11, CI-114, CI-237, CI-272, CI-280, CI-286, CI-287)
- 25.12. All loaders are brought to the new standard in 2.0; Claude builds them, Julian learns to understand and explain them alongside Python (CI-110)
- 25.12. Two agents belong to 2.0: first the refreshed secretary, then a source agent that fills publisher, licence and usage; Julian starts every run and approves every transfer (CI-114, CI-301)
- 25.12. Not in 2.0: server and hosting, exploration combined with search, an interface or downloads for others (CI-26, CI-284)

## Arbeitsweise und Doku
- 05.11. Repo-Ordner nur für Code und Repo-Doku; private Dateien liegen außerhalb (Repo ist öffentlich).
- 09.11. Der Notion-Backlog ist die einzige Liste offener Arbeit. *[teilweise ersetzt: Teilweise ersetzt durch 13.12.: Der Backlog liegt jetzt in Obsidian.]*
- 10.11. Chat-Dokus bleiben, aber kurz: Entscheidungen, Korrekturen, Muster
- 10.11. Arbeitsgrundsätze (10 Punkte + Arbeitsrahmen) sind die Projekt-Anweisung
- 10.11. Backlog-Bereiche: Daten, Agenten, Infrastruktur, Encyclopedia, Doku & Organisation, Plattform, Datenprojekte.
- 10.11. DB-Audit: Teil 1–4, weitere Teile erst bei Bedarf.
- 11.11. Reden ist Standard: Claude antwortet aus dem Bekannten, gearbeitet wird erst auf klare Ansage („mach“, „los“, „umsetzen“); vor größeren Aufgaben Umfang nennen und auf...
- 11.11. Volumen sparen: neue Session je Arbeitsblock, Änderungen bündeln, Dokumente nicht komplett neu schreiben, ungenutzte Verbindungen trennen
- 14.11. Reihenfolge strikt einhalten, eins nach dem anderen.
- 14.11. Lange Rechenschritte laufen als Befehl auf dem Mac (CI-40)
- 14.11. README.md und PROJECT_CONTEXT.md auf Englisch.
- 24.12. Alles auf GitHub soll auf Englisch sein; Ergebnisse entstehen zuerst in einer Sprache und werden erst nach der fertigen Fassung übersetzt (CI-260)
- 15.11. Ausgaben von Prüfläufen und Migrationen nach logs/
- 28.11. SQL-Rezepte direkt im Chat, mit Erklärung je Baustein.
- 28.11. Projektordner soll für Julian selbst lesbar sein:
- 05.12. Datenkarte in zwei Ebenen, nur per Skript erzeugt (CI-26)
- 05.12. Ein Standard-Abzug je Indikator für alle Ausgaben (CI-232)
- 05.12. Ergebnisse von Analysen und Metaanalysen nach reports/analysen/JJJJ-MM-TT_thema.md
- 05.12. Abnahme der Datenkarte über Julians Testfragen, mit und ohne Karte
- 05.12. SQL-Rezepte in docs/DATENKARTE.md bleiben, als Ausnahme von 10.07. und 28.11.
- 13.12. Der Backlog liegt in Obsidian und ist dort die einzige Liste offener Arbeit, Notion ist nur noch Archiv (CI-217)
- 24.12. The backlog uses one number series (CI) and three places (offen/, ideen/, archiv/), and work after DB 1.5 runs in two-week sprints with one theme each (CI-277)

## Datenmodell und Struktur
- 15.05. Code-Konvention QUELLE:ORIGINALCODE (z
- 15.05. Kern-Tabellen: countries (PK iso_numeric, ISO 3166-1) nur für stabile Fakten, Mehrfach- oder zeitabhängige Werte in eigene Tabellen
- 25.05. Comtrade in zwei getrennten Strukturen: Produkte (HS-4, alle Partner) und Partner
- 25.05. API nach Blueprint: erst Demography vollständig, dann verallgemeinern
- 27.05. SIF (Societal Intelligence Framework) und „Country Intelligence Layer“ sind dasselbe;
- 07.06. SIF v2 mit 10 Domains: Education & Innovation und Infrastructure & Technology neu, Communication & Media aufgelöst (Pressefreiheit → Politics, Digitales → Infrastructu...
- Juli. Tabelle oder Zeitreihe je Quelle bewusst entscheiden:
- 10.07. Im öffentlichen Repo steht nur die Struktur.
- 24.12. Bringt eine Quelle zu einem Namen eine eigene Nummer mit, speichern wir sie immer mit; ein großes Namensregister für aktuelle Daten bauen wir vorerst nicht

## Metadaten und Benennung
- 09.11. Metadaten v2 (Migration): neue Felder in indicator_metadata, sources, relational_table_metadata; Tabelle known_issues; Sicht indicator_coverage.
- 09.11. Wissensebenen: Katalog (Notion) → Quellen-Leitfaden → Indikator (DB)
- 10.11. Metadaten v3: Texte auf Englisch
- 12.11. description sachlich mit gängigen Fachwörtern
- 14.11. name = offizieller Name der Quelle. (CI-84) *[teilweise ersetzt: Teilweise ersetzt am 24.11.: Präfixe wurden umbenannt (#84), der Teil nach dem Doppelpunkt]*
- 14.11. data_origin Regel B (#124, niedrige Priorität): Prüffrage „Beruht der Wert auf einer eigenen Beobachtung genau dieses Land-Jahres?“ Ja → Art der Beobachtung, nein →... (CI-124)
- 14.11. Sicherheitsstufe eines Vorschlags = schwächstes Feld, data_origin zählt nicht mit (#125). (CI-125)
- 14.11. static nur für Eigenschaften ohne Zeitbezug.
- 15.11. indicators.source_id ist NOT NULL.
- 15.11. Readiness R4.2 folgt Metadaten v3: Codes ohne unit zählen nur, wenn scale_type nicht index, ordinal, binary oder categorical ist.
- 15.11. Hofstede: Code HOFSTEDE:lto bleibt.
- 19.11. direction bei Mengen: Absolute Mengen sind neutral, Intensitäten (per_capita, per_gdp) behalten ihre Wertung
- 23.11. name bleibt der offizielle Name, auch wenn er sperrig ist (WHR „Explained by: …“) (CI-157)
- 24.11. Präfix = Urheber, Bezugsweg ist Pflichtangabe (CI-157)
- 24.11. short_code = Datensatz, Präfix = short_code (CI-84)
- 24.11. Namen: NOBEL:total „(excl
- 24.11. deprecated: WB:poverty_3_day (Doppelung zu SI.POV.DDAY); COW intrastate/total bis nach v1.0.
- 24.11. ILO-Flags als known_issue dokumentieren, die 366 Prognosewerte auf F; saubere Abbildung nach v1.0 (#32). (CI-32)
- 25.11. FH:STATUS ist ordinal.
- 30.11. FSI-Namen bleiben lang („Economic Decline“, „Uneven Economic Development“, „Human Rights and Rule of Law“), wie auf der Website des Herausgebers (abgerufen 30.11.) und...
- 30.11. WHO:alcohol_per_capita bekommt wieder eine Einheit,
- 30.11. relational_table_metadata (CI-81, CI-65): Alle 18 relationalen Tabellen haben Eintrag, source_id, grain und join_keys (Migration 2026-11-30_ci81_rtm_felder.sq... (CI-65, CI-81, CI-180)
- 03.12. Suche ohne Fachvokabular über eine Begriffsebene (CI-26)
- 05.12. Keywords sind Synonyme genau eines Codes (E9; Julian: „ok“)
- 05.12. Leitindikatoren stehen nur in der Begriffsebene (Rolle haupt), is_lead_indicator wird gestrichen (CI-244)
- 05.12. Begriffsebene Charge 2 abgenommen (Julian: „freigegeben“, CI-26) (CI-26)
- 05.12. Suche: Code-Reihenfolge über Keywords (S4) und Regelwerk SUCHE_REGELN.md (CI-26)
- 05.12. Fehlende Keywords an haupt-Codes werden ergänzt
- 05.12. Verschiedene Größen derselben Messart werden Unterkonzepte, nicht Ausnahmen (CI-26)
- 05.12. Themen gewinnen nur bei starkem Treffer, Hintergrundfragen über Themen mit 3–5 Konzepten (CI-26)
- 05.12. Wortschatz der Pilot-Suche: 104 Suchwörter und Regel S9 (weiche Stoppwörter) (CI-26)
- 05.12. Code-Reihenfolge B2: Die Suchwörter eines Konzepts gehören seinem haupt (CI-26)
- 06.12. Unterkonzept Diabetes (R3-Teilung) und Testerwartung zur Regierungskorruption (CI-26)
- 05.12. scale_max = 100 bleibt bei Anteilen, auch wenn die Quelle Werte darüber liefert.
- 06.12. Gesundheitsdaten nach Geschlecht als eigener Code je Geschlecht (Variante A), keine Spalte sex in indicators (CI-174)
- 06.12. Länder und Gruppen in der Pilot-Suche (S6).
- 06.12. Neutraler Test mit 300 Fragen, geteilt in Übung und Klausur (Julian: „holdout passt“).
- 06.12. Regel S10: Ortswörter stehlen keine Konzepte (Julian: „behebe das“)
- 06.12. Hintergrund-Tabelle als Pilot (S11, Julian: „ja“).
- 06.12. 13 neue Unterkonzepte aus Codes, die bisher nur verwandt waren (CI-26)
- 11.12. Gesundheitscodes nach Geschlecht stehen in der Begriffsebene immer als teil im Konzept ihres Gesamtcodes (CI-26)
- 12.12. Nach Geschlecht getrennt laden, domainübergreifend, wo die Größe Menschen misst und die Quelle es liefert (CI-267)
- 11.12. Die Pilot-Suche meldet Orte, die sie nicht sicher zuordnen kann, statt zu raten (S12, CI-26). (CI-26)
- 11.12. Die Suchstruktur V1 zieht in die Datenbank, danach liegt die Wahrheit dort (CI-26)
- 11.12. „Amerika“ meint in der Suche den Doppelkontinent, nie nur die USA (CI-26)
- 11.12. Einwohnerbezeichnungen und „arme/reiche Länder“ gehören in die Suche (CI-256)
- 11.12. Die Pilot-Suche liest die Tabellen search_*, die CSVs sind nur noch Arbeitskopie zum Simulieren (CI-26)
- 26.12. Rules, code and test questions of the search move into the repo (CI-26)
- 12.12. UNGAIP-Codes ohne %: UNGAIP:Q5FP und UNGAIP:Q95FP statt der Spaltennamen Q5%FP und Q95%FP
- 23.12. Die Datenherkunft (data_origin) bleibt vorerst liegen, Julian geht sie gesondert an
- 23.12. Namen, Einheiten und Beschreibungen aus Codex-Lauf 14 werden im Januar per Metadaten-Migration korrigiert

## Länderzuordnung (CI-105, CI-172, CI-177)
- 14.11. V-Dem: DEU 1945–48/BRD und „nur Punktschätzer“ sind accepted (CI-105)
- 15.11. Länderzuordnung allumfassend, mit klaren Regeln für historische Staaten.
- 15.11. Historische Staaten für v1.0 verwerfen, dokumentieren und später als eigene Einheiten nachladen (Weg A, #105) (CI-105)
- 15.11. „Die Quelle bestimmt die Einheit“: Ein Code, der einen heutigen Staat bezeichnet, kommt mit seiner ganzen Reihe (POLITY5: Deutschland mit Preußen und Reich) *[teilweise ersetzt: Für Akteur-Daten ersetzt durch 12.12. „Historische Staaten: Weg A in sieben Schritten“ (G3]*
- 24.11. Länderlisten als CSV je Quelle im Repo, mit Spalten von/bis (1B)
- 24.11. Weg für v1.0 (2B): Quarantäne, Sperre der 17 Loader, Modul-Pilot an FH und HENLEY, danach TI (aus der TI-Datei) und WHR neu
- 24.11. EPR wird nach v1.0 neu aufgebaut (3B), alle drei EPR-Codes bis dahin in Quarantäne
- 25.11. „umsetzen“: Modul scripts/pipeline/lib/laender.py, Listen und neue Loader für FH, HENLEY, TI, WHR, GITOC, FSI, KOF liegen im Repo
- 25.11. Die Löschmigration CI-163 bleibt ENTWURF_, bis Julian die Listen geprüft hat (CI-163)
- 01.12. CI-163 löschen (Julian: „CI-163 löschen“), beide Teile: (CI-163, CI-180)
- 12.12. Historische Staaten: Weg A wird in sieben Schritten umgesetzt, die Gebietskonvention jeder Quelle wird benannt (CI-105, CI-181)
- 12.12. Präfix DDR heißt Diplometrics (Diplomatic Representation), nicht Deutsche Demokratische Republik.
- 12.12. Pilot BRD/DDR über UNGAIP abgeschlossen, Datenmodell steht (CI-105)

## Loader, Pipeline-Standard und Nachladen
- 14.11. ILO: DB auf den ILO-Stand bringen, zurückgezogene Werte löschen (sie bleiben im Backup).
- 14.11. Pipeline-Standard in docs/PIPELINE_STANDARD.md als dem einen Ort für Loader-Pflichten (CI-110)
- 15.11. Der Pipeline-Standard ist Werkzeug, kein Ziel:
- 15.11. GHI nur Bericht 2025, weil Werte laut Herausgeber nur innerhalb eines Berichts vergleichbar sind
- 15.11. CAF: 4 Zeilen von Kanada auf Kolumbien 2011 umhängen, nicht löschen.
- 24.11. FH:STATUS laden (mit CI-172/177) (CI-106, CI-119, CI-172)
- 29.11. WB-Neuaufbau (#106): Zeitraum ab 1960, so weit der WDI reicht (bisher 2000–2024) (CI-106)
- 29.11. WGI (CC/GE/PV/RL/RQ/VA) für v1.0 nur als known_issue (CI-118)
- 29.11. WB: 2.600 Werte, die nur in der DB stehen, bleiben (CI-106)
- 29.11. wb/governance.py bleibt als Herkunft der sechs WGI-Codes (CI-118, CI-144)
- 30.11. WHO: je Code genau eine Bevölkerungsgruppe (CI-174). (CI-66, CI-174)
- 30.11. WID (CI-149): Negative Werte und Gini über 1 sind Quellwerte (Vergleich Rohdatei gegen DB: 274.558 Werte, keine Abweichung) und als known_issue accepted geführt (CI-149, CI-207, CI-208)
- 02.12. WVS: D006 und D019 sind für v1.0 deprecated (CI-160). (CI-160)
- 02.12. R1.6 (Mediansprünge) geprüft, kein Reparaturfall (CI-226, CI-227)
- 12.12. Übersichtsseite der Autodownloads trennt belegt von unbelegt
- 12.12. Bildungsreihen aus dem WDI tragen das Präfix UIS:, der Bezugsweg WDI steht in loader_script und reference (CI-106, CI-267)
- 12.12. Bildungs-Pilot mit 28 Codes und PISA 2025 von Hand (CI-190)
- 29.11. Loader über einen Bezugsweg liegen nach Bezugsweg (E5):
- 01.12. FAOSTAT ist eine Sammelquelle (Julian): zwei Datensätze (Land Use RL, Food Balances FBS), drei Präfixe (FAO_LAND, FAO_FOOD, FAO_FOOD_GRP)
- 01.12. FAO-Loader filtern Food Balances über den Item Code, nie über den Namen
- 02.12. Metadaten einer neu geladenen Quelle: Freigabevermerk per Migration zurücksetzen.
- 02.12. IGO lädt aus der Länder-Jahr-Datei (CI-186) state_year_formatv3.csv (Codebook 3.0b), nicht aus der Dyaden-Datei, die nur gemeinsame volle Mitgliedschaften kennt (CI-186)
- 02.12. SAMAYO:coastline_km ist für v1.0 deprecated
- 02.12. NOBEL und RSF für v1.0 als known_issue (accepted) (CI-168, CI-173)
- 22.12. WGI bekommt im Januar als erste Quelle einen neuen eigenen Loader (CI-110, CI-118) *[teilweise ersetzt: Teilweise ersetzt durch 25.12.: Claude baut die Loader, Julian lernt, sie zu erklären.]*
- 23.12. Elf alte Loader sind bis zum Umbau auf den Standard gesperrt (CI-110, CI-155)
- 23.12. 442 falsche Nullen werden gelöscht (Julian, Entscheidungskarte: „Ja, diese 442 löschen“) (CI-155)
- 24.12. Alle 212 Werte von SAMAYO:coastline_km werden gelöscht (CI-191)
- 24.12. Alle 2.652 Werte von Open-Meteo werden gelöscht, auch Regen und Sonne (CI-193)
- 24.12. Die UCDP-Orte (M4) kommen in DB 1.5, die Freigabe der 34 neuen Kennzahlen erst in DB 2.0 (CI-114, CI-280, CI-286, CI-294)
- 23.12. Jeder Eintrag der Fehlerliste (known_issues) nennt Herkunft und Prüfung, als Standard spätestens zu DB 2.0

## Rohdaten und Backup
- 26.05. data/raw/ gehört nicht ins Repo (.gitignore) *[teilweise ersetzt: für die Rohdaten ersetzt durch die Zielstruktur vom 14.11.]*
- 14.11. Backup über Drive für Desktop, wöchentlich Sonntag 20:00 per launchd (scripts/backup_drive.sh, scripts/launchd/de.julian.ci-backup.plist), das Skript löscht nichts... (CI-138)
- 08.12. launchd-Jobs halten den Mac wach (Julian)
- 14.11. Zielstruktur Rohdaten (#135, noch nicht umgesetzt): Ablage flach nach Quelle data/raw/<kürzel>/<version oder datum>/, Belege in data/reference/<kürzel>/, Ungenutzt... (CI-135)
- 26.12. Of the 15 folders with unused raw data, 11 are deleted and 4 stay (CI-136)
- 26.12. The repo cut and the removal of duplicate raw files happen before DB 1.5 closes (CI-274)

## Sekretär-Agent
- 05.11. Agenten-Architektur: drei Rollen in einem Gerüst (scripts/agent/): Sekretär (Hygiene), Quellen-Pfleger (neue Versionen), Unterstützer (neue Quellen, lädt nie selbst)
- 05.11. Sekretär-Regeln: jeder Befund mit Beleg, Stichprobe 10–15 vor Bulk, Abgleich gegen known_issues
- 05.11. DB-Rolle ci_agent_readonly (SELECT auf 7 Schemas, default_transaction_read_only = on)
- 09.11. Prüfablauf: Lauf (KI) → Auto-Prüfung (ohne KI) → Julians Prüfung (⚠️/UNSICHER + 3 zufällige ✅) → Übertragen per apply.py (Backup, Transaktion, Kontrolle)
- 10.11. Taste k = Text übernehmen und Datenproblem nach known_issues
- 14.11. Sonnet ist Standardmodell des Sekretärs (#126; 94 Sonnet-Vorschläge, 0 verworfen). (CI-126)
- 15.11. Lauf-Ordner scripts/agent/output sind für den Sekretär lesbar
- 15.11. Leitfaden vor dem Loader, Metadatenlauf erst nach der Bereinigung
- 15.11. Leitfäden WB, WID, UNDP, GITOC, ILO freigegeben.
- 19.11. Leseordner scripts/pipeline, damit der Sekretär die Loader sieht.
- 19.11. Leitfaden und Metadaten in einer Serie, Review am nächsten Tag
- 24.11. Der Agent schreibt den Kasten selbst (kasten.md, jede Zeile mit Beleg, Zahlen „bei uns“ per Abfrage)
- 25.11. Excel-Reader table_to_text (#154) als Entwurf, Fix in checks.py für PDF-/xlsx-Belege freigegeben. (CI-154)
- 27.11. Kasten-Regel verschärft: Alte Befunde gelten als veraltet, Zustand bei uns im selben Lauf per Abfrage (CI-187)
- 29.11. Jeder Sekretär-Lauf schreibt kosten.json (Tokens je Modell, total_cost_usd, session_id; Patch reports/ENTWURF_2026-11-29_kosten_json.patch), damit die rechneri...
- 29.11. Serie GHI und FH (Metadaten GHI:score und FH:PR, CL, STATUS, dazu Leitfaden und Kasten FH), FH erst nach dem Neuladen (CI-177; Trockenlauf davor: 15.898 gleich, 0 nur... (CI-177)
- 29.11. Vor einer Serie: Quelle erst nach dem Neuladen beschreiben,
- 30.11. DASID für v1.0 gesperrt und dokumentiert (CI-206). (CI-206)
- 01.12. DDR: Tschechoslowakei und Jugoslawien bleiben für v1.0 auf Tschechien (203) und Serbien (688) (CI-206)
- 30.11. Ein Leitfaden-Lauf wird nur mit der Notion-Adresse der Datensatz-Seite „erledigt“;
- 30.11. Leitfäden WHO, MARPOR und COLDAT freigegeben.
- 01.12. Leitfäden UNODC und COMTRADE freigegeben. (CI-81, CI-153)
- 05.12. Gesamtgrenze einer Sekretär-Serie nur über ci.agent.serie, nie mit awk oder printf (CI-205)

## Notion
- 23.11. Datensatz-Seiten im neuen Format: Der Leitfaden ist die Hauptseite
- 24.11. Alte Hauptseiten in den Papierkorb, sobald die neue Seite steht (jeweils nach Bestätigung)
- 24.11. UNESCO bekommt zwei Seiten (WHC, ICH)
- 01.12. Energie: je Urheber eine Datensatz-Seite (EI, EMBER, EIA), OWID Energy ist der Bezugsweg

## Quellenverzeichnis
- 10.11. docs/SOURCES_AVAILABLE.md (aus dem DB-Inventar erzeugt, scripts/gen_sources_available.py) und docs/SOURCES_CANDIDATES.md (nicht geladene Quellen) ersetzen SOURC...
- 30.11. Quellenverzeichnis als Tabelle zum Suchen, der Leitfaden ist darin ein klickbarer Punkt; erzeugt wird es per Skript (src/ci/agent/verzeichnis.py)
- 02.12. Kasten-Standard, E2–E9 (Julian auf die Empfehlungen im Konzept, Abschnitt 5): E2 Form: vorerst die Excel-Tabelle, weiter Informationen eintragen (CI-120, CI-135, CI-157, CI-169)
- 02.12. Juni-Inhalte der Datensatz-Seiten entfernt (Julian: „ja“): FSI, GHI, PWT, MADDISON, SIPRI, IMDB, COW, EI, EMBER, EIA, IGO, OPENMETEO; UNODC schon am 01.12. Die alten L...
- 12.12. Neue Quelle UNGAIP (UN General Assembly Ideal Points, Bailey/Strezhnev/Voeten) als eigenes Präfix neben UNVOTE
- 23.12. Quellenkatalog 2.0 in docs/SOURCES_CANDIDATES.md, offiziell ab DB 1.5: neue Quelle nur mit Grund, eine nach der anderen
- 24.12. Neue Quellen werden mit der Vorlage quellensuche gesucht: erst der Bestand, dann eine Frage mit Testfällen, dann wenige Quellen wirklich prüfen

## Claude Code und Zusammenarbeit
- 05.11. Claude Code im Berechtigungsmodus Manual (ob dauerhaft gesetzt, prüft #101). (CI-101)
- 27.11. Tarif Pro, kein Max; Standardmodell Sonnet (.claude/settings.json).
- 28.11. Verbrauchsziel: Arbeit innerhalb des Pro-Kontingents, ohne Zusatznutzung.
- 01.12. Token-Verbrauch wird je Arbeitsschritt gemessen, ohne Rückfrage
- 27.11. Private Inhalte nicht ins öffentliche Repo: Claude outputs/, CLAUDE.local.md und kontext/ stehen in .gitignore.
- 28.11. Archiv kontext/ (lokal) mit dem Projektwissen aus claude.ai, nur zum Nachschlagen per grep
- 28.11. Rechte von Claude Code (Entscheidung B): DB-Zugang für Claude nur über das Lese-Skript scripts/db_lesen.sh (fester Benutzer ci_agent_readonly), kein freigegebenes... (CI-27)
- 29.11. Ausgaben nach Art getrennt: runs/ (ein Ordner je Agenten-Lauf), reports/ (Belege), logs/ (nur .log), kontext/ (Archiv, Privates)
- 29.11. „Entfernen“ heißt aus dem Repo löschen (Git-Historie bleibt), kein archive/ (CI-14, CI-71, CI-106)
- 29.11. Doku nach dem Umbau: RAW_INVENTUR_2026-11.md bleibt auf dem Stand vom 14.11., mit einem Hinweissatz oben und einer Namenstabelle alt → neu am Ende
- 29.11. Serien-Skripte des Sekretärs heißen künftig scripts/serie_<datum>.sh (Vorlage in src/ci/agent/README.md) *[teilweise ersetzt: Pfad ersetzt am 13.12. durch `scripts/serien/serie_<datum>.sh`.]*
- 29.11. Länder-Modul fertig (CI-188, Stufe C). (CI-188)
- 29.11. Rohdaten flach nach Quelle (CI-135, Stufe D). (CI-135)
- 29.11. Backups außerhalb des Repos (Stufe E): ~/Projekte/country-intelligence-backups/ (pfade.BACKUPS, änderbar über CI_BACKUPS)
- 29.11. Sessionstart und Sessionende als Skills /sessionstart und /sessionende (.claude/skills/)
- 29.11. Auto Memory von Claude Code aus ("autoMemoryEnabled": false in .claude/settings.json)
- 02.12. ENTWURF_-Migrationen nach dem Lauf umbenennen: Noch nicht versionierte Dateien mit mv, nicht mit git mv.
- 13.12. Regelwerk-Umbau als Paket, Pilot für zwei Wochen:
- 13.12. Pflichtlektüre neu: CLAUDE.md (lädt automatisch) und docs/KONTEXT_KURZ.md, der Rest nur gezielt;
- 13.12. Julian prüft jede Änderung als Diff und committet selbst;
- 13.12. Eigene SELECT-Abfragen schreibt Julian in DBeaver, verbunden als ci_agent_readonly und schreibgeschützt (CI-184)
- 13.12. Feste Kontrollländer BOL, DEU, USA, JPN, NGA, dazu Randfälle IRQ, MDV, TUV, CHN
- 13.12. Hooks in zwei Stufen eingerichtet: H1 Befehlswache in .claude/settings.json (gilt überall), S Sessionstart und E Sessionende nur lokal in .claude/settings.local.jso...
- 13.12. Codex-Rechercheautomation per launchd plus codex exec (Option A, Julian), *[teilweise ersetzt: Teilweise ersetzt am 19.12.: Läufe gestoppt, danach Quellenauslese und höchstens 1–2 gezie]*
- 13.12. Es gilt, was committet ist; jede ENTWURF_-Datei trägt eine Statuszeile, gilt setzt nur Julian
- 13.12. Projekt-Memory (Claude-App) bleibt vorerst aus, neue Entscheidung nach DB 1.5
- 13.12. Verzeichnis INDEX.md je Ort, erzeugt per Skript, Pilot an reports/, docs/ und .claude/
- 13.12. Fundstellen-Regel für Threads: Dokumente mit vollem Pfad, Ort, Status und einer Zeile Inhalt; Ergebnisse enden mit Ablage: <Pfad> · Status · übernehmen ja/nein (Juli...
- 13.12. Serien-Skripte des Sekretärs liegen in scripts/serien/
- 13.12. Projekt-Dateien sind Werkbank, nicht Wahrheit; was gilt, kommt als Diff ins Mac-Repo
- 13.12. Ordner aufräumen in drei Stufen, jede mit Zuordnungstabelle vorab, kein Löschen ohne Liste

## Server und Abholer
- 28.11. Proxmox-Server (Ubuntu, Claude Code) wird erst nach Abschluss des Umzugs ins Projekt integriert.
- 01.12. Der Heimserver ist dauerhafter Teil des Projekts. (CI-190) *[teilweise ersetzt: Teilweise ersetzt durch 22.12.: Der Server pausiert bis zu einem neuen Standort. Der Umzug]*
- 03.12. Code nur vom Mac auf den Server.
- 03.12. Comtrade-Abholer als systemd-Dienst mit Timer auf dem Server.
- 08.12. Comtrade-Abgleich wartet aufs Netz und bricht tote Verbindungen schnell ab
- 05.12. Comtrade-Abholer: große Melder (DEU, USA, CHN, NLD) mit einer Periode je Call
- 05.12. Der spätere Comtrade-Loader liest nur Abrufe mit Status ok aus data/state/comtrade_abholer.json,
- 03.12. Dienste auf dem Server nur im Tailnet.
- 11.12. Comtrade-Abholer weiterlaufen lassen und ausweiten statt abschalten *[teilweise ersetzt: Teilweise ersetzt am 19.12.: nicht mehr ausweiten, Pause nach Abschluss von Comtrade.]*
- 11.12. Nachlader für Datei-Quellen, Stufe 1 (Julian: „1-2 anfangen“)
- 12.12. Nachlader sammelt auch Bildungsquellen: neuer Check-Typ link, dazu UIS, GII 2026 und HLO
- 12.12. OpenAlex-Abholer auf dem Server: Zählungen je Land, Jahr, Fachgebiet und Partnerland, nur Rohdaten
- 11.12. Rohdaten auf dem Server liegen auf einer eigenen Platte ohne VM-Sicherung
- 03.12. Sicherung der VM wöchentlich, Sonntag 03:00, letzte 3 Stände auf local.
- 19.12. Codex-Rechercheautomation gestoppt; als Nächstes eine Quellenauslese, danach höchstens 1–2 gezielte Läufe; tägliche ChatGPT-Abgleiche pausiert
- 19.12. Server-Abholer pausieren, sobald Comtrade fertig ist
- 03.12. Comtrade-Ausbau: BACI ist der Grundbestand für bilateralen Handel, die Comtrade-API ergänzt nur, was dort fehlt (CI-238)
- 22.12. Der Heimserver läuft, bis Comtrade fertig ist, danach wird er abgewickelt und pausiert bis zu einem neuen Standort (CI-249)

## Analysen und Ausgaben
- 12.12. Peru-Seite: Bezug ist die Weltmitte, nicht Deutschland
- 12.12. Gestaltung der Analyseseiten steht in docs/DESIGN_ANALYSESEITEN.md
- 23.12. Comtrade wird wegen der Lizenz angefragt, aber erst, wenn die Daten in der Datenbank sind (CI-213, CI-237)
