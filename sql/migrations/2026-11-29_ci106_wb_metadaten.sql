-- =====================================================================
-- ENTWURF (Claude, 29.11.2026) – CI-106 / CI-80 / CI-109 / CI-118: WB-Metadaten nach dem Neuladen
-- Ohne -v ausfuehren=1 endet die Datei mit ROLLBACK (Probelauf). Aufruf: docs/BEFEHLE.md §2 und §3.
-- Grundlage: reports/2026-11-29_wb_metadaten_stand.txt (DB-Stand 29.11. 21:14, ci_agent_readonly),
--            data/raw/wb/2026-11-29/*.json (API-Metadaten, sourceNote), reports/2026-11-29_wb_trocken/nur_in_db.csv.
-- Was die Datei tut (jede Änderung an den Altwert gebunden, Zahl vorher und nachher geprüft):
--   1. loader_script: 246 Codes → src/ci/loader/wb/wdi.py, 6 WGI-Schätzer → src/ci/loader/wb/governance.py
--      (alter, tatsächlicher Ladeweg). Altwert NULL bei allen 252 aktiven WB-Codes.
--   2. producer_definition aus der WB-API (sourceNote) für die 7 aktiven Codes, bei denen sie leer ist (CI-109 Teil 1).
--   3. WB:SI.POV.DDAY: unit '' → '% of population', scale_type NULL → 'percent' (wie SI.POV.NAHC; CI-80 WB-Teil).
--   4. known_issues: WGI (6 Codes, CI-118, Entscheidung Julian 29.11.) und Werte, die die WB nicht mehr liefert
--      (TX/TM.QTY.MRCH.XD.WD 2000–2004, BM.TRF.PWKR.CD.DT 513 Werte; Vorschlag Claude: behalten).
-- Nicht hier: Einheiten der 13 Indizes (Regel v3: Index ohne Einheit, bleiben NULL), Beschreibungen (Sekretär).
-- =====================================================================
\set ON_ERROR_STOP on
BEGIN;

CREATE TEMP TABLE pd_neu (code text PRIMARY KEY, text_neu text NOT NULL) ON COMMIT DROP;
INSERT INTO pd_neu VALUES
    ('WB:ER.H2O.FWST.ZS', 'The level of water stress: freshwater withdrawal as a proportion of available freshwater resources is the ratio between total freshwater withdrawn by all major sectors and total renewable freshwater resources, after taking into account environmental water requirements. Main sectors, as defined by ISIC standards, include agriculture; forestry and fishing; manufacturing; electricity industry; and services. This indicator is also known as water withdrawal intensity.'),
    ('WB:GC.TAX.TOTL.GD.ZS', 'Taxes are compulsory, unrequited payments, in cash or in kind, made by institutional units to government units. This indicator is expressed as a percentage of Gross Domestic Product (GDP) which is the total income earned through the production of goods and services in an economic territory during an accounting period.'),
    ('WB:SL.EMP.MPYR.ZS', 'Employers are those workers who, working on their own account or with one or a few partners, hold the type of jobs defined as a "self-employment jobs" i.e. jobs where the remuneration is directly dependent upon the profits derived from the goods and services produced), and, in this capacity, have engaged, on a continuous basis, one or more persons to work for them as employee(s).'),
    ('WB:SL.EMP.SELF.ZS', 'Self-employed workers are those workers who, working on their own account or with one or a few partners or in cooperative, hold the type of jobs defined as a "self-employment jobs." i.e. jobs where the remuneration is directly dependent upon the profits derived from the goods and services produced. Self-employed workers include sub-categories of employers, own-account workers and members of producers'' cooperatives and contributing family workers.'),
    ('WB:SL.EMP.WORK.ZS', 'Wage and salaried workers (employees) are those workers who hold the type of jobs defined as "paid employment jobs," where the incumbents hold explicit (written or oral) or implicit employment contracts that give them a basic remuneration that is not directly dependent upon the revenue of the unit for which they work.'),
    ('WB:ST.INT.ARVL', 'International inbound tourists (overnight visitors) are the number of tourists who travel to a country other than that in which they have their usual residence, but outside their usual environment, for a period not exceeding 12 months and whose main purpose in visiting is other than an activity remunerated from within the country visited. When data on number of tourists are not available, the number of visitors, which includes tourists, same-day visitors, cruise passengers, and crew members, is shown instead. Sources and collection methods for arrivals differ across countries. In some cases data are from border statistics (police, immigration, and the like) and supplemented by border surveys. In other cases data are from tourism accommodation establishments. For some countries number of arrivals is limited to arrivals by air and for others to arrivals staying in hotels. Some countries include arrivals of nationals residing abroad while others do not. Caution should thus be used in comparing arrivals across countries. The data on inbound tourists refer to the number of arrivals, not to the number of people traveling. Thus a person who makes several trips to a country during a given period is counted each time as a new arrival.'),
    ('WB:SI.POV.DDAY', 'Poverty headcount ratio at $3.00 a day is the percentage of the population living on less than $3.00 a day at 2021 purchasing power adjusted prices. As a result of revisions in PPP exchange rates, poverty rates for individual countries cannot be compared with poverty rates reported in earlier editions.');

CREATE TEMP TABLE wgi (code text PRIMARY KEY) ON COMMIT DROP;
INSERT INTO wgi VALUES ('WB:CC.EST'), ('WB:GE.EST'), ('WB:PV.EST'), ('WB:RL.EST'), ('WB:RQ.EST'), ('WB:VA.EST');

-- Kontrolle vorher
DO $$
DECLARE n integer; wb integer;
BEGIN
    SELECT id INTO wb FROM sources WHERE short_code = 'WB';
    IF wb IS NULL THEN RAISE EXCEPTION 'Quelle WB fehlt'; END IF;
    SELECT count(*) INTO n FROM indicator_metadata WHERE source_id = wb AND status = 'active' AND loader_script IS NULL;
    IF n <> 252 THEN RAISE EXCEPTION 'loader_script: erwartet 252 aktive WB-Codes ohne Wert, gefunden %', n; END IF;
    SELECT count(*) INTO n FROM indicator_metadata m JOIN pd_neu p ON p.code = m.indicator_code
     WHERE coalesce(trim(m.producer_definition), '') = '';
    IF n <> 7 THEN RAISE EXCEPTION 'producer_definition: erwartet 7 leere, gefunden %', n; END IF;
    SELECT count(*) INTO n FROM indicator_metadata
     WHERE indicator_code = 'WB:SI.POV.DDAY' AND trim(coalesce(unit, 'x')) = '' AND scale_type IS NULL;
    IF n <> 1 THEN RAISE EXCEPTION 'SI.POV.DDAY: Altwerte unit/scale_type nicht wie erwartet'; END IF;
    SELECT count(*) INTO n FROM known_issues
     WHERE title LIKE 'WGI estimate not updatable%' OR title LIKE 'Values no longer supplied by the World Bank%';
    IF n <> 0 THEN RAISE EXCEPTION 'known_issues existieren schon (% Zeilen) – schon gelaufen?', n; END IF;
    SELECT count(*) INTO n FROM indicators i JOIN wgi w ON w.code = i.indicator_code WHERE i.source_id = wb;
    IF n = 0 THEN RAISE EXCEPTION 'keine WGI-Werte gefunden'; END IF;
    RAISE NOTICE 'Vorher: WGI-Werte %', n;
END $$;

-- 1. loader_script
UPDATE indicator_metadata m SET loader_script = 'src/ci/loader/wb/governance.py'
FROM wgi w WHERE m.indicator_code = w.code AND m.loader_script IS NULL;
UPDATE indicator_metadata m SET loader_script = 'src/ci/loader/wb/wdi.py'
FROM sources s
WHERE s.id = m.source_id AND s.short_code = 'WB' AND m.status = 'active' AND m.loader_script IS NULL;

-- 2. producer_definition
UPDATE indicator_metadata m SET producer_definition = p.text_neu
FROM pd_neu p WHERE m.indicator_code = p.code AND coalesce(trim(m.producer_definition), '') = '';

-- 3. SI.POV.DDAY
UPDATE indicator_metadata SET unit = '% of population', scale_type = 'percent'
WHERE indicator_code = 'WB:SI.POV.DDAY' AND trim(coalesce(unit, 'x')) = '' AND scale_type IS NULL;

-- 4. known_issues
INSERT INTO known_issues (scope, source_id, indicator_code, title, description, decision)
SELECT 'indicator', s.id, w.code,
       'WGI estimate not updatable via the World Bank API (state May 2026)',
       'The World Bank API lists this Worldwide Governance Indicators estimate only under "WDI Database Archives"; a data request returns "The indicator was not found. It may have been deleted or archived" (checked 14.11.2026). Values are from the load in May 2026 (1996–2023) and are not refreshed by src/ci/loader/wb/wdi.py. A separate loading route from the WGI dataset follows after DB v1.0 (CI-118, decision Julian 29.11.2026).',
       'accepted'
FROM wgi w, sources s WHERE s.short_code = 'WB';

INSERT INTO known_issues (scope, source_id, indicator_code, title, description, decision)
SELECT 'indicator', s.id, v.code, 'Values no longer supplied by the World Bank: ' || v.kurz, v.text, 'accepted'
FROM sources s, (VALUES
    ('WB:TX.QTY.MRCH.XD.WD', '2000–2004',
     'The World Bank API (download 29.11.2026, lastupdated 11.11.2026) supplies this index only from 2005. The 992 values for 2000–2004 (199 countries) come from the load in May 2026 and are kept; they may not be consistent with the revised series from 2005. List: reports/2026-11-29_wb_trocken/nur_in_db.csv (CI-106).'),
    ('WB:TM.QTY.MRCH.XD.WD', '2000–2004',
     'The World Bank API (download 29.11.2026, lastupdated 11.11.2026) supplies this index only from 2005. The 992 values for 2000–2004 (199 countries) come from the load in May 2026 and are kept; they may not be consistent with the revised series from 2005. List: reports/2026-11-29_wb_trocken/nur_in_db.csv (CI-106).'),
    ('WB:BM.TRF.PWKR.CD.DT', '513 country-years',
     'The World Bank API (download 29.11.2026, lastupdated 11.11.2026) no longer supplies 513 country-years (63 countries, 2005–2024) that were loaded in May 2026. They are kept unchanged. List: reports/2026-11-29_wb_trocken/nur_in_db.csv (CI-106).')
) AS v(code, kurz, text)
WHERE s.short_code = 'WB';

-- Kontrolle nachher
DO $$
DECLARE n integer;
BEGIN
    SELECT count(*) INTO n FROM indicator_metadata WHERE loader_script = 'src/ci/loader/wb/wdi.py';
    IF n <> 246 THEN RAISE EXCEPTION 'wdi.py: erwartet 246, gefunden %', n; END IF;
    SELECT count(*) INTO n FROM indicator_metadata WHERE loader_script = 'src/ci/loader/wb/governance.py';
    IF n <> 6 THEN RAISE EXCEPTION 'governance.py: erwartet 6, gefunden %', n; END IF;
    SELECT count(*) INTO n FROM indicator_metadata m JOIN pd_neu p ON p.code = m.indicator_code
     WHERE m.producer_definition = p.text_neu;
    IF n <> 7 THEN RAISE EXCEPTION 'producer_definition: erwartet 7 neu, gefunden %', n; END IF;
    SELECT count(*) INTO n FROM known_issues
     WHERE title LIKE 'WGI estimate not updatable%' OR title LIKE 'Values no longer supplied by the World Bank%';
    IF n <> 9 THEN RAISE EXCEPTION 'known_issues: erwartet 9 neu, gefunden %', n; END IF;
END $$;

-- Zur Ansicht
SELECT loader_script, count(*) FROM indicator_metadata m JOIN sources s ON s.id = m.source_id
WHERE s.short_code = 'WB' GROUP BY 1 ORDER BY 1 NULLS LAST;
SELECT indicator_code, unit, scale_type, left(producer_definition, 60) AS pd FROM indicator_metadata
WHERE indicator_code IN (SELECT code FROM pd_neu) ORDER BY 1;
SELECT id, indicator_code, title FROM known_issues WHERE indicator_code LIKE 'WB:%' ORDER BY id;

\if :{?ausfuehren}
    COMMIT;
\else
    ROLLBACK;
\endif
