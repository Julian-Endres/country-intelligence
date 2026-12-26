-- =====================================================================
-- ENTWURF (Claude, 22.12.2026) – UCDP: alle Länder eines Konflikts speichern (Pilot, nur conflicts_state)
-- NICHT ausgeführt. Julian prüft und führt aus, frühestens nach dem 28.12.
--
-- LESEKARTE
-- Problem:  politics.conflicts_state hat je Konflikt und Jahr nur EIN Land. Bei mehreren nimmt der Loader das erste aus der Liste,
--           und die Liste ist nach GW-Nummer sortiert (159 von 159 Fällen). Es gewinnt also die kleinste Nummer, nicht das wichtigste
--           Land: Russland/Ukraine 2022–2025 steht nur bei Russland, Irak 2003 nur bei den USA. 174 Zuordnungen fehlen.
-- Lösung:   neue Tabelle politics.conflict_locations mit einer Zeile je Konflikt, Jahr und Land. conflicts_state bleibt, wie es ist.
-- BEDEUTUNG (UCDP/PRIO-Codebuch 26.1, Variable location): Land, dessen Regierung Hauptpartei im Streit ist. Das ist NICHT unbedingt
--           der Ort der Kämpfe. Für „Gewalt auf dem Gebiet eines Landes“ weiter UCDP:ged_* nehmen.
-- Quelle:   data/raw/ucdp/26.1/UcdpPrioConflict_v26_1.csv (UCDP, CC BY 4.0). psql muss aus der Repo-Wurzel starten (\copy).
-- Kontrollzahlen: 2.816 Konfliktjahre, 2.990 Orte (2.816 + 174); 2.799 Zeilen aus conflicts_state finden ihr Land wieder;
--           Ukraine 2022–2025 je eine Zeile mehr. Drei Einheiten ohne heutiges Land bleiben sichtbar (iso_numeric leer):
--           Südjemen (680), Hyderabad (751), Südvietnam (817). Andere ohne Land führen zum Abbruch.
-- Legt an: 1 Tabelle, 1 Zeile in relational_table_metadata (Status experimental, bis der Pilot abgenommen ist). Ändert 1 Beschreibung.
--           Ändert keine Werte, löscht nichts. Rückweg: DROP TABLE politics.conflict_locations und die Metadaten-Zeile.
-- Danach (nach Abnahme): conflicts_nonstate und conflicts_onesided mit conflict_type 'nonstate' und 'onesided'. Dort meint
--           location laut Codebuch die Länder, in denen gekämpft bzw. Gewalt verübt wurde (schon ein Todesfall genügt).
-- Loader:   src/ci/loader/ucdp/konflikte.py ist gesperrt (CI-172). Beim Neubau im Januar füllt er diese Tabelle mit.
-- Ohne -v ausfuehren=1 endet die Datei mit ROLLBACK (Probelauf). Aufruf und Backup: docs/BEFEHLE.md §2 und §3.
-- =====================================================================
\set ON_ERROR_STOP on
BEGIN;

DO $$
DECLARE n integer;
BEGIN
    IF to_regclass('politics.conflict_locations') IS NOT NULL THEN RAISE EXCEPTION 'Vorher: politics.conflict_locations gibt es schon – Abbruch'; END IF;
    SELECT count(*) INTO n FROM sources WHERE id = 141 AND short_code = 'UCDP';
    IF n <> 1 THEN RAISE EXCEPTION 'Vorher: sources 141 ist nicht UCDP – Abbruch'; END IF;
    SELECT count(*) INTO n FROM politics.conflicts_state;
    IF n <> 2799 THEN RAISE EXCEPTION 'Vorher: conflicts_state % Zeilen statt 2799 – Abbruch', n; END IF;
    SELECT count(*) INTO n FROM relational_table_metadata WHERE table_name = 'conflicts_state' AND grain LIKE '%the first listed by UCDP';
    IF n <> 1 THEN RAISE EXCEPTION 'Vorher: Metadaten zu conflicts_state anders als erwartet – Abbruch'; END IF;
    RAISE NOTICE 'Kontrolle vorher ok: conflicts_state 2799 Zeilen';
END $$;

-- 1. Rohdatei einlesen (28 Spalten wie in der Datei, alles als Text)
CREATE TEMP TABLE roh (
    conflict_id text, location text, side_a text, side_a_id text, side_a_2nd text, side_b text, side_b_id text, side_b_2nd text,
    incompatibility text, territory_name text, year text, intensity_level text, cumulative_intensity text, type_of_conflict text,
    start_date text, start_prec text, start_date2 text, start_prec2 text, ep_end text, ep_end_date text, ep_end_prec text,
    gwno_a text, gwno_a_2nd text, gwno_b text, gwno_b_2nd text, gwno_loc text, region text, version text
) ON COMMIT DROP;
\copy roh FROM 'data/raw/ucdp/26.1/UcdpPrioConflict_v26_1.csv' WITH (FORMAT csv, HEADER match)

-- 2. Zieltabelle
CREATE TABLE politics.conflict_locations (
    conflict_type varchar(10) NOT NULL CHECK (conflict_type IN ('state', 'nonstate', 'onesided')),
    conflict_id   integer     NOT NULL,
    year          smallint    NOT NULL,
    gwno_loc      integer     NOT NULL,
    iso_numeric   character(3) REFERENCES countries (iso_numeric),
    ucdp_name     text        NOT NULL,
    source_id     integer     NOT NULL REFERENCES sources (id),
    PRIMARY KEY (conflict_type, conflict_id, year, gwno_loc)
);
CREATE INDEX idx_conflict_locations_iso_year ON politics.conflict_locations (iso_numeric, year);
COMMENT ON TABLE politics.conflict_locations IS
    'UCDP: alle Länder je Konflikt und Jahr. Bedeutung hängt an conflict_type: state = Land, dessen Regierung Hauptpartei im Streit ist (nicht unbedingt Ort der Kämpfe); nonstate und onesided = Länder, in denen gekämpft oder Gewalt verübt wurde, ab einem Todesfall. Für die Verteilung der Gewalt auf Länder UCDP:ged_* nehmen.';
COMMENT ON COLUMN politics.conflict_locations.iso_numeric IS
    'Heutiges Land nach countries.gw_code. Leer = kein heutiges Land (Südjemen 680, Hyderabad 751, Südvietnam 817). Sowjetunion steht bei Russland, Nordvietnam bei Vietnam, Nordjemen bei Jemen, Jugoslawien bei Serbien.';
COMMENT ON COLUMN politics.conflict_locations.ucdp_name IS
    'Name laut UCDP. Kommt ein Land nur zusammen mit anderen vor, steht hier der Name aus countries (Namen und Codes sind in der Quelle verschieden sortiert).';

INSERT INTO politics.conflict_locations (conflict_type, conflict_id, year, gwno_loc, iso_numeric, ucdp_name, source_id)
WITH ort AS (
    SELECT r.conflict_id::integer AS conflict_id, r.year::smallint AS year, trim(g.code)::integer AS gw
    FROM roh r CROSS JOIN LATERAL unnest(string_to_array(r.gwno_loc, ',')) AS g(code)
), name AS (   -- eindeutige Namen aus Zeilen mit genau einem Land
    SELECT DISTINCT gwno_loc::integer AS gw, location FROM roh WHERE gwno_loc NOT LIKE '%,%'
)
SELECT 'state', o.conflict_id, o.year, o.gw, c.iso_numeric, coalesce(n.location, c.name), 141
FROM ort o
LEFT JOIN countries c ON c.gw_code = o.gw
LEFT JOIN name n ON n.gw = o.gw;

-- 3. Metadaten
INSERT INTO relational_table_metadata (table_name, schema_name, description, source_id, domain, category, dimension, data_type, grain, join_keys, loader_script, status)
VALUES ('conflict_locations', 'politics',
    'All countries per conflict and year from UCDP; pilot: state-based conflicts (UCDP/PRIO), 1946–2025. For state-based conflicts a location is the country whose government has a primary claim in the dispute, not necessarily the place of fighting.',
    141, 'Politics, Governance & Law', 'Security & Conflict', 'Armed Conflict', 'reference',
    'Country per conflict-year (conflict_type, conflict_id, year, gwno_loc)',
    'iso_numeric = countries.iso_numeric, year; conflict_id, year = conflicts_state',
    'sql/migrations/2026-12-22_m4_ucdp_orte_pilot.sql', 'experimental');

UPDATE relational_table_metadata
SET grain = replace(grain, 'the first listed by UCDP', 'the one with the lowest GW code; all locations: politics.conflict_locations')
WHERE table_name = 'conflicts_state';

DO $$
BEGIN
    IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'ci_agent_readonly') THEN
        GRANT SELECT ON politics.conflict_locations TO ci_agent_readonly;
    ELSE
        RAISE NOTICE 'Rolle ci_agent_readonly fehlt (nur in Test-DBs ok): kein GRANT';
    END IF;
END $$;

-- 4. Kontrolle
DO $$
DECLARE n integer; k integer; t text;
BEGIN
    SELECT count(*) INTO n FROM roh;
    IF n <> 2816 THEN RAISE EXCEPTION 'Nachher: Rohdatei % Zeilen statt 2816 – Abbruch', n; END IF;
    SELECT count(*), count(DISTINCT (conflict_id, year)) INTO n, k FROM politics.conflict_locations;
    IF n <> 2990 OR k <> 2816 THEN RAISE EXCEPTION 'Nachher: % Orte, % Konfliktjahre statt 2990/2816 – Abbruch', n, k; END IF;
    SELECT string_agg(DISTINCT gwno_loc::text, ', ') INTO t FROM politics.conflict_locations WHERE iso_numeric IS NULL AND gwno_loc NOT IN (680, 751, 817);
    IF t IS NOT NULL THEN RAISE EXCEPTION 'Nachher: GW-Codes ohne Land, die nicht erwartet sind: % – Abbruch', t; END IF;
    -- Jede Zeile aus conflicts_state muss mit demselben Land wieder auftauchen
    SELECT count(*) INTO n FROM politics.conflicts_state s
    JOIN countries c ON c.iso_code_3 = s.country_iso
    JOIN politics.conflict_locations l ON l.conflict_type = 'state' AND l.conflict_id = s.conflict_id AND l.year = s.year AND l.iso_numeric = c.iso_numeric;
    IF n <> 2799 THEN RAISE EXCEPTION 'Nachher: nur % von 2799 Zeilen aus conflicts_state wiedergefunden – Abbruch', n; END IF;
    -- Kontrollfall Ukraine: 2022 zwei Konflikte, 2023–2025 je einer (vorher 1, 0, 0, 0)
    SELECT string_agg(year || ':' || anzahl, ' ' ORDER BY year) INTO t
    FROM (SELECT year, count(*) AS anzahl FROM politics.conflict_locations WHERE iso_numeric = '804' AND year BETWEEN 2022 AND 2025 GROUP BY year) u;
    IF t IS DISTINCT FROM '2022:2 2023:1 2024:1 2025:1' THEN RAISE EXCEPTION 'Nachher: Ukraine % – Abbruch', t; END IF;
    SELECT count(*) INTO n FROM politics.conflict_locations WHERE iso_numeric IS NULL;
    SELECT count(*) INTO k FROM politics.conflicts_state;
    IF k <> 2799 THEN RAISE EXCEPTION 'Nachher: conflicts_state verändert (%) – Abbruch', k; END IF;
    RAISE NOTICE 'Kontrolle nachher ok: 2990 Orte, davon % ohne heutiges Land; 2799 von 2799 wiedergefunden; Ukraine %', n, t;
END $$;

\if :{?ausfuehren}
COMMIT;
\echo 'COMMIT ausgeführt.'
\else
ROLLBACK;
\echo 'Probelauf: ROLLBACK. Zum Ausführen: -v ausfuehren=1'
\endif

-- Unabhängige Abfrage danach (Shell, nur lesend): Länder mit den meisten neu sichtbaren Konfliktjahren
--   scripts/db_lesen.sh "SELECT c.name, count(*) AS orte, count(s.episode_id) AS bisher FROM politics.conflict_locations l JOIN countries c USING (iso_numeric) LEFT JOIN politics.conflicts_state s ON s.conflict_id = l.conflict_id AND s.year = l.year AND s.country_iso = c.iso_code_3 GROUP BY c.name HAVING count(*) > count(s.episode_id) ORDER BY count(*) - count(s.episode_id) DESC LIMIT 15;"
