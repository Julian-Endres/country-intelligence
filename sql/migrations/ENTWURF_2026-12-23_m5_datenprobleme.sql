-- =====================================================================
-- ENTWURF (Claude, 23.12.2026) – DB 1.5, M5: Datenprobleme aus der Bestandsaufnahme vom 23.12.
-- NICHT ausgeführt. Julian prüft und führt aus, NACH M3. Mit dem Ausführen nimmst du die acht Texte an (accepted, julian).
--
-- LESEKARTE: nur Beschreibungen, keine Werte, nichts wird gelöscht.
--   A  acht neue known_issues
--      1 COMTRADE   Peru: Importe 2010, 2012, 2013, 2015 um 21 bis 39 % zu hoch
--      2 COMTRADE   486 Land-Jahre weichen stark von der Weltbank ab (Guyana, Marokko, Sudan …)
--      3 WB         Sektoranteile unplausibel: Peru 1977, Brasilien 1978–1983, Oman 1961–1968 und andere
--      4 EI         Kohle, Gas, Öl: ab 2017 fehlen über 160 Länder
--      5 WB         CO₂ unbrauchbar für Färöer, Mikronesien, Marshallinseln, Palau, Nauru, Tuvalu, zu hoch für Malawi
--      6 WHO        43 Nullen mitten in Ausbrüchen
--      7 WID        Nachsteuer-Reihen von 37 kleinen Gebieten sind identisch (Bolivien ist NICHT dabei)
--      8 OWID_CO2   geladener Stand ist veraltet
--   B  known_issue 95 (Tuberkulose) um einen Satz ergänzt
--   C  17 Codes bekommen einen Hinweis in key_info, 3 WID-Codes eine richtige Einheit
-- Quelle der Befunde: /mnt/project-files/datenqualitaet/ENTWURF_2026-12-23_datenprobleme_v15.md, alle Zahlen am Dump vom 22.12. nachgemessen.
-- Ohne -v ausfuehren=1 endet die Datei mit ROLLBACK (Probelauf). Aufruf und Backup: docs/BEFEHLE.md §2 und §3.
-- =====================================================================
\set ON_ERROR_STOP on
BEGIN;

CREATE TEMP TABLE neu (nr integer PRIMARY KEY, scope text NOT NULL, sc text NOT NULL, indicator_code text, table_name text, title text NOT NULL, description text NOT NULL) ON COMMIT DROP;
INSERT INTO neu VALUES
(1, 'table', 'COMTRADE', NULL, 'trade.trade_products',
 'COMTRADE: Peru''s imports 2010, 2012, 2013 and 2015 are 21-39 % above the World Bank figure',
 'Sum of HS4 imports in trade.trade_products divided by WB:TM.VAL.MRCH.CD.WT, checked 2026-12-23. Peru: 1.21 in 2010, 1.38 in 2012, 1.39 in 2013, 1.30 in 2015; all other years 0.99-1.01. Exports in the same years: 1.07, 1.14, 1.13, 1.11. trade.trade_partners has the same totals. '
 || 'Many products are about twice as high in 2012 and 2013 as in 2011 and 2014 (cars, HS 8703: 1.2 / 3.5 / 3.5 / 1.8 billion USD in 2011-2014). Double counting in the source is likely but not proven. BACI shows the same level for 2013, but it is built from the same reports and is no independent confirmation. '
 || 'Do not show a Peruvian import series across these years; use WB:TM.VAL.MRCH.CD.WT for totals. — ACCEPTED until the cause is known.'),
(2, 'source', 'COMTRADE', NULL, NULL,
 'COMTRADE: 486 country-years differ strongly from World Bank merchandise trade (76 countries)',
 'Sum of HS4 trade per country, year and direction divided by WB:TX.VAL.MRCH.CD.WT or WB:TM.VAL.MRCH.CD.WT, checked 2026-12-23. Of 8,586 comparable combinations 486 (371 exports, 115 imports) are below two thirds or above one and a half times the World Bank figure. '
 || 'Clear cases: Guyana exports 2020-2022 (2.0 each), Morocco exports 2024 and 2025 (1.78 each), Sudan exports 2013 (5.44, mainly gold). Most frequent: Aruba, Seychelles, Benin, Honduras, Central African Republic, Belize, Maldives, Cabo Verde. '
 || 'Not affected: Germany, Colombia, Argentina and Mexico (0.96-1.03 in all years); Bolivia 0.98-1.20. The causes were not examined; re-exports, gold and different reporting systems are possible. '
 || 'Compare the total with the World Bank before using a country that is not listed here as unaffected. — ACCEPTED.'),
(3, 'source', 'WB', NULL, NULL,
 'WB: sector shares of GDP are implausible for Peru 1977, Brazil 1978-1983, Oman 1961-1968 and others',
 'Agriculture, industry and services (WB:NV.AGR.TOTL.ZS, WB:NV.IND.TOTL.ZS, WB:NV.SRV.TOTL.ZS) should add up to roughly 100 % or less. Source values that cannot be right: Peru 1977 adds up to 178.5 % (27.9 + 61.8 + 88.7, about twice the neighbouring years). '
 || 'Oman 1961-1968 118-170 %, Laos 1997 128 %, Libya 2011, 2013 and 2014 117-118 %, Brazil 1993 117 %, United Arab Emirates 1983-1993 up to 117 %, Kuwait 2020 116 %, Venezuela 1978 115 %. '
 || 'Industry and services are exactly equal in Brazil 1979-1983, Georgia 1986-1987 and Turkmenistan 1988-1989, so one of the two is a copy. Brazil 1978 has only a value for services (76.0). '
 || 'The values are stored as delivered by the World Bank API (2026-12-06). Leave these years out of charts. — ACCEPTED.'),
(4, 'source', 'EI', NULL, NULL,
 'EI: coal, gas and oil production cover 215 countries until 2016 but only 34, 49 and 50 from 2017 on',
 'EI:coal_production, EI:gas_production and EI:oil_production have 215 countries per year until 2016; from 2017 on only 34, 49 and 50 countries remain. A latest value per country therefore mixes 2016 with recent years, and a zero meaning no production exists only until 2016. A missing value after 2016 does not mean no production. '
 || 'The release used is no longer updated. Whether the break is in the raw file was not checked, because the file was not found. Compare countries within one year only, and use 2016 or earlier for all countries. — ACCEPTED.'),
(5, 'indicator', 'WB', 'WB:EN.GHG.CO2.MT.CE.AR5', NULL,
 'WB: CO2 emissions are unusable for six small island economies and too high for Malawi',
 'WB:EN.GHG.CO2.MT.CE.AR5 compared with OWID_CO2:co2, checked 2026-12-23. Far too low in all years: Faroe Islands (2022: 0.0021 instead of 0.72 Mt), Micronesia (0.0002 instead of 0.15) and Marshall Islands (0.0001 instead of 0.15). Nauru and Tuvalu are 0 in every year 1970-2024. '
 || 'Palau is 5 to 18 times too high (2022: 1.40 instead of 0.22 Mt) and therefore ranks first in the world per capita (78.7 t). Malawi is on average 2.5 times as high as in OWID_CO2. Greenland has a break in the series, see known_issue 4. '
 || 'The per-capita series WB:EN.GHG.CO2.PC.CE.AR5 and the change since 1990 (WB:EN.GHG.CO2.ZG.AR5) inherit the error. Use OWID_CO2:co2 for these countries and exclude them from rankings. — ACCEPTED.'),
(6, 'source', 'WHO', NULL, NULL,
 'WHO: 43 zero values for measles, mumps, pertussis and diphtheria lie between years with 100 or more cases',
 'A zero between two years with at least 100 reported cases each is most likely a missing report, not an absence of the disease; the WHO files do not say so. '
 || 'Diphtheria (WHS3_41): CAN 1977, COL 1980, LAO 1995. '
 || 'Pertussis (WHS3_43): AFG 2014, AGO 2002 and 2005, BFA 2020, CAN 1977, MDG 2010, 2017 and 2020, NER 2012 and 2021, PRK 1980, SDN 2024, URY 2014, USA 2009, UZB 2018, ZMB 2000. '
 || 'Mumps (WHS3_53): BFA 2014 and 2016, BOL 2012, JOR 2014, MEX 2009 and 2013, NIC 2004, PAN 2008, RWA 2023, SWZ 2018, URY 2014, UZB 2015 and 2018. '
 || 'Measles (WHS3_62): CAN 1977, DZA 2007, KIR 1979, LCA 1977, MAC 1977 and 1987, MRT 2020, SGP 1993, TJK 2024, TZA 2021, ZWE 2008. '
 || 'The zeros are in the raw files and are kept. Treat them as missing in time series. — ACCEPTED.'),
(7, 'source', 'WID', NULL, NULL,
 'WID: after-tax income series of 37 small economies are identical within three groups',
 'WID:gdiincj992:p0p100 and WID:sdiincj992 (p0p50, p90p100, p99p100) are exactly equal 1980-2024 within three groups, WID:rdiincj992:p0p100 up to rounding: 8 European micro-states and territories (AND GGY GIB IMN JEY LIE MCO SMR), 16 Caribbean economies (ABW AIA ATG BES CUW CYM DMA GRD KNA LCA MSR PRI SXM TCA VCT VGB), '
 || '13 Pacific and other islands (BMU FSM GRL KIR MHL NCL NRU PLW PYF SLB TUV VUT WSM). These are regional estimates, not country data. '
 || 'Bolivia, Paraguay, Guyana, Suriname and Venezuela share one series before tax (known_issue 88), but not after tax. Redistribution computed as pre-tax minus after-tax therefore compares a shared estimate with a different series for these countries. — ACCEPTED.'),
(8, 'source', 'OWID_CO2', NULL, NULL,
 'OWID_CO2: loaded values are older than the current file, recent years differ (Colombia 2024: 92.7 vs 106.3 Mt)',
 'Compared with the current OWID CO2 file on 2026-12-23: 70,520 of 218,554 stored values differ, 44,267 of them by more than 1 %. CO2 emissions 2024 in Mt, stored and current: Colombia 92.7 and 106.3, Bolivia 28.7 and 25.8, Peru 70.2 and 68.1, Germany 572.3 and 573.9. Methane and nitrous oxide are unchanged. '
 || 'The old loader does not update existing rows and is blocked since 2026-12-23; the values will be refreshed after its rebuild. Until then do not quote recent CO2 values without the date of the data. — ACCEPTED until the loader is rebuilt.');

-- Hinweise: neu = eigener Eintrag; anhang = Satz an den letzten Eintrag, weil key_info schon 5 Einträge hat (Höchstzahl)
CREATE TEMP TABLE hinweis (indicator_code text PRIMARY KEY, art text NOT NULL CHECK (art IN ('neu','anhang')), satz text NOT NULL) ON COMMIT DROP;
INSERT INTO hinweis VALUES
('FAO_LAND:country_area',    'neu',    'Some countries include coastal waters from a certain year on, which looks like growth (Norway 2013: 1.6 times, Dominican Republic 2019: 3 times); use FAO_LAND:land_area for areas and densities.'),
('UNDP:mys',                 'neu',    'Most 2023 values repeat 2022 (187 of 193 countries), so the last year shows no trend.'),
('UNDP:eys',                 'neu',    'Many 2023 values repeat 2022 (160 of 195 countries), so the last year shows no trend.'),
('WHO:alcohol_per_capita',   'neu',    'The 2019 values are identical to 2018 in all 185 countries, so the last year shows no trend.'),
('WB:SH.ALC.PCAP.FE.LI',     'neu',    'The 2019 values are identical to 2018 in all 185 countries, so the last year shows no trend.'),
('WB:SH.ALC.PCAP.MA.LI',     'neu',    'The 2019 values are identical to 2018 in all 185 countries, so the last year shows no trend.'),
('SIPRI:milex_gdp',          'neu',    'Same data as WB:MS.MIL.XPND.GD.ZS (World Bank copy of SIPRI, from 1960); not an independent confirmation.'),
('WB:MS.MIL.XPND.GD.ZS',     'neu',    'Same data as SIPRI:milex_gdp (original source, from 1949); not an independent confirmation.'),
('UNHCR:refugees_origin',    'neu',    'Same data as WB:SM.POP.RHCR.EO, which starts earlier (1960); not an independent confirmation.'),
('UNHCR:refugees_asylum',    'anhang', 'Same data as WB:SM.POP.RHCR.EA, which starts earlier (1960).'),
('WB:SM.POP.RHCR.EO',        'anhang', 'Same data as UNHCR:refugees_origin (from 2000).'),
('WB:SM.POP.RHCR.EA',        'anhang', 'Same data as UNHCR:refugees_asylum (from 2000).'),
('WHO:WSH_WATER_BASIC',      'neu',    'Same data as WB:SH.H2O.BASW.ZS (World Bank copy with fewer values); not an independent confirmation.'),
('WB:SH.H2O.BASW.ZS',        'neu',    'Same data as WHO:WSH_WATER_BASIC (original source, more values); not an independent confirmation.'),
('WHO:WSH_SANITATION_BASIC', 'neu',    'Same data as WB:SH.STA.BASS.ZS (World Bank copy with fewer values); not an independent confirmation.'),
('WB:SH.STA.BASS.ZS',        'neu',    'Same data as WHO:WSH_SANITATION_BASIC (original source, more values); not an independent confirmation.'),
('WB:SH.TBS.CURE.ZS',        'neu',    'Same data as WHO:TB_c_new_tsr (from 1995); not an independent confirmation.');

CREATE TEMP TABLE einheit (indicator_code text PRIMARY KEY, alt text NOT NULL, neu text NOT NULL) ON COMMIT DROP;
INSERT INTO einheit VALUES
('WID:ehfcari999:p0p100', 'CO2 emissions',             'million tonnes of CO2'),
('WID:khfcari999:p0p100', 'CO2 emissions per capita',  'tonnes of CO2 per capita'),
('WID:khfghgi999:p0p100', 'CO2 equivalent per capita', 'tonnes CO2 equivalent per capita');

-- Herkunft des Problems, steht als erster Satz in jeder Beschreibung (Julian 23.12.: Fehler müssen „komplett wasserfest“ sein)
CREATE TEMP TABLE herkunft (nr integer PRIMARY KEY, satz text NOT NULL CHECK (satz ~ '^Origin: (source|our loader|unresolved)')) ON COMMIT DROP;
INSERT INTO herkunft VALUES
(1, 'Origin: source. Our import total for 2013 (60,574,877,030 USD) equals the total Comtrade itself reports (API, checked 2026-12-23).'),
(2, 'Origin: source in the three cases checked. Our export totals for Guyana 2020, Morocco 2024 and Sudan 2013 equal the totals Comtrade itself reports (API, 2026-12-23); the other cases were not checked individually.'),
(3, 'Origin: source. All values named here are in the World Bank API files of 2026-12-06 (checked 2026-12-23).'),
(4, 'Origin: unresolved. The raw file was not kept, so an error of our loader cannot be excluded.'),
(5, 'Origin: source. The World Bank API file of 2026-12-06 has the same values (2022 for all seven countries, all years for Nauru and Tuvalu, checked 2026-12-23).'),
(6, 'Origin: source. All 43 zeros are in the WHO files of 2026-11-30 (checked 2026-12-23).'),
(7, 'Origin: source. The WID file has the same identical values within the groups (year 2020, 36 of 37 economies, checked 2026-12-23).'),
(8, 'Origin: our loader (never updates existing rows), to be repaired.');

DO $$
DECLARE n integer; r numeric;
BEGIN
    SELECT count(*) INTO n FROM neu JOIN known_issues k ON k.title = neu.title;
    IF n <> 0 THEN RAISE EXCEPTION 'Vorher: % Titel gibt es schon (Migration schon gelaufen?) – Abbruch', n; END IF;
    SELECT count(*) INTO n FROM neu JOIN sources s ON s.short_code = neu.sc;
    IF n <> 8 THEN RAISE EXCEPTION 'Vorher: nur % von 8 Quellen gefunden – Abbruch', n; END IF;
    SELECT count(*) INTO n FROM known_issues WHERE title LIKE 'COMTRADE: trade with Taiwan%';
    IF n <> 1 THEN RAISE EXCEPTION 'Vorher: M3 ist noch nicht gelaufen – Abbruch (Reihenfolge M1 bis M4, dann M5)'; END IF;
    -- Zahlen aus den Texten
    SELECT sum(p.fob_value) / max(i.value) INTO r FROM trade.trade_products p
      JOIN indicators i ON i.iso_numeric = p.iso_numeric AND i.time_period = p.year::text AND i.indicator_code = 'WB:TM.VAL.MRCH.CD.WT'
     WHERE p.iso_numeric = '604' AND p.year = 2013 AND p.flow_code = 'M';
    IF round(r, 2) IS DISTINCT FROM 1.39 THEN RAISE EXCEPTION 'Text 1: Peru 2013 % statt 1,39 – Abbruch', r; END IF;
    SELECT sum(value) INTO r FROM indicators WHERE iso_numeric = '604' AND time_period = '1977' AND indicator_code IN ('WB:NV.AGR.TOTL.ZS','WB:NV.IND.TOTL.ZS','WB:NV.SRV.TOTL.ZS');
    IF round(r, 1) IS DISTINCT FROM 178.5 THEN RAISE EXCEPTION 'Text 3: Peru 1977 % statt 178,5 – Abbruch', r; END IF;
    SELECT count(*) INTO n FROM indicators WHERE indicator_code = 'EI:coal_production' AND time_period = '2017';
    IF n <> 34 THEN RAISE EXCEPTION 'Text 4: Kohle 2017 % Länder statt 34 – Abbruch', n; END IF;
    SELECT count(*) INTO n FROM indicators WHERE indicator_code = 'WB:EN.GHG.CO2.MT.CE.AR5' AND iso_numeric IN ('520','798') AND value = 0;
    IF n <> 110 THEN RAISE EXCEPTION 'Text 5: % Nullen für Nauru und Tuvalu statt 110 – Abbruch', n; END IF;
    SELECT count(*) INTO n FROM (SELECT value, lag(value) OVER w AS p, lead(value) OVER w AS f, time_period::int AS y, lag(time_period::int) OVER w AS py, lead(time_period::int) OVER w AS fy
        FROM indicators WHERE indicator_code IN ('WHO:WHS3_41','WHO:WHS3_43','WHO:WHS3_53','WHO:WHS3_62') WINDOW w AS (PARTITION BY indicator_code, iso_numeric ORDER BY time_period::int)) q
     WHERE value = 0 AND p >= 100 AND f >= 100 AND py = y - 1 AND fy = y + 1;
    IF n <> 43 THEN RAISE EXCEPTION 'Text 6: % Nullen statt 43 – Abbruch', n; END IF;
    SELECT count(*) INTO n FROM indicators a JOIN indicators b USING (indicator_code, time_period)
     WHERE indicator_code = 'WID:sdiincj992:p0p50' AND time_period = '2020' AND a.iso_numeric = '533' AND b.value = a.value;
    IF n <> 16 THEN RAISE EXCEPTION 'Text 7: Karibik-Gruppe % statt 16 – Abbruch', n; END IF;
    SELECT value INTO r FROM indicators WHERE indicator_code = 'OWID_CO2:co2' AND iso_numeric = '170' AND time_period = '2024';
    IF round(r, 1) IS DISTINCT FROM 92.7 THEN RAISE EXCEPTION 'Text 8: Kolumbien 2024 % statt 92,7 (schon neu geladen?) – Abbruch', r; END IF;
    SELECT count(*) INTO n FROM indicators a JOIN indicators b USING (iso_numeric, time_period) WHERE a.indicator_code = 'WHO:TB_c_new_tsr' AND b.indicator_code = 'WB:SH.TBS.CURE.ZS' AND a.value = b.value;
    IF n <> 4298 THEN RAISE EXCEPTION 'known_issue 95: % gleiche Werte statt 4298 – Abbruch', n; END IF;
    -- Hinweise und Einheiten
    SELECT count(*) INTO n FROM hinweis h JOIN indicator_metadata m USING (indicator_code) WHERE m.status = 'active';
    IF n <> 17 THEN RAISE EXCEPTION 'Vorher: nur % von 17 Codes aktiv – Abbruch', n; END IF;
    SELECT count(*) INTO n FROM hinweis h JOIN indicator_metadata m USING (indicator_code) WHERE (h.art = 'neu') <> (coalesce(cardinality(m.key_info), 0) < 5);
    IF n <> 0 THEN RAISE EXCEPTION 'Vorher: bei % Codes passt neu/anhang nicht zur Zahl der key_info-Einträge – Abbruch', n; END IF;
    SELECT count(*) INTO n FROM einheit e JOIN indicator_metadata m ON m.indicator_code = e.indicator_code AND m.unit = e.alt;
    IF n <> 3 THEN RAISE EXCEPTION 'Vorher: nur % von 3 Einheiten wie erwartet – Abbruch', n; END IF;
    PERFORM set_config('m5.vorher', (SELECT count(*) FROM known_issues)::text, true);
    PERFORM set_config('m5.werte', (SELECT count(*) FROM indicators)::text, true);
    RAISE NOTICE 'Kontrolle vorher ok: known_issues %, 8 Texte, 17 Hinweise, 3 Einheiten, Zahlen stimmen', current_setting('m5.vorher');
END $$;

INSERT INTO known_issues (scope, source_id, indicator_code, table_name, title, description, decision, decided_by)
SELECT neu.scope, s.id, neu.indicator_code, neu.table_name, neu.title, h.satz || ' ' || neu.description, 'accepted', 'julian'
FROM neu JOIN herkunft h USING (nr) JOIN sources s ON s.short_code = neu.sc ORDER BY neu.nr;

UPDATE known_issues SET description = description || ' Added 2026-12-23: 4,298 of the values are identical to WB:SH.TBS.CURE.ZS (World Bank, same WHO source), which confirms these values indirectly.'
WHERE title LIKE 'CI-174 WHO:TB_c_new_tsr suspended%' AND description NOT LIKE '%Added 2026-12-23%';

UPDATE indicator_metadata m SET key_info = CASE h.art
        WHEN 'neu' THEN coalesce(m.key_info, '{}') || h.satz
        ELSE m.key_info[1:cardinality(m.key_info) - 1] || (m.key_info[cardinality(m.key_info)] || ' ' || h.satz) END
FROM hinweis h WHERE h.indicator_code = m.indicator_code;

UPDATE indicator_metadata m SET unit = e.neu FROM einheit e WHERE e.indicator_code = m.indicator_code;

DO $$
DECLARE n integer;
BEGIN
    SELECT count(*) INTO n FROM known_issues;
    IF n <> current_setting('m5.vorher')::integer + 8 THEN RAISE EXCEPTION 'Nachher: known_issues % statt vorher + 8 – Abbruch', n; END IF;
    SELECT count(*) INTO n FROM known_issues k JOIN neu ON neu.title = k.title WHERE k.description LIKE 'Origin: %';
    IF n <> 8 THEN RAISE EXCEPTION 'Nachher: % von 8 Texten nennen die Herkunft – Abbruch', n; END IF;
    SELECT count(*) INTO n FROM known_issues WHERE decision = 'to_fix';
    IF n <> 0 THEN RAISE EXCEPTION 'Nachher: % Einträge to_fix – Abbruch', n; END IF;
    SELECT count(*) INTO n FROM known_issues WHERE description LIKE '%Added 2026-12-23: 4,298%';
    IF n <> 1 THEN RAISE EXCEPTION 'Nachher: Ergänzung zu 95 steht %-mal da – Abbruch', n; END IF;
    SELECT count(*) INTO n FROM hinweis h JOIN indicator_metadata m USING (indicator_code) WHERE m.key_info[cardinality(m.key_info)] LIKE '%' || h.satz;
    IF n <> 17 THEN RAISE EXCEPTION 'Nachher: % von 17 Hinweisen stehen da – Abbruch', n; END IF;
    SELECT count(*) INTO n FROM einheit e JOIN indicator_metadata m ON m.indicator_code = e.indicator_code AND m.unit = e.neu;
    IF n <> 3 THEN RAISE EXCEPTION 'Nachher: % von 3 Einheiten gesetzt – Abbruch', n; END IF;
    SELECT count(*) INTO n FROM indicators;
    IF n <> current_setting('m5.werte')::integer THEN RAISE EXCEPTION 'Nachher: Zahl der Werte verändert – Abbruch'; END IF;
    RAISE NOTICE 'Kontrolle nachher ok: known_issues %, Werte unverändert %', (SELECT count(*) FROM known_issues), n;
END $$;

SELECT k.id, s.short_code, k.title FROM known_issues k JOIN sources s ON s.id = k.source_id JOIN neu ON neu.title = k.title ORDER BY k.id;

\if :{?ausfuehren}
COMMIT;
\echo 'COMMIT ausgeführt.'
\else
ROLLBACK;
\echo 'Probelauf: ROLLBACK. Zum Ausführen: -v ausfuehren=1'
\endif
