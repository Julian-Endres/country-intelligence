-- =====================================================================
-- ENTWURF (Claude, 22.12.2026) – DB 1.5, M3: acht known_issues
-- NICHT ausgeführt. Julian prüft und führt aus. Mit dem Ausführen nimmst du die acht Texte an (decision accepted, decided_by julian).
--
-- LESEKARTE: nur Einträge in known_issues, keine Werte, nichts wird gelöscht. known_issues steigt um 8 (heute 97 → 105).
--   1 UCDP       nur ein Land je Konflikt, und zwar das mit der kleinsten Nummer          (Atlas-Prüfung 22.12.)
--   2 COMTRADE   Taiwan steckt in Code 490, eine Zeile liegt falsch auf Monaco             (Atlas-Prüfung 22.12.)
--   3 COMTRADE   Bolivien: Exporte bis 2019 höher als bei der Weltbank; Nigeria schwankt      (CI-289)
--   4 FH         Gebiete (Hongkong, Westsahara, Palästina …) sind nicht geladen             (Atlas-Prüfung 22.12.)
--   5 IMDB       zählt Titel mit Fassung im Land, nicht Produktionen                       (CI-195)
--   6 OPENMETEO  Temperatur passt nicht zur Quelle (Bolivien 2020: 12,4 statt 23,9 °C), nur 48 Länder (CI-193)
--   7 FAO_LAND   Deutschland und Palau: Natur- und Pflanzwald exakt gleich groß             (CI-219)
--   8 UNGAIP     2025: elf Länder mit wenigen Stimmen, darunter Bolivien                   (CI-264)
-- NICHT dabei, weil schon vorhanden: SAMAYO Küstenlänge (129, CI-191) und RSF (133, CI-173).
-- Alle Zahlen am 22.12. an der wiederhergestellten Kopie des Dumps vom selben Tag gemessen; die wichtigsten prüft die Datei selbst.
-- Ohne -v ausfuehren=1 endet die Datei mit ROLLBACK (Probelauf). Aufruf und Backup: docs/BEFEHLE.md §2 und §3.
-- =====================================================================
\set ON_ERROR_STOP on
BEGIN;

CREATE TEMP TABLE neu (nr integer PRIMARY KEY, scope text NOT NULL, sc text NOT NULL, indicator_code text, table_name text, title text NOT NULL, description text NOT NULL) ON COMMIT DROP;
INSERT INTO neu VALUES
(1, 'source', 'UCDP', NULL, NULL,
 'UCDP: conflict tables store one country per conflict-year, the one with the lowest GW code',
 'conflicts_state, conflicts_nonstate and conflicts_onesided hold one country per row. If the source lists several, the loader keeps the first, and the source sorts them by Gleditsch-Ward number, so the lowest number wins, not the most affected country. '
 || 'Release 26.1: 159 of 2,816 state-based conflict-years, 76 of 1,821 non-state and 229 of 1,408 one-sided rows list several countries; 699 country assignments are missing. '
 || 'Examples: the war between Russia and Ukraine 2022-2025 is stored under Russia only, Iraq 2003 under the United States only, India-Pakistan under India only. South Korea and Taiwan have no state-based row at all. '
 || 'In addition 17 state-based conflict-years are not loaded because the first location is not a country of today (South Vietnam 10, South Yemen 5, Hyderabad 2). '
 || 'Meaning of location (codebooks 26.1): in the state-based data the country whose government has a primary claim in the dispute, not necessarily the place of fighting; in the other two the countries where violence took place, from one death on. '
 || 'For violence on the territory of a country use UCDP:ged_deaths_total, UCDP:ged_deaths_civilians and UCDP:ged_events. — ACCEPTED until all locations are stored.'),
(2, 'source', 'COMTRADE', NULL, NULL,
 'COMTRADE: trade with Taiwan is in partner code 490 (Other Asia, nes), which has no country',
 'UN Comtrade reports Taiwan as "Other Asia, not elsewhere specified" (code 490). In trade.trade_partners code 490 has 8,171 rows (2000-2025) with partner_iso S19, so Taiwan is missing in every query that joins on countries. Some reporters may use the code for other unspecified areas, so it is mostly, not strictly, Taiwan. '
 || 'Partner code 492 (Europe EU, nes) carries MCO in the Comtrade reference list; one row (Sierra Leone, imports 2002, 200,295 USD) is therefore stored under Monaco and is wrong. '
 || 'Rows are kept as delivered. Label code 490 as "Other Asia, nes (mostly Taiwan)" and exclude code 492. — ACCEPTED.'),
(3, 'table', 'COMTRADE', NULL, 'trade.trade_products',
 'COMTRADE: Bolivia''s exports exceed the World Bank figure until 2019 (2-20 %), Nigeria deviates in both directions',
 'Sum of HS4 exports in trade.trade_products divided by WB:TX.VAL.MRCH.CD.WT, checked 2026-12-22. Bolivia: 1.20 in 2000, 1.04-1.06 in 2001-2005, 1.06-1.11 in 2006-2014, 1.02-1.07 in 2015-2019, 0.98-1.01 from 2020 on. Nigeria: between 0.81 (2007) and 1.29 (2000). United States 0.996-1.012, Germany 0.988-1.013, Japan 1.000-1.001. '
 || 'The cause is not established (re-exports, valuation and later revisions are possible). For shares within one year use either source, but do not mix them in one series for Bolivia before 2015 or for Nigeria. — ACCEPTED, to be compared with BACI (CI-289, CI-237).'),
(4, 'source', 'FH', NULL, NULL,
 'FH: territories are not loaded (Hong Kong, Macao, Puerto Rico, Western Sahara, West Bank, Gaza and others)',
 'Freedom House rates territories on a separate sheet of its file (Territory Ratings, Statuses; 26 entries in the 1973-2024 file). The loader reads only the country sheet, so these ratings are missing. Affected areas that exist in countries: Hong Kong, Macao, Puerto Rico, Western Sahara and Palestine (rated separately as West Bank and Gaza Strip, earlier also as one unit). '
 || 'An empty value for these areas means not loaded, not unrated. Entries for occupied or disputed parts of states (for example Crimea, Indian Kashmir, Transnistria) must never be added to the state. — ACCEPTED, loading is a decision for 2027.'),
(5, 'source', 'IMDB', NULL, NULL,
 'IMDB: values count titles with a release version in a country, not titles produced there',
 'IMDB:movies, IMDB:tvseries and IMDB:total count each title once in every region for which IMDb lists a title version (title.akas). A film with versions for 80 countries counts in 80 countries. The values measure how much of the catalogue reached a country, not its film production, and depend on how completely IMDb records versions. Sums over countries are meaningless. '
 || 'The loader comment says only original entries are counted, the code does not filter on isOriginalTitle. Titles without region or start year are skipped without a count. The non-commercial files contain no production country. — ACCEPTED, rebuild planned (CI-195).'),
(6, 'source', 'OPENMETEO', NULL, NULL,
 'OPENMETEO: temperatures do not match the source (Bolivia 2020: 12.4 instead of 23.9 °C), 48 countries only',
 'Three samples fetched from the API in November 2026 (data/reference/openmeteo_*.json) were compared with the stored values on 2026-12-24. Mean temperature: Bolivia 2020 is stored as 12.38 °C, the sample gives 23.94 °C; Brazil 2023 25.50 against 26.46 °C; Afghanistan 2020 is identical (14.89 °C). '
 || 'Precipitation and sunshine agree in all three. A different terrain height behind the temperature would fit this pattern, but is not proven. Other countries and years cannot be checked, because the raw files of the load were not kept. '
 || 'Values exist for 48 countries only, each with 15 to 22 of the 24 years 2000-2023; Germany, Japan, Nigeria and the United States have none. Each value is one grid cell at the point in countries.latitude/longitude, not a national average. '
 || 'Do not use OPENMETEO:temp_mean, neither between countries nor as the climate of a country, until it has been fetched again. — ACCEPTED (CI-193).'),
(7, 'source', 'FAO_LAND', NULL, NULL,
 'FAO_LAND: planted and naturally regenerating forest are exactly equal for Germany and Palau',
 'For Germany FAO_LAND:planted_forest and FAO_LAND:nat_regen_forest have the same value in all 36 years 1990-2025 (each 5,740.7 thousand ha in 2025), for Palau in all 35 years; elsewhere this happens in one single year (Israel). Two independent areas do not match exactly for decades, so the split is most likely an assumed 50:50 division of the forest area and not a measurement. Not confirmed with the FRA country report. '
 || 'Use the total forest area for these two countries, not the split. — ACCEPTED (CI-219).'),
(8, 'source', 'UNGAIP', 'UNGAIP:NVotesFP', NULL,
 'UNGAIP: ideal points for 2025 rest on few votes for eleven countries, among them Bolivia',
 'UNGAIP:NVotesFP 2025 is 188 at the median, but below 100 for eleven countries: Madagascar 11, São Tomé and Príncipe 12, Saint Vincent and the Grenadines 16, Bolivia 40, Dominica 48, Nauru 55, South Sudan 56, Kiribati 69, Benin 78, Eswatini 84, Syria 93. '
 || 'For Bolivia this is confirmed in the UN voting data: no vote in 152 of 192 roll calls of 2025 (UNVOTE:nonvote_share 79.2 % after 4.2 % in 2024). The reason is not established. The ideal point 2025 of these countries has a wide interval (Bolivia -1.19 to 0.00); do not read the change from 2024 as a change of position. — ACCEPTED (CI-264).');

-- Herkunft des Problems, steht als erster Satz in jeder Beschreibung (Julian 23.12.: Fehler müssen „komplett wasserfest“ sein)
CREATE TEMP TABLE herkunft (nr integer PRIMARY KEY, satz text NOT NULL CHECK (satz ~ '^Origin: (source|our loader|unresolved)')) ON COMMIT DROP;
INSERT INTO herkunft VALUES
(1, 'Origin: our loader (keeps only the first location), to be repaired.'),
(2, 'Origin: source. Both codes are defined this way in the Comtrade partner list (local copy checked 2026-12-23).'),
(3, 'Origin: source. Our totals for Bolivia 2010 and Nigeria 2007 equal the totals Comtrade itself reports (API, checked 2026-12-23).'),
(4, 'Origin: our loader (reads only the country sheet), to be repaired.'),
(5, 'Origin: our loader (counts title versions, its comment says otherwise), to be repaired.'),
(6, 'Origin: our loader for the missing countries and years (failed requests were skipped), to be repaired. The cause of the wrong temperatures is unresolved.'),
(7, 'Origin: source. The FAOSTAT file of 2026-10-01 has the same equal values in all 71 country-years (checked 2026-12-23).'),
(8, 'Origin: source. The author file has the same vote counts for all eleven countries (checked 2026-12-23).');

DO $$
DECLARE n integer; a numeric; b numeric;
BEGIN
    SELECT count(*) INTO n FROM neu JOIN known_issues k ON k.title = neu.title;
    IF n <> 0 THEN RAISE EXCEPTION 'Vorher: % Titel gibt es schon (Migration schon gelaufen?) – Abbruch', n; END IF;
    SELECT count(*) INTO n FROM neu JOIN sources s ON s.short_code = neu.sc;
    IF n <> 8 THEN RAISE EXCEPTION 'Vorher: nur % von 8 Quellen gefunden – Abbruch', n; END IF;
    -- Zahlen aus den Texten, die sich seit dem 22.12. geändert haben könnten
    SELECT count(*) INTO n FROM politics.conflicts_state;                                IF n <> 2799 THEN RAISE EXCEPTION 'Text 1: conflicts_state % statt 2799 – Abbruch', n; END IF;
    SELECT count(*) INTO n FROM trade.trade_partners WHERE partner_code = 490;           IF n <> 8171 THEN RAISE EXCEPTION 'Text 2: Code 490 % statt 8171 – Abbruch', n; END IF;
    SELECT count(*) INTO n FROM trade.trade_partners WHERE partner_code = 492;           IF n <> 1 THEN RAISE EXCEPTION 'Text 2: Code 492 % statt 1 – Abbruch', n; END IF;
    SELECT count(*) INTO n FROM indicators i JOIN sources s ON s.id = i.source_id WHERE s.short_code = 'FH' AND i.iso_numeric IN ('344','446','630','732','275');
    IF n <> 0 THEN RAISE EXCEPTION 'Text 4: FH hat schon % Werte für Gebiete – Abbruch', n; END IF;
    SELECT count(DISTINCT iso_numeric) INTO n FROM indicators WHERE indicator_code = 'OPENMETEO:temp_mean'; IF n <> 48 THEN RAISE EXCEPTION 'Text 6: % Länder statt 48 – Abbruch', n; END IF;
    SELECT count(*) INTO n FROM indicators WHERE indicator_code = 'OPENMETEO:temp_mean' AND (iso_numeric, time_period, round(value::numeric, 2)) IN (('068','2020',12.38), ('076','2023',25.50), ('004','2020',14.89));
    IF n <> 3 THEN RAISE EXCEPTION 'Text 6: nur % von 3 Temperaturen wie im Text – Abbruch', n; END IF;
    SELECT count(*) INTO n FROM indicators x JOIN indicators y USING (iso_numeric, time_period)
    WHERE x.indicator_code = 'FAO_LAND:nat_regen_forest' AND y.indicator_code = 'FAO_LAND:planted_forest' AND x.value = y.value AND x.iso_numeric IN ('276','585');
    IF n <> 71 THEN RAISE EXCEPTION 'Text 7: % gleiche Jahre statt 36 + 35 – Abbruch', n; END IF;
    SELECT count(*) INTO n FROM indicators WHERE indicator_code = 'UNGAIP:NVotesFP' AND time_period = '2025' AND value < 100;
    IF n <> 11 THEN RAISE EXCEPTION 'Text 8: % Länder unter 100 statt 11 – Abbruch', n; END IF;
    SELECT count(*) INTO n FROM known_issues;
    PERFORM set_config('m3.vorher', n::text, true);
    RAISE NOTICE 'Kontrolle vorher ok: known_issues %, 8 neue Texte, Zahlen stimmen', n;
END $$;

INSERT INTO known_issues (scope, source_id, indicator_code, table_name, title, description, decision, decided_by)
SELECT neu.scope, s.id, neu.indicator_code, neu.table_name, neu.title, h.satz || ' ' || neu.description, 'accepted', 'julian'
FROM neu JOIN herkunft h USING (nr) JOIN sources s ON s.short_code = neu.sc ORDER BY neu.nr;

DO $$
DECLARE n integer;
BEGIN
    SELECT count(*) INTO n FROM known_issues;
    IF n <> current_setting('m3.vorher')::integer + 8 THEN RAISE EXCEPTION 'Nachher: known_issues % statt vorher + 8 – Abbruch', n; END IF;
    SELECT count(*) INTO n FROM known_issues k JOIN neu ON neu.title = k.title WHERE k.description LIKE 'Origin: %';
    IF n <> 8 THEN RAISE EXCEPTION 'Nachher: % von 8 Texten nennen die Herkunft – Abbruch', n; END IF;
    SELECT count(*) INTO n FROM known_issues WHERE decision = 'to_fix';
    IF n <> 0 THEN RAISE EXCEPTION 'Nachher: % Einträge to_fix – Abbruch', n; END IF;
    RAISE NOTICE 'Kontrolle nachher ok: known_issues %', (SELECT count(*) FROM known_issues);
END $$;

SELECT k.id, s.short_code, k.title FROM known_issues k JOIN sources s ON s.id = k.source_id JOIN neu ON neu.title = k.title ORDER BY k.id;

\if :{?ausfuehren}
COMMIT;
\echo 'COMMIT ausgeführt.'
\else
ROLLBACK;
\echo 'Probelauf: ROLLBACK. Zum Ausführen: -v ausfuehren=1'
\endif

-- Unabhängige Abfrage danach (Shell, nur lesend):
--   scripts/db_lesen.sh "SELECT decision, count(*) FROM known_issues GROUP BY decision ORDER BY decision;"
