-- =====================================================================
-- ENTWURF (Claude, 29.11.2026) – v1.0-Kleinpunkte aus dem Readiness-Lauf 22:07
-- Ohne -v ausfuehren=1 endet die Datei mit ROLLBACK (Probelauf). Aufruf: docs/BEFEHLE.md §2 und §3.
-- Grundlage: reports/readiness/stand_20261129_2207.txt, reports/2026-11-29_sources_ids.txt,
--            reports/2026-11-29_pwt_ohne_einheit.txt, reports/2026-11-29_pwt_legende.txt,
--            data/raw/wb/2026-11-29/{TX.VAL.FUEL.ZS.UN,BX.GSR.TRVL.ZS}.json, docs/SOURCES_AVAILABLE.md.
-- Was die Datei tut (jede Änderung an den Altwert gebunden, Zahlen vorher und nachher geprüft):
--   A. R1.4: 2 known_issues (WB-Werte über 100 %, Quellwerte laut Rohdatei), Titel von known_issue 5
--      auf den heutigen Stand (Zahlen werden in der DB gezählt, nicht eingetippt).
--   B. R4.2 (CI-80): unit für 8 PWT-Codes (Anteile und Raten, in der Quelle als Bruchteil 0–1).
--   C. R2.4: 3 EPR-Codes ohne Werte auf deprecated (known_issue 37, Neuaufbau nach v1.0, Entscheidung 24.11.).
--   D. R2.5/R2.6 (CI-81): 9 fehlende Einträge in relational_table_metadata, source_id für die 9 politics-Tabellen.
-- Nicht hier: grain und join_keys (CI-65), domain/category/dimension der Tabellen (Taxonomie, nicht v1.0),
--             loader_script der 9 politics-Tabellen, die 2 WHO-Codes aus R2.4 (CI-174), WVS-Einheiten (CI-160).
-- =====================================================================
\set ON_ERROR_STOP on
BEGIN;

CREATE TEMP TABLE pwt_neu (code text PRIMARY KEY, unit_neu text NOT NULL) ON COMMIT DROP;
INSERT INTO pwt_neu VALUES
    ('PWT:csh_c', 'fraction of GDP'),
    ('PWT:csh_g', 'fraction of GDP'),
    ('PWT:csh_i', 'fraction of GDP'),
    ('PWT:csh_m', 'fraction of GDP'),
    ('PWT:csh_x', 'fraction of GDP'),
    ('PWT:labsh', 'fraction of GDP'),
    ('PWT:delta', 'fraction per year'),
    ('PWT:irr',   'fraction per year');

CREATE TEMP TABLE epr_alt (code text PRIMARY KEY) ON COMMIT DROP;
INSERT INTO epr_alt VALUES ('EPR:discriminated_share'), ('EPR:excluded_share'), ('EPR:n_groups');

CREATE TEMP TABLE rtm_neu (schema_name text, table_name text PRIMARY KEY, short_code text NOT NULL,
                           loader text, status text NOT NULL, description text NOT NULL) ON COMMIT DROP;
INSERT INTO rtm_neu VALUES
    ('trade', 'trade_products', 'COMTRADE', 'src/ci/loader/comtrade.py', 'active',
     'Goods exports and imports by country, HS4 product and year from UN Comtrade.'),
    ('trade', 'trade_partners', 'COMTRADE', 'src/ci/loader/comtrade.py', 'active',
     'Goods trade by country, trading partner and year from UN Comtrade.'),
    ('international', 'diplomatic_relations', 'DASID', 'src/ci/loader/dasid.py', 'active',
     'Annual diplomatic interactions between pairs of states from the DASID dataset.'),
    ('international', 'diplomatic_representation', 'DDR', 'src/ci/loader/ddr.py', 'active',
     'Diplomatic representation between pairs of states, 1960–2024, from the Diplometrics dataset.'),
    ('international', 'colonial_history', 'COLDAT', 'src/ci/loader/coldat.py', 'active',
     'Colonial rulers and colonial periods per country from the COLDAT Colonial Dates dataset.'),
    ('history', 'ethnic_groups', 'EPR', 'src/ci/loader/epr.py', 'active',
     'Politically relevant ethnic groups per country and period from the Ethnic Power Relations dataset.'),
    ('culture', 'country_facts', 'SAMAYO', 'src/ci/loader/samayo/fakten.py', 'active',
     'Basic facts per country from samayo/country-json (not an official source).'),
    ('culture', 'national_dishes', 'SAMAYO', 'src/ci/loader/samayo/gerichte.py', 'active',
     'National dishes per country from samayo/country-json (not an official source).'),
    ('biodiversity', 'species_occurrences', 'GBIF', NULL, 'experimental',
     'Species occurrence counts per country from GBIF; the loader was removed on 29.11.2026 and GBIF will be set up again.');

CREATE TEMP TABLE rtm_quelle (table_name text PRIMARY KEY, short_code text NOT NULL) ON COMMIT DROP;
INSERT INTO rtm_quelle VALUES
    ('conflicts_state', 'UCDP'), ('conflicts_state_actors', 'UCDP'), ('conflicts_nonstate', 'UCDP'),
    ('conflicts_onesided', 'UCDP'), ('conflict_context', 'UCDP'),
    ('marpor_elections', 'MARPOR'), ('political_parties', 'MARPOR'),
    ('constitutional_events', 'CCP'), ('coups', 'CLINE');

-- Kontrolle vorher
DO $$
DECLARE n integer; t text;
BEGIN
    -- A
    SELECT count(*) INTO n FROM known_issues WHERE title LIKE 'Values above 100%';
    IF n <> 0 THEN RAISE EXCEPTION 'A: known_issues > 100 %% existieren schon (% Zeilen) – schon gelaufen?', n; END IF;
    SELECT count(*) INTO n FROM indicators
     WHERE (indicator_code = 'WB:TX.VAL.FUEL.ZS.UN' OR indicator_code = 'WB:BX.GSR.TRVL.ZS') AND value > 100;
    IF n <> 14 THEN RAISE EXCEPTION 'A: erwartet 14 Werte über 100, gefunden %', n; END IF;
    SELECT title INTO t FROM known_issues WHERE id = 5;
    IF t IS NULL OR t NOT LIKE 'Negative Anteile (268 Werte, 56 Länder%' THEN
        RAISE EXCEPTION 'A: Titel von known_issue 5 nicht wie erwartet: %', t; END IF;
    RAISE NOTICE 'A vorher, Titel 5: %', t;
    SELECT description INTO t FROM known_issues WHERE id = 5;
    RAISE NOTICE 'A vorher, Beschreibung 5 (wird NICHT geändert, bitte lesen): %', t;
    -- B
    SELECT count(*) INTO n FROM indicator_metadata m JOIN pwt_neu p ON p.code = m.indicator_code
     WHERE m.status = 'active' AND coalesce(trim(m.unit), '') = '';
    IF n <> 8 THEN RAISE EXCEPTION 'B: erwartet 8 PWT-Codes ohne unit, gefunden %', n; END IF;
    -- C
    SELECT count(*) INTO n FROM indicator_metadata m JOIN epr_alt e ON e.code = m.indicator_code
     WHERE m.status = 'active' AND NOT EXISTS (SELECT 1 FROM indicators i WHERE i.indicator_code = m.indicator_code);
    IF n <> 3 THEN RAISE EXCEPTION 'C: erwartet 3 aktive EPR-Codes ohne Werte, gefunden %', n; END IF;
    -- D
    SELECT count(*) INTO n FROM relational_table_metadata r JOIN rtm_neu x USING (table_name);
    IF n <> 0 THEN RAISE EXCEPTION 'D: % der neuen Tabellen stehen schon in relational_table_metadata', n; END IF;
    SELECT count(*) INTO n FROM rtm_neu x
     WHERE NOT EXISTS (SELECT 1 FROM pg_stat_user_tables t WHERE t.schemaname = x.schema_name AND t.relname = x.table_name);
    IF n <> 0 THEN RAISE EXCEPTION 'D: % Tabellen gibt es in der DB nicht', n; END IF;
    SELECT count(*) INTO n FROM rtm_neu x WHERE NOT EXISTS (SELECT 1 FROM sources s WHERE s.short_code = x.short_code);
    IF n <> 0 THEN RAISE EXCEPTION 'D: % short_codes ohne Quelle (neue Tabellen)', n; END IF;
    SELECT count(*) INTO n FROM relational_table_metadata r JOIN rtm_quelle q USING (table_name)
     WHERE r.schema_name = 'politics' AND r.source_id IS NULL;
    IF n <> 9 THEN RAISE EXCEPTION 'D: erwartet 9 politics-Tabellen ohne source_id, gefunden %', n; END IF;
    SELECT count(*) INTO n FROM rtm_quelle q WHERE NOT EXISTS (SELECT 1 FROM sources s WHERE s.short_code = q.short_code);
    IF n <> 0 THEN RAISE EXCEPTION 'D: % short_codes ohne Quelle (politics)', n; END IF;
    RAISE NOTICE 'Kontrolle vorher: OK';
END $$;

-- A. known_issues
INSERT INTO known_issues (scope, source_id, indicator_code, title, description, decision)
SELECT 'indicator', s.id, v.code, 'Values above 100 % as supplied by the World Bank: ' || v.kurz, v.text, 'accepted'
FROM sources s, (VALUES
    ('WB:TX.VAL.FUEL.ZS.UN', 'Laos 1962–1973, Qatar 1972',
     'The World Bank API (download 29.11.2026, lastupdated 11.11.2026) supplies 12 values above 100 % of merchandise exports: Laos 1962–1967 and 1969–1973 (208.7 to 722.8) and Qatar 1972 (193.0). The share cannot exceed 100 % by definition; the values are kept unchanged as delivered. Exclude them from analyses. Check: data/raw/wb/2026-11-29/TX.VAL.FUEL.ZS.UN.json (readiness R1.4).'),
    ('WB:BX.GSR.TRVL.ZS', 'Albania 1997–1998',
     'The World Bank API (download 29.11.2026, lastupdated 11.11.2026) supplies 2 values above 100 % of service exports: Albania 1997 (319.6) and 1998 (147.8). The share cannot exceed 100 % by definition; the values are kept unchanged as delivered. Exclude them from analyses. Check: data/raw/wb/2026-11-29/BX.GSR.TRVL.ZS.json (readiness R1.4).')
) AS v(code, kurz, text)
WHERE s.short_code = 'WB';

UPDATE known_issues k
SET title = format('Negative Anteile (%s Werte, %s Länder, min %s), so von der Weltbank geliefert, in der Definition nicht erklärt. Für Analysen markieren oder ausschließen',
                   z.werte, z.laender, replace(replace(to_char(z.minw, 'FM990.00'), '.', ','), '-', '−'))
FROM (SELECT count(*) AS werte, count(DISTINCT iso_numeric) AS laender, round(min(value)::numeric, 2) AS minw
      FROM indicators WHERE indicator_code = 'WB:EG.ELC.RNWX.ZS' AND value < 0) z
WHERE k.id = 5 AND k.title LIKE 'Negative Anteile (268 Werte, 56 Länder%';

-- B. PWT-Einheiten
UPDATE indicator_metadata m SET unit = p.unit_neu
FROM pwt_neu p
WHERE m.indicator_code = p.code AND m.status = 'active' AND coalesce(trim(m.unit), '') = '';

-- C. EPR auf deprecated
UPDATE indicator_metadata m SET status = 'deprecated'
FROM epr_alt e
WHERE m.indicator_code = e.code AND m.status = 'active'
  AND NOT EXISTS (SELECT 1 FROM indicators i WHERE i.indicator_code = m.indicator_code);

-- D. relational_table_metadata
INSERT INTO relational_table_metadata (table_name, schema_name, description, source_id, loader_script, status)
SELECT x.table_name, x.schema_name, x.description, s.id, x.loader, x.status
FROM rtm_neu x JOIN sources s ON s.short_code = x.short_code;

UPDATE relational_table_metadata r SET source_id = s.id
FROM rtm_quelle q JOIN sources s ON s.short_code = q.short_code
WHERE r.table_name = q.table_name AND r.schema_name = 'politics' AND r.source_id IS NULL;

-- Kontrolle nachher
DO $$
DECLARE n integer; t text;
BEGIN
    SELECT count(*) INTO n FROM known_issues WHERE title LIKE 'Values above 100%';
    IF n <> 2 THEN RAISE EXCEPTION 'A nachher: erwartet 2 neue known_issues, gefunden %', n; END IF;
    SELECT title INTO t FROM known_issues WHERE id = 5;
    IF t LIKE 'Negative Anteile (268 Werte%' THEN RAISE EXCEPTION 'A nachher: Titel 5 unverändert'; END IF;
    RAISE NOTICE 'A nachher, Titel 5: %', t;
    SELECT count(*) INTO n FROM indicator_metadata m JOIN pwt_neu p ON p.code = m.indicator_code AND m.unit = p.unit_neu;
    IF n <> 8 THEN RAISE EXCEPTION 'B nachher: erwartet 8 PWT-Einheiten, gefunden %', n; END IF;
    SELECT count(*) INTO n FROM indicator_metadata m JOIN epr_alt e ON e.code = m.indicator_code WHERE m.status = 'deprecated';
    IF n <> 3 THEN RAISE EXCEPTION 'C nachher: erwartet 3 EPR deprecated, gefunden %', n; END IF;
    SELECT count(*) INTO n FROM pg_stat_user_tables t
     WHERE t.schemaname NOT IN ('public') AND t.schemaname NOT LIKE 'pg_temp%'  -- eigene TEMP-Tabellen dieser Datei
       AND NOT EXISTS (SELECT 1 FROM relational_table_metadata r WHERE r.schema_name = t.schemaname AND r.table_name = t.relname);
    IF n <> 0 THEN RAISE EXCEPTION 'D nachher (R2.5): % Tabellen ohne Eintrag', n; END IF;
    SELECT count(*) INTO n FROM relational_table_metadata WHERE source_id IS NULL;
    IF n <> 0 THEN RAISE EXCEPTION 'D nachher (R2.6): % Einträge ohne source_id', n; END IF;
    SELECT count(*) INTO n FROM relational_table_metadata;
    RAISE NOTICE 'Kontrolle nachher: OK (relational_table_metadata: % Einträge, erwartet 18)', n;
END $$;

\if :{?ausfuehren}
COMMIT;
\echo 'COMMIT ausgeführt.'
\else
ROLLBACK;
\echo 'Probelauf: ROLLBACK. Zum Ausführen: -v ausfuehren=1'
\endif

-- Unabhängige Abfrage danach (Shell):
--   psql -d country_intelligence -X -P pager=off -c "SELECT id, indicator_code, decision, left(title, 90) FROM known_issues WHERE id = 5 OR title LIKE 'Values above 100%' ORDER BY id;" -c "SELECT indicator_code, status, unit FROM indicator_metadata WHERE indicator_code IN ('PWT:csh_c','PWT:csh_g','PWT:csh_i','PWT:csh_m','PWT:csh_x','PWT:labsh','PWT:delta','PWT:irr') OR indicator_code LIKE 'EPR:%' ORDER BY 1;" -c "SELECT r.schema_name, r.table_name, s.short_code, r.status FROM relational_table_metadata r LEFT JOIN sources s ON s.id = r.source_id ORDER BY 1, 2;"
