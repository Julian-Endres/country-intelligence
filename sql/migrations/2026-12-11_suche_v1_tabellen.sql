-- =====================================================================
-- Suchstruktur V1: Begriffsebene, Themen und Regionen als Tabellen (Claude, 11.12.2026). Am 11.12. von Julian ausgeführt (COMMIT).
-- Grund: Entscheidung 03.12. (Begriffsebene, Pilot als CSV, nach Abnahme Tabellen per Migration) und Julian 11.12.:
--   Wahrheit liegt danach in der DB; ungeprüfte Hintergrund-Paare und Gruppenlisten mit checked = false, nur Julian setzt true;
--   Leitfaden-Hinweise bleiben deutsch (Spalten _de). Schema-Vorschlag: reports/suche/ENTWURF_2026-12-11_schema_suche_v1.md
-- Inhalt: 10 neue Tabellen search_*, Daten per \copy aus sql/daten/2026-12-11_suche_v1/ (eingefroren mit
--   reports/suche/pilot/2026-12-11_einfrieren_v1.py). Ändert keine bestehende Tabelle, löscht nichts.
-- Vorbedingung: keine Tabelle search_* existiert (sonst Abbruch, nichts wird ersetzt).
-- Kontrollzahlen: Zeilen je Tabelle = Zeilen je Datei (Abbruch bei Abweichung), siehe Ende.
-- Ohne -v ausfuehren=1 endet die Datei mit ROLLBACK (Probelauf). Aufruf aus dem Repo-Stamm: docs/BEFEHLE.md §2 und §3.
-- Die Dateipfade stehen fest in den \copy-Zeilen (\copy setzt keine psql-Variablen ein, Probelauf 11.12.), Start deshalb im Repo-Stamm.
-- Unabhängige Kontrolle nach dem COMMIT (lesend, scripts/db_lesen.sh):
--   SELECT 'concepts', count(*) FROM search_concepts UNION ALL SELECT 'terms', count(*) FROM search_terms
--   UNION ALL SELECT 'concept_indicators', count(*) FROM search_concept_indicators UNION ALL SELECT 'regions', count(*) FROM search_regions
--   UNION ALL SELECT 'links_checked', count(*) FILTER (WHERE checked) FROM search_concept_links;
--   erwartet 139 / 1197 / 806 / 370 / 0 (Stand Einfrieren 11.12.)
-- =====================================================================
\set ON_ERROR_STOP on
BEGIN;

DO $$
DECLARE vorhanden text;
BEGIN
    SELECT string_agg(tablename, ', ') INTO vorhanden FROM pg_tables WHERE schemaname = 'public' AND tablename LIKE 'search\_%';
    IF vorhanden IS NOT NULL THEN
        RAISE EXCEPTION 'Vorher: Tabellen existieren schon (%) – schon gelaufen? Abbruch', vorhanden;
    END IF;
END $$;

-- ---- Konzepte und Begriffe -------------------------------------------
CREATE TABLE search_concepts (
    concept_id        text PRIMARY KEY CHECK (concept_id ~ '^K_[A-Z0-9_]+$'),
    label_de          text NOT NULL,
    label_en          text NOT NULL,
    description_de    text,
    parent_concept_id text REFERENCES search_concepts (concept_id) DEFERRABLE INITIALLY DEFERRED
);

CREATE TABLE search_terms (
    concept_id text NOT NULL REFERENCES search_concepts (concept_id),
    term       text NOT NULL CHECK (term <> ''),
    lang       text NOT NULL CHECK (lang IN ('de', 'en')),
    kind       text NOT NULL CHECK (kind IN ('alltag', 'fach', 'abk'))
);
CREATE UNIQUE INDEX search_terms_eindeutig ON search_terms (concept_id, lower(term), lang);
CREATE INDEX search_terms_lower ON search_terms (lower(term));

CREATE TABLE search_concept_indicators (
    concept_id        text NOT NULL REFERENCES search_concepts (concept_id),
    indicator_code    text NOT NULL REFERENCES indicator_metadata (indicator_code),
    role              text NOT NULL CHECK (role IN ('haupt', 'variante', 'teil', 'verwandt', 'nicht_gleich')),
    measure_type      text NOT NULL CHECK (measure_type IN ('anteil', 'index', 'absolut', 'pro_kopf', 'veraenderung')),
    when_to_use_de    text,
    not_to_confuse_de text,
    PRIMARY KEY (concept_id, indicator_code)
);
CREATE INDEX search_concept_indicators_code ON search_concept_indicators (indicator_code);

-- ---- Themen ----------------------------------------------------------
CREATE TABLE search_topics (
    topic_id              text PRIMARY KEY CHECK (topic_id ~ '^T_[A-Z0-9_]+$'),
    label_de              text NOT NULL,
    kind                  text NOT NULL CHECK (kind IN ('antwort', 'luecke')),
    everyday_questions_de text,   -- Alltagsfragen, getrennt durch ' | '
    limit_note_de         text
);

CREATE TABLE search_topic_concepts (
    topic_id   text NOT NULL REFERENCES search_topics (topic_id),
    position   integer NOT NULL CHECK (position > 0),
    concept_id text NOT NULL REFERENCES search_concepts (concept_id),
    PRIMARY KEY (topic_id, concept_id),
    UNIQUE (topic_id, position)
);

CREATE TABLE search_topic_indicators (
    topic_id       text NOT NULL REFERENCES search_topics (topic_id),
    indicator_code text NOT NULL REFERENCES indicator_metadata (indicator_code),
    role           text NOT NULL CHECK (role IN ('haupt', 'variante', 'teil', 'verwandt', 'nicht_gleich')),
    PRIMARY KEY (topic_id, indicator_code)
);

CREATE TABLE search_topic_tables (
    topic_id       text NOT NULL REFERENCES search_topics (topic_id),
    schema_name    text NOT NULL,
    table_name     text NOT NULL REFERENCES relational_table_metadata (table_name),
    role           text NOT NULL CHECK (role IN ('haupt', 'variante', 'teil', 'verwandt', 'nicht_gleich')),
    filter_note_de text,
    limit_note_de  text,
    PRIMARY KEY (topic_id, schema_name, table_name)
);

-- ---- Regionen (Länder-Aliase, Gruppen, mehrdeutige Namen) -----------
CREATE TABLE search_regions (
    alias       text PRIMARY KEY,
    kind        text NOT NULL CHECK (kind IN ('land', 'gruppe', 'mehrdeutig')),
    meaning     text NOT NULL,
    as_of       text,
    source_note text NOT NULL,
    checked     boolean NOT NULL   -- nur Julian setzt true (11.12.)
);
CREATE UNIQUE INDEX search_regions_lower ON search_regions (lower(alias));

CREATE TABLE search_region_members (
    alias      text NOT NULL REFERENCES search_regions (alias),
    iso_code_3 char(3) NOT NULL REFERENCES countries (iso_code_3),
    PRIMARY KEY (alias, iso_code_3)
);

-- ---- Mögliche Hintergründe (Warum-Fragen, Regel S11) -----------------
CREATE TABLE search_concept_links (
    concept_id        text NOT NULL REFERENCES search_concepts (concept_id),
    linked_concept_id text NOT NULL REFERENCES search_concepts (concept_id),
    kind              text NOT NULL CHECK (kind IN ('ursache')),
    reason_de         text NOT NULL,
    origin            text NOT NULL,
    checked           boolean NOT NULL,   -- nur Julian setzt true; die Suche zeigt nur geprüfte Paare (11.12.)
    PRIMARY KEY (concept_id, linked_concept_id),
    CHECK (concept_id <> linked_concept_id)
);

-- ---- Daten laden (Reihenfolge wegen Fremdschlüsseln) -----------------
\copy search_concepts FROM 'sql/daten/2026-12-11_suche_v1/search_concepts.csv' WITH (FORMAT csv, HEADER match, NULL '')
\copy search_terms FROM 'sql/daten/2026-12-11_suche_v1/search_terms.csv' WITH (FORMAT csv, HEADER match)
\copy search_concept_indicators FROM 'sql/daten/2026-12-11_suche_v1/search_concept_indicators.csv' WITH (FORMAT csv, HEADER match, NULL '')
\copy search_topics FROM 'sql/daten/2026-12-11_suche_v1/search_topics.csv' WITH (FORMAT csv, HEADER match, NULL '')
\copy search_topic_concepts FROM 'sql/daten/2026-12-11_suche_v1/search_topic_concepts.csv' WITH (FORMAT csv, HEADER match)
\copy search_topic_indicators FROM 'sql/daten/2026-12-11_suche_v1/search_topic_indicators.csv' WITH (FORMAT csv, HEADER match)
\copy search_topic_tables FROM 'sql/daten/2026-12-11_suche_v1/search_topic_tables.csv' WITH (FORMAT csv, HEADER match, NULL '')
\copy search_regions FROM 'sql/daten/2026-12-11_suche_v1/search_regions.csv' WITH (FORMAT csv, HEADER match, NULL '')
\copy search_region_members FROM 'sql/daten/2026-12-11_suche_v1/search_region_members.csv' WITH (FORMAT csv, HEADER match)
\copy search_concept_links FROM 'sql/daten/2026-12-11_suche_v1/search_concept_links.csv' WITH (FORMAT csv, HEADER match)

-- ---- Prüfungen nach dem Laden ----------------------------------------
DO $$
DECLARE n bigint; falsch text;
BEGIN
    -- Kontrollzahlen = Zeilen der eingefrorenen Dateien (Ausgabe von 2026-12-11_einfrieren_v1.py)
    FOR falsch IN
        SELECT format('%s: %s statt %s', t, ist, soll) FROM (VALUES
            ('search_concepts', (SELECT count(*) FROM search_concepts), 139),
            ('search_terms', (SELECT count(*) FROM search_terms), 1197),
            ('search_concept_indicators', (SELECT count(*) FROM search_concept_indicators), 806),
            ('search_topics', (SELECT count(*) FROM search_topics), 23),
            ('search_topic_concepts', (SELECT count(*) FROM search_topic_concepts), 56),
            ('search_topic_indicators', (SELECT count(*) FROM search_topic_indicators), 47),
            ('search_topic_tables', (SELECT count(*) FROM search_topic_tables), 14),
            ('search_regions', (SELECT count(*) FROM search_regions), 370),
            ('search_region_members', (SELECT count(*) FROM search_region_members), 1482),
            ('search_concept_links', (SELECT count(*) FROM search_concept_links), 55)
        ) v(t, ist, soll) WHERE ist <> soll
    LOOP
        RAISE EXCEPTION 'Nachher: Zeilenzahl falsch – %', falsch;
    END LOOP;
    -- Schema der relationalen Tabellen passt zum Namen
    SELECT count(*) INTO n FROM search_topic_tables s JOIN relational_table_metadata r USING (table_name) WHERE r.schema_name <> s.schema_name;
    IF n > 0 THEN RAISE EXCEPTION 'Nachher: % Themen-Tabellen mit falschem Schema', n; END IF;
    -- Jede Gruppe und jeder mehrdeutige Name hat Mitglieder, jedes Land genau eines
    SELECT count(*) INTO n FROM search_regions g WHERE NOT EXISTS (SELECT 1 FROM search_region_members m WHERE m.alias = g.alias);
    IF n > 0 THEN RAISE EXCEPTION 'Nachher: % Regionen ohne Mitglieder', n; END IF;
    SELECT count(*) INTO n FROM search_regions g WHERE g.kind = 'land' AND (SELECT count(*) FROM search_region_members m WHERE m.alias = g.alias) <> 1;
    IF n > 0 THEN RAISE EXCEPTION 'Nachher: % Länder-Aliase nicht mit genau einem Land', n; END IF;
    -- Codes der Begriffsebene sind aktiv
    SELECT count(*) INTO n FROM search_concept_indicators s JOIN indicator_metadata m USING (indicator_code) WHERE m.status <> 'active';
    IF n > 0 THEN RAISE EXCEPTION 'Nachher: % Codes der Begriffsebene nicht aktiv', n; END IF;
END $$;

COMMENT ON TABLE search_concepts IS 'Search layer V1 (2026-12-11): everyday concepts linking indicators across sources. Truth for the search; changes only by migration.';
COMMENT ON TABLE search_terms IS 'Everyday and technical words per concept (de/en). A word for one code belongs into indicator_metadata.keywords instead.';
COMMENT ON TABLE search_concept_indicators IS 'Indicator per concept with role (haupt, variante, teil, verwandt, nicht_gleich) and measure type. Subgroups (sex, age) are always teil (rule R4).';
COMMENT ON TABLE search_topics IS 'Topics for broader questions, answered by 3-5 concepts (rule S3/S8).';
COMMENT ON TABLE search_topic_concepts IS 'Concepts per topic in display order.';
COMMENT ON TABLE search_topic_indicators IS 'Extra indicators per topic.';
COMMENT ON TABLE search_topic_tables IS 'Relational tables per topic with filter note.';
COMMENT ON TABLE search_regions IS 'Country aliases (German names), country groups and ambiguous names (rule S12). checked = true only by Julian.';
COMMENT ON TABLE search_region_members IS 'ISO3 members per region alias.';
COMMENT ON TABLE search_concept_links IS 'Possible background causes for why-questions (rule S11). Hypotheses, shown only when checked = true (set only by Julian).';

GRANT SELECT ON search_concepts, search_terms, search_concept_indicators, search_topics, search_topic_concepts,
    search_topic_indicators, search_topic_tables, search_regions, search_region_members, search_concept_links TO ci_agent_readonly;

SELECT 'search_concepts' AS tabelle, count(*) AS zeilen FROM search_concepts
UNION ALL SELECT 'search_terms', count(*) FROM search_terms
UNION ALL SELECT 'search_concept_indicators', count(*) FROM search_concept_indicators
UNION ALL SELECT 'search_topics', count(*) FROM search_topics
UNION ALL SELECT 'search_topic_concepts', count(*) FROM search_topic_concepts
UNION ALL SELECT 'search_topic_indicators', count(*) FROM search_topic_indicators
UNION ALL SELECT 'search_topic_tables', count(*) FROM search_topic_tables
UNION ALL SELECT 'search_regions', count(*) FROM search_regions
UNION ALL SELECT 'search_region_members', count(*) FROM search_region_members
UNION ALL SELECT 'search_concept_links (checked)', count(*) FILTER (WHERE checked) FROM search_concept_links;

\if :{?ausfuehren}
  COMMIT;
  \echo 'COMMIT ausgeführt'
\else
  ROLLBACK;
  \echo 'ROLLBACK (Probelauf). Mit -v ausfuehren=1 ausführen.'
\endif
