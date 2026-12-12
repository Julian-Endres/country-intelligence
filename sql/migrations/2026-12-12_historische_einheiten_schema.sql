-- =====================================================================
-- ENTWURF (Claude, 12.12.2026) – Historische Staaten, Schritt 4a: Schema (G1, G2; CI-105)
-- NICHT ausgeführt. Julian prüft und führt aus. Danach: countries.py --schreiben (legt 278 und 280 an), danach Schritt 4b.
-- Ändert nur die Struktur von countries, löscht nichts, ändert keine Werte der 249 heutigen Länder.
--   countries.kind        'current' (alle 249 bisherigen) oder 'historical'
--   countries.valid_from / valid_to   erstes und letztes Jahr (QoG-Stichtag 1. Juli); NULL bei heutigen Ländern
--   iso_code_3 / iso_code_2   dürfen bei historischen Einheiten leer sein (UNIQUE bleibt, NULL zählt nicht doppelt)
--   Sicht countries_heute = nur kind='current'; Abfragen über "alle Länder" nutzen sie
-- Ohne -v ausfuehren=1 endet die Datei mit ROLLBACK (Probelauf). Aufruf: docs/BEFEHLE.md §3.
-- Test-DB aus dem echten Dump, Erfolgs- UND Abbruchfall (zweiter Lauf nach COMMIT bricht ab: Spalte existiert).
-- =====================================================================
\set ON_ERROR_STOP on
BEGIN;

DO $$
DECLARE n integer;
BEGIN
    IF EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name = 'countries' AND column_name = 'kind') THEN
        RAISE EXCEPTION 'Vorher: countries.kind existiert schon – Abbruch';
    END IF;
    SELECT count(*) INTO n FROM countries;
    PERFORM set_config('hist.vorher', n::text, true);
    RAISE NOTICE 'Kontrolle vorher: countries % Zeilen', n;
END $$;

ALTER TABLE countries
    ADD COLUMN kind       varchar(12) NOT NULL DEFAULT 'current',
    ADD COLUMN valid_from smallint,
    ADD COLUMN valid_to   smallint,
    ALTER COLUMN iso_code_3 DROP NOT NULL,
    ALTER COLUMN iso_code_2 DROP NOT NULL;

ALTER TABLE countries
    ADD CONSTRAINT chk_countries_kind CHECK (kind IN ('current', 'historical')),
    ADD CONSTRAINT chk_countries_alpha CHECK (kind = 'historical' OR (iso_code_3 IS NOT NULL AND iso_code_2 IS NOT NULL)),
    ADD CONSTRAINT chk_countries_valid CHECK (
        (kind = 'current' AND valid_from IS NULL AND valid_to IS NULL)
        OR (kind = 'historical' AND valid_from IS NOT NULL AND valid_to IS NOT NULL AND valid_from <= valid_to));

COMMENT ON COLUMN countries.kind IS 'current = heutiges Land; historical = historische Einheit (BRD, DDR …), CI-105 G1. Abfragen über alle Länder nutzen die Sicht countries_heute.';
COMMENT ON COLUMN countries.valid_from IS 'Nur historical: erstes Jahr der Einheit (QoG-Stichtag 1. Juli).';
COMMENT ON COLUMN countries.valid_to IS 'Nur historical: letztes Jahr der Einheit, einschließlich (Deutschland: 1990 = noch BRD und DDR).';

CREATE VIEW countries_heute AS SELECT * FROM countries WHERE kind = 'current';
COMMENT ON VIEW countries_heute IS 'Alle heutigen Länder (kind = current). Für jede Abfrage über "alle Länder" (Perzentile, Weltmedian, Karte, Suche) statt countries nutzen, sonst zählen historische Einheiten mit.';

CREATE TABLE country_successors (
    predecessor_iso character(3) NOT NULL REFERENCES countries (iso_numeric),
    successor_iso   character(3) NOT NULL REFERENCES countries (iso_numeric),
    relation        varchar(12)  NOT NULL CHECK (relation IN ('continuator', 'merged_into', 'split_into')),
    valid_from      smallint,
    valid_to        smallint,
    note            text,
    PRIMARY KEY (predecessor_iso, successor_iso, relation),
    CHECK (predecessor_iso <> successor_iso)
);
COMMENT ON TABLE country_successors IS 'Nachfolger historischer Einheiten (CI-105 G1/G4). continuator = der Nachfolger setzt die Einheit fort und darf in Analysen als "Land vor dem Bruch" gezeigt werden, nur sichtbar markiert; merged_into = Einheit ging im Nachfolger auf (nie summieren oder mitteln); split_into = Einheit zerfiel. Kein Loader legt Werte über diese Tabelle um.';

DO $$
DECLARE n integer;
BEGIN
    SELECT count(*) INTO n FROM countries;
    IF n <> current_setting('hist.vorher')::integer THEN RAISE EXCEPTION 'Nachher: countries % Zeilen statt %', n, current_setting('hist.vorher'); END IF;
    SELECT count(*) INTO n FROM countries WHERE kind <> 'current';
    IF n <> 0 THEN RAISE EXCEPTION 'Nachher: % Zeilen nicht current – Abbruch', n; END IF;
    SELECT count(*) INTO n FROM countries_heute;
    IF n <> current_setting('hist.vorher')::integer THEN RAISE EXCEPTION 'Nachher: countries_heute % Zeilen', n; END IF;
    RAISE NOTICE 'Kontrolle nachher ok: countries und countries_heute je % Zeilen, alle current', n;
END $$;

\if :{?ausfuehren}
COMMIT;
\echo 'COMMIT ausgeführt.'
\else
ROLLBACK;
\echo 'Probelauf: ROLLBACK. Zum Ausführen: -v ausfuehren=1'
\endif

-- Unabhängige Abfrage danach (Shell, nur lesend):
--   scripts/db_lesen.sh "SELECT kind, count(*) FROM countries GROUP BY 1; SELECT count(*) FROM countries_heute; SELECT count(*) FROM country_successors;"
