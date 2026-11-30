-- =====================================================================
-- ENTWURF (Claude, 30.11.2026) – CI-81 / CI-65: relational_table_metadata vervollständigen
-- Ohne -v ausfuehren=1 endet die Datei mit ROLLBACK (Probelauf). Aufruf: docs/BEFEHLE.md §2 und §3.
-- Grundlage: reports/2026-11-30_ci81_rtm_stand.txt (Abfrage sql/queries/2026-11-30_ci81_rtm_stand.sql,
--            als ci_agent_readonly), Jahresspannen per db_lesen.sh am 30.11., sql/schema.sql (DDL, UNIQUE),
--            Loader in src/ci/loader/ (welche Tabelle schreibt welches Skript).
-- Was die Datei tut (jede Änderung an den Altwert gebunden, nur leere Felder werden gefüllt):
--   A. grain (CI-65): für alle 18 Einträge. Grundlage ist der UNIQUE-Schlüssel der Tabelle; bei den
--      vier UCDP-Tabellen ohne UNIQUE am 30.11. geprüft (conflict_id, year eindeutig, 0 Dubletten).
--   B. join_keys (CI-65): für alle 18. UCDP-Tabellen führen country_iso als Alpha-3 (113 bzw. 126 von
--      113 bzw. 126 Werten in countries.iso_code_3), alle übrigen iso_numeric bzw. *_iso als Zifferncode.
--   C. loader_script: für die 8 politics-Tabellen mit Loader im Repo. coups bleibt leer (CI-180:
--      coups.py ist eine Kopie von ddr.py), species_occurrences bleibt leer (GBIF-Loader entfernt 29.11.).
--   D. description: die 9 politics-Texte auf Englisch (Regel 10.11.: Texte englisch, ein Satz, ≤ 200
--      Zeichen); dabei zwei falsche Zeiträume korrigiert (nonstate 1946 → 1989, coups 1945–2026 → 1946–2021,
--      laut Daten am 30.11.).
-- Nicht hier: data_type, domain, category, dimension der 9 neuen Einträge (Taxonomie, nicht v1.0,
--             Entscheidung 24.11.), metadata_reviewed_at (setzt Julian bei der Freigabe), coups-Loader (CI-180).
-- =====================================================================
\set ON_ERROR_STOP on
BEGIN;

CREATE TEMP TABLE rtm_neu (schema_name text, table_name text PRIMARY KEY, grain text NOT NULL,
                           join_keys text NOT NULL, loader text) ON COMMIT DROP;
INSERT INTO rtm_neu VALUES
    ('politics', 'conflicts_state', 'Conflict-year (conflict_id, year); one location per row, the first listed by UCDP',
     'country_iso = countries.iso_code_3, year', 'src/ci/loader/ucdp/konflikte.py'),
    ('politics', 'conflicts_state_actors', 'Actor per conflict-year (conflict_id, year, actor_name, actor_role)',
     'conflict_id, year = conflicts_state (no country column)', 'src/ci/loader/ucdp/konflikte.py'),
    ('politics', 'conflicts_nonstate', 'Conflict-year (conflict_id, year); one location per row, the first listed by UCDP',
     'country_iso = countries.iso_code_3, year', 'src/ci/loader/ucdp/konflikte.py'),
    ('politics', 'conflicts_onesided', 'Actor-year of one-sided violence (conflict_id, year)',
     'country_iso = countries.iso_code_3, year', 'src/ci/loader/ucdp/onesided.py'),
    ('politics', 'conflict_context', 'Country-year (country_iso, year)',
     'country_iso = countries.iso_code_3, year', 'src/ci/loader/ucdp/ged_kontext.py'),
    ('politics', 'marpor_elections', 'Party per election (party_id, election_date)',
     'iso_numeric, election_year; party_id = political_parties', 'src/ci/loader/marpor.py'),
    ('politics', 'political_parties', 'Party (party_id)',
     'iso_numeric; party_id = marpor_elections', 'src/ci/loader/marpor.py'),
    ('politics', 'constitutional_events', 'Constitutional event per country-year (iso_numeric, year, evnt_id)',
     'iso_numeric, year', 'src/ci/loader/ccp.py'),
    ('politics', 'coups', 'Coup event per country-year and type (iso_numeric, year, coup_type)',
     'iso_numeric, year', NULL),
    ('trade', 'trade_products', 'Reporter-year-flow-product (iso_numeric, year, flow_code, hs4_code)',
     'iso_numeric, year', NULL),
    ('trade', 'trade_partners', 'Reporter-year-flow-partner (iso_numeric, year, flow_code, partner_code)',
     'iso_numeric, year; partner_iso = countries.iso_code_3 (not every partner is a country)', NULL),
    ('international', 'diplomatic_relations', 'Directed country pair-year (source_iso, target_iso, year)',
     'source_iso, target_iso = countries.iso_numeric, year', NULL),
    ('international', 'diplomatic_representation', 'Directed country pair-year (sending_iso, destination_iso, year)',
     'sending_iso, destination_iso = countries.iso_numeric, year', NULL),
    ('international', 'colonial_history', 'Colony-colonizer pair (colony_iso, colonizer)',
     'colony_iso = countries.iso_numeric; no year column, period in col_start_max and col_end_max', NULL),
    ('history', 'ethnic_groups', 'Ethnic group per country and period (gw_id, group_id, year_from, iso_numeric)',
     'iso_numeric; years as range year_from to year_to', NULL),
    ('culture', 'country_facts', 'Country (iso_numeric)', 'iso_numeric', NULL),
    ('culture', 'national_dishes', 'Country (iso_numeric)', 'iso_numeric', NULL),
    ('biodiversity', 'species_occurrences', 'Country-year-species (iso_numeric, year, scientific_name)',
     'iso_numeric, year', NULL);

CREATE TEMP TABLE rtm_text (table_name text PRIMARY KEY, alt text NOT NULL, neu text NOT NULL) ON COMMIT DROP;
INSERT INTO rtm_text VALUES
    ('conflicts_state',
     'Staatsbasierte bewaffnete Konflikte, Conflict-Year-Ebene, 1946-2025 (UCDP/PRIO)',
     'State-based armed conflicts per conflict-year, 1946–2025, from the UCDP/PRIO Armed Conflict Dataset.'),
    ('conflicts_state_actors',
     'Einzelne Konfliktparteien (aufgesplittet aus side_b), 1946-2025 (UCDP/PRIO)',
     'Individual parties to state-based conflicts per conflict-year (split from side_b), 1946–2025, from UCDP/PRIO.'),
    ('conflicts_nonstate',
     'Nicht-staatliche bewaffnete Konflikte (Gruppe vs. Gruppe), 1946-2025 (UCDP)',
     'Armed conflicts between organised non-state groups per conflict-year, 1989–2025, from the UCDP Non-State Conflict Dataset.'),
    ('conflicts_onesided',
     'Gezielte Gewalt gegen Zivilisten durch Staat oder bewaffnete Gruppe, 1989-2025 (UCDP One-Sided Violence)',
     'Deliberate violence against civilians by a government or an organised group per actor-year, 1989–2025, from UCDP One-Sided Violence.'),
    ('conflict_context',
     'Kontext-Schlagzeile des schwersten Gewaltereignisses pro Land-Jahr, aus UCDP GED Rohdaten (Nachrichtenquellen-Metadaten)',
     'Headline and location of the deadliest violent event per country-year, 1989–2025, from the source fields of UCDP GED.'),
    ('constitutional_events',
     'Verfassungsereignisse: neu, Amendment, Suspendierung, Wiedereinsetzung, 1789-heute (CCP)',
     'Constitutional events (new constitution, amendment, suspension, reinstatement) per country-year, 1789–2025, from the Comparative Constitutions Project.'),
    ('coups',
     'Putsche, Putschversuche und erzwungene Rücktritte, 1945-2026 (Cline Center)',
     'Coups, attempted coups and forced resignations per country-year, 1946–2021, from the Cline Center Coup d''État Project.'),
    ('marpor_elections',
     'Wahlergebnisse und Parteimanifest-Kodierung pro Wahl (Manifesto Project)',
     'Election results and coded party manifestos per party and election, 1920–2025, from the Manifesto Project.'),
    ('political_parties',
     'Partei-Stammdaten: Name, Familie, Bestehenszeitraum (Manifesto Project)',
     'Basic data per party (name, party family, years active) from the Manifesto Project.');

-- Kontrolle vorher
DO $$
DECLARE n integer;
BEGIN
    SELECT count(*) INTO n FROM relational_table_metadata;
    IF n <> 18 THEN RAISE EXCEPTION 'vorher: erwartet 18 Einträge, gefunden %', n; END IF;
    SELECT count(*) INTO n FROM rtm_neu x JOIN relational_table_metadata r
        ON r.table_name = x.table_name AND r.schema_name = x.schema_name;
    IF n <> 18 THEN RAISE EXCEPTION 'vorher: % von 18 Tabellen mit passendem Schema gefunden', n; END IF;
    SELECT count(*) INTO n FROM relational_table_metadata
     WHERE coalesce(trim(grain), '') <> '' OR coalesce(trim(join_keys), '') <> '';
    IF n <> 0 THEN RAISE EXCEPTION 'A/B vorher: % Einträge haben schon grain oder join_keys – schon gelaufen?', n; END IF;
    SELECT count(*) INTO n FROM rtm_neu x JOIN relational_table_metadata r USING (table_name)
     WHERE x.loader IS NOT NULL AND coalesce(trim(r.loader_script), '') = '';
    IF n <> 8 THEN RAISE EXCEPTION 'C vorher: erwartet 8 Tabellen ohne loader_script, gefunden %', n; END IF;
    SELECT count(*) INTO n FROM rtm_text t JOIN relational_table_metadata r USING (table_name)
     WHERE r.schema_name = 'politics' AND r.description = t.alt;
    IF n <> 9 THEN RAISE EXCEPTION 'D vorher: erwartet 9 deutsche Beschreibungen wie gesehen, gefunden %', n; END IF;
    SELECT count(*) INTO n FROM rtm_text WHERE length(neu) > 200;
    IF n <> 0 THEN RAISE EXCEPTION 'D vorher: % neue Beschreibungen über 200 Zeichen', n; END IF;
    SELECT count(*) INTO n FROM rtm_neu WHERE length(grain) > 200 OR length(join_keys) > 200;
    IF n <> 0 THEN RAISE EXCEPTION 'A/B vorher: % Werte über 200 Zeichen (varchar 200)', n; END IF;
    RAISE NOTICE 'Kontrolle vorher: OK';
END $$;

-- A + B. grain und join_keys
UPDATE relational_table_metadata r SET grain = x.grain, join_keys = x.join_keys
FROM rtm_neu x
WHERE r.table_name = x.table_name AND r.schema_name = x.schema_name
  AND coalesce(trim(r.grain), '') = '' AND coalesce(trim(r.join_keys), '') = '';

-- C. loader_script
UPDATE relational_table_metadata r SET loader_script = x.loader
FROM rtm_neu x
WHERE r.table_name = x.table_name AND r.schema_name = x.schema_name
  AND x.loader IS NOT NULL AND coalesce(trim(r.loader_script), '') = '';

-- D. description
UPDATE relational_table_metadata r SET description = t.neu
FROM rtm_text t
WHERE r.table_name = t.table_name AND r.schema_name = 'politics' AND r.description = t.alt;

-- Kontrolle nachher
DO $$
DECLARE n integer;
BEGIN
    SELECT count(*) INTO n FROM relational_table_metadata
     WHERE coalesce(trim(grain), '') = '' OR coalesce(trim(join_keys), '') = '';
    IF n <> 0 THEN RAISE EXCEPTION 'A/B nachher: % Einträge ohne grain oder join_keys', n; END IF;
    SELECT count(*) INTO n FROM relational_table_metadata WHERE coalesce(trim(loader_script), '') = '';
    IF n <> 2 THEN RAISE EXCEPTION 'C nachher: erwartet 2 ohne loader_script (coups, species_occurrences), gefunden %', n; END IF;
    SELECT count(*) INTO n FROM relational_table_metadata r JOIN rtm_text t USING (table_name) WHERE r.description = t.neu;
    IF n <> 9 THEN RAISE EXCEPTION 'D nachher: erwartet 9 englische Beschreibungen, gefunden %', n; END IF;
    SELECT count(*) INTO n FROM relational_table_metadata WHERE source_id IS NULL;
    IF n <> 0 THEN RAISE EXCEPTION 'nachher: % ohne source_id (R2.6)', n; END IF;
    RAISE NOTICE 'Kontrolle nachher: OK';
END $$;

\if :{?ausfuehren}
COMMIT;
\echo 'COMMIT ausgeführt.'
\else
ROLLBACK;
\echo 'Probelauf: ROLLBACK. Zum Ausführen: -v ausfuehren=1'
\endif

-- Unabhängige Abfrage danach (Shell):
--   scripts/db_lesen.sh "SELECT schema_name, table_name, grain, join_keys, loader_script, left(description, 70) AS description FROM relational_table_metadata ORDER BY 1, 2;"
