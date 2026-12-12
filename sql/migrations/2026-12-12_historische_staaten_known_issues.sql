-- =====================================================================
-- ENTWURF (Claude, 12.12.2026) – Historische Staaten: known_issues für Quellen ohne Eintrag (Option D, CI-105)
-- NICHT ausgeführt. Julian entscheidet (G1–G4 am 12.12. wie empfohlen), prüft und führt aus.
-- Fügt genau 11 Zeilen in known_issues ein (läuft nicht doppelt). Löscht nichts, ändert keine Werte.
-- Ohne -v ausfuehren=1 endet die Datei mit ROLLBACK (Probelauf). Aufruf: docs/BEFEHLE.md §2 und §3.
-- Vorher: Backup laut docs/BEFEHLE.md; erst an einer Test-DB aus dem echten Dump, im Erfolgs- UND im Abbruchfall
--   (Abbruchfall z. B.: zweiter Lauf nach COMMIT muss mit „schon … Einträge“ abbrechen).
--
-- Quellen der Zahlen (alle am 12.12.2026 aus den Rohdateien oder der DB gezählt, nicht aus Dokus):
--   ATOP, COW, UNVOTE, WID, MADDISON, V-Dem, UNGAIP-Vergleich: data/raw/<kürzel>/ gegen stamm/countries.csv
--   DDR: Rohdatei Diplometrics (xlsx) und Abfrage Q4/Q5 (reports/laender/2026-12-12_historische_staaten_stand_q4.txt)
--   EI, EIA: owid-energy-data.csv (GitHub, 12.12.2026); IMDB: imdb_akas.tsv.gz Spalte region; OLYMPICS: Abfrage Q2/Q3
--   Beleg im Überblick: reports/laender/ENTWURF_2026-12-12_historische_staaten_konzept.md (Abschnitt 2b, 2c)
-- Nicht Teil dieser Datei: UNGAIP (CI-266, eigener Entwurf), V-Dem „Deutschland 1949–1990 = BRD“ (known_issue 7),
--   DDR „successor mapping“ (known_issue 98), IGO (123), FAO_LAND (103) – bestehen schon.
-- =====================================================================
\set ON_ERROR_STOP on
BEGIN;

CREATE TEMP TABLE neu (short_code text, title text, description text) ON COMMIT DROP;

INSERT INTO neu VALUES
('ATOP',
 'ATOP: historical states are not loaded (844 state-years); Germany has no values 1954–1989',
 'The loader maps COW codes through countries.cow_code and silently skips codes without a present-day country. '
 || 'Checked 2026-12-12 against atop5_1sy.csv: 20 COW codes and 844 state-years are lost, among them German Federal Republic (260, 37 state-years, 1954–1990), '
 || 'German Democratic Republic (265, 36), Czechoslovakia (315, 72), Yemen Arab Republic (678, 57), Yemen People''s Republic (680, 24), '
 || 'Austria-Hungary and Austria before 1918 (300, 104), the German and Italian states before 1871 and South Vietnam (817). '
 || 'Germany (COW 255) has values until 1945 and from 1990. Soviet Union and Russia (365) are stored under Russia, Yugoslavia and Serbia (345) under Serbia. '
 || 'There is no list and no log of the dropped codes. — ACCEPTED until historical states are loaded as own units (CI-105, CI-179).'),
('COW',
 'COW: war participations of historical states are not loaded (27 participations)',
 'The loader maps ccode through countries.cow_code and skips unknown codes without a message. '
 || 'Checked 2026-12-12 against cow_interstate_wars.csv: 16 COW codes without a present-day country lose 27 war participations, '
 || 'among them Austria before 1918 (300, 6), Prussia-era German states 1866–1870 (240, 245, 267, 269, 271, 273, 275, 280), Czechoslovakia (315, 1), '
 || 'Yemen Arab Republic (678, 1), South Vietnam (817, 2), Papal States, Two Sicilies, Modena and Tuscany. '
 || 'Soviet Union and Russia (365) are stored under Russia, Yugoslavia and Serbia (345) under Serbia. '
 || 'The old dictionary COW_TO_ISO3 in src/ci/loader/cow.py is unused and wrong (for example 135 = BOL; COW 135 is Peru, 145 is Bolivia). '
 || '— ACCEPTED until historical states are loaded as own units (CI-105, CI-179).'),
('UNVOTE',
 'UNVOTE: votes of historical member states are dropped; Yemen before 1990 is North Yemen; Russia only from 1992',
 'The loader keeps only member codes that exist in countries.iso_code_3. Checked 2026-12-12 against the voting file: '
 || 'German Federal Republic (GER, 2,060 votes 1973–1989), German Democratic Republic (DDR, 2,060), USSR (SUN, 2,892, 1946–1991), '
 || 'Yugoslavia (YUG, 3,674, 1946–2002), Serbia and Montenegro (SCG, 227), Czechoslovakia (CSK, 2,967, 1946–1992) and Democratic Yemen (YMD, 2,334, 1967–1989) are not loaded. '
 || 'Germany (DEU) has values from 1990, Russia (RUS) from 1992, Czechia from 1993, Serbia from 2006. Yemen (YEM) is the UN member Yemen from 1947, that is North Yemen until 1989. '
 || 'The sister source UNGAIP treats the same votes differently (Russia from 1946, North Yemen dropped), so the two sources are not comparable before 1992. '
 || '— ACCEPTED until the loader is rebuilt with the country module (CI-179, CI-105).'),
('WID',
 'WID: files of former states (DD, SU, YU, CS) are skipped',
 'The loader reads WID_data_XX.csv by ISO2 code and skips files whose code is not in countries.iso_code_2. '
 || 'The archive contains separate files for the German Democratic Republic (DD), the Soviet Union (SU), Yugoslavia (YU) and Czechoslovakia (CS), checked 2026-12-12 (file list); they are not loaded and nothing is logged per file. '
 || 'What WID means by DE, RU, CZ and RS before 1991 was not checked. — ACCEPTED until historical states are loaded as own units (CI-105, CI-179).'),
('MADDISON',
 'MADDISON: aggregates of Czechoslovakia, USSR and Yugoslavia are skipped; series follow today''s territory',
 'Maddison Project Database 2023 contains the aggregates CSK (Czechoslovakia), SUN (former USSR) and YUG (former Yugoslavia) with 776 rows each (year 1 to 2022); '
 || 'the loader skips them because the codes are not in countries.iso_code_3 (checked 2026-12-12). The series of Germany, Russia, Serbia, Czechia and Yemen follow today''s territory '
 || '(Czechia population 1950: 8.9 million, Czechoslovakia: 12.4 million; Germany population 1950: 68.4 million, today''s territory). '
 || 'Do not read the German series before 1990 as West Germany. — ACCEPTED until historical states are loaded as own units (CI-105).'),
('EI',
 'EI: series of USSR, Czechoslovakia, Yugoslavia and Serbia and Montenegro are not loaded; Russia starts 1985',
 'The loader (src/ci/loader/owid/energy.py) keeps only rows of owid-energy-data.csv with a three-letter iso_code. Checked 2026-12-12: '
 || 'USSR (production 1900–1991, shares 1965–1984), Czechoslovakia (production 1900–1992), Yugoslavia (1900–1991), Serbia and Montenegro (1992–2005) and East/West Germany (1990 only) have no iso_code and are dropped. '
 || 'In the file Germany starts 1965 (shares) or 1900 (production), Russia 1985, Czechia 1965 for shares. Values before 1991 therefore mean today''s territory or are missing. '
 || '— ACCEPTED until historical states are loaded as own units (CI-105).'),
('EIA',
 'EIA: series of USSR, Czechoslovakia, Yugoslavia and Serbia and Montenegro are not loaded',
 'EIA:energy_per_capita comes from owid-energy-data.csv through the same loader as EI. USSR (1965–1991), Czechoslovakia (1980–1992), Yugoslavia (1980–1991), '
 || 'Serbia and Montenegro (1992–2005) and East and West Germany (1990 only) have no iso_code in the file and are dropped (checked 2026-12-12). '
 || '— ACCEPTED until historical states are loaded as own units (CI-105).'),
('IMDB',
 'IMDB: titles of historical regions are not counted (West Germany, East Germany, USSR, Czechoslovakia, Yugoslavia)',
 'The loader counts titles by two-letter region from imdb_akas and skips every region with another length or without a match in countries.iso_code_2. '
 || 'In imdb_akas.tsv.gz (checked 2026-12-12) the historical regions XWG (West Germany, 54,335 rows), DDDE (East Germany, 10,567), SUHH (Soviet Union, 45,330), '
 || 'CSHH (Czechoslovakia, 10,987), XYU (Yugoslavia, 18,517) and YUCS (1,035) are not counted; rows are all years and title types, not unique titles. '
 || 'DE, RU, CZ and RS therefore hold only titles that IMDb filed under the present-day region, also before 1990. — ACCEPTED until historical states are loaded as own units (CI-105).'),
('OLYMPICS',
 'OLYMPICS: no values for Germany before 1990 and Russia before 1992',
 'The loader keeps only OWID codes that exist in countries.iso_code_3 and prints the others. In the database there are no OLYMPICS values for Germany 1949–1989 and none for Russia up to 1991 (query of 2026-12-12). '
 || 'The OWID source URL used by the loader returns HTTP 404 on 2026-12-12, so the series cannot be reloaded as it is (CI-77). — ACCEPTED until the source is replaced and historical teams are loaded as own units (CI-105).'),
('VDEM',
 'V-Dem: Czechoslovakia 1918–1992 is stored under Czechia and North Yemen to 1989 under Yemen',
 'V-Dem codes Czechoslovakia and the Czech Republic as one country (country_text_id CZE, COW codes 315 until 1992, 316 from 1993) and North Yemen and Yemen as one country (YEM, COW 678 until 1989, 679 from 1990); '
 || 'checked 2026-12-12 against V-Dem v16. Czechia 1946–1992 (47 years) and Yemen 1946–1989 (44 years) in the database therefore hold the values of Czechoslovakia and North Yemen. '
 || 'Together with known_issue 7 (Germany 1949–1990 = Federal Republic) this is the source''s own continuity, not a loader decision. '
 || 'South Yemen (YMD, 91 years) is not loaded, see known_issue 9. — ACCEPTED until historical states are loaded as own units (CI-105).'),
('DDR',
 'DDR (Diplometrics): Germany, Russia and Yemen stand for West Germany, USSR and North Yemen; GDR, South Yemen and Serbia and Montenegro are not loaded',
 'Checked 2026-12-12 against the source file and the table: the source names Germany (1960–2024), Russia (1960–2024) and Yemen (1960–2024) as one state each, '
 || 'so the database holds West Germany until 1990, the USSR until 1991 and North Yemen until 1989 under 276, 643 and 887. '
 || 'Not in the database although in the source (sender rows): German Democratic Republic (1,604, 1960–1990), Yemen People''s Democratic Republic (420, 1968–1990), Serbia and Montenegro (1,138, 1992–2006). '
 || 'The OVERRIDES in src/ci/loader/ddr.py (east germany and west germany to DEU, yemen north and south to YEM) would load differently from the stored state; the rebuild must not reuse them (CI-211). '
 || 'Complements known_issue 98 (Czechoslovakia on Czechia, Yugoslavia on Serbia) and 45. — ACCEPTED until the rebuild (CI-211, CI-105).');

DO $$
DECLARE n integer; miss text;
BEGIN
    SELECT string_agg(a.short_code, ', ') INTO miss FROM neu a LEFT JOIN sources s ON s.short_code = a.short_code WHERE s.id IS NULL;
    IF miss IS NOT NULL THEN RAISE EXCEPTION 'Vorher: keine Quelle in sources für: % – Abbruch', miss; END IF;
    SELECT count(*) INTO n FROM neu;
    IF n <> 11 THEN RAISE EXCEPTION 'Vorher: % Zeilen in neu statt 11 – Abbruch', n; END IF;
    SELECT count(*) INTO n FROM known_issues k JOIN neu a ON k.title = a.title;
    IF n <> 0 THEN RAISE EXCEPTION 'Vorher: % dieser Titel gibt es schon – Abbruch', n; END IF;
    SELECT count(*) INTO n FROM known_issues;
    PERFORM set_config('hist.vorher', n::text, true);
    RAISE NOTICE 'Kontrolle vorher ok: known_issues %', n;
END $$;

INSERT INTO known_issues (scope, source_id, title, description, decision, decided_by)
SELECT 'source', s.id, a.title, a.description, 'accepted', 'julian'
FROM neu a JOIN sources s ON s.short_code = a.short_code;

DO $$
DECLARE n integer;
BEGIN
    SELECT count(*) INTO n FROM known_issues k JOIN neu a ON k.title = a.title;
    IF n <> 11 THEN RAISE EXCEPTION 'Nachher: % neue Titel statt 11 – Abbruch', n; END IF;
    SELECT count(*) INTO n FROM known_issues;
    IF n <> current_setting('hist.vorher')::integer + 11 THEN RAISE EXCEPTION 'Nachher: known_issues % statt vorher + 11 – Abbruch', n; END IF;
    RAISE NOTICE 'Kontrolle nachher ok: 11 Einträge neu, known_issues %', n;
END $$;

\if :{?ausfuehren}
COMMIT;
\echo 'COMMIT ausgeführt.'
\else
ROLLBACK;
\echo 'Probelauf: ROLLBACK. Zum Ausführen: -v ausfuehren=1'
\endif

-- Unabhängige Abfrage danach (Shell, nur lesend):
--   scripts/db_lesen.sh "SELECT k.id, s.short_code, k.decision, left(k.title, 90) AS titel FROM known_issues k JOIN sources s ON s.id = k.source_id WHERE k.title ~ '(historical|Czechoslovakia 1918|Germany, Russia and Yemen|Yemen before 1990)' AND k.id > 120 ORDER BY k.id;"
