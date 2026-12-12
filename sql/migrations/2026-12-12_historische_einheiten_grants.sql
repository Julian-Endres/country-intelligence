-- =====================================================================
-- ENTWURF (Claude, 12.12.2026) – Leserecht für ci_agent_readonly auf die neuen Objekte (Schritt 4, CI-105)
-- Anlass: Die Prüfung sql/checks/…historische_einheiten_check.sql brach mit "permission denied for table country_successors" ab.
-- Ändert keine Daten, nur Rechte. Ohne -v ausfuehren=1 endet die Datei mit ROLLBACK (Probelauf). Aufruf: docs/BEFEHLE.md §3.
-- Muster wie 2026-12-05_v_search_documents.sql (GRANT SELECT ON … TO ci_agent_readonly).
-- =====================================================================
\set ON_ERROR_STOP on
BEGIN;

GRANT SELECT ON country_successors, countries_heute TO ci_agent_readonly;

DO $$
BEGIN
    IF NOT has_table_privilege('ci_agent_readonly', 'country_successors', 'SELECT') THEN
        RAISE EXCEPTION 'Nachher: ci_agent_readonly hat kein SELECT auf country_successors – Abbruch';
    END IF;
    IF NOT has_table_privilege('ci_agent_readonly', 'countries_heute', 'SELECT') THEN
        RAISE EXCEPTION 'Nachher: ci_agent_readonly hat kein SELECT auf countries_heute – Abbruch';
    END IF;
    RAISE NOTICE 'Kontrolle nachher ok: SELECT auf country_successors und countries_heute';
END $$;

\if :{?ausfuehren}
COMMIT;
\echo 'COMMIT ausgeführt.'
\else
ROLLBACK;
\echo 'Probelauf: ROLLBACK. Zum Ausführen: -v ausfuehren=1'
\endif

-- Unabhängige Abfrage danach (Shell, nur lesend):
--   scripts/db_lesen.sh "SELECT count(*) FROM country_successors; SELECT count(*) FROM countries_heute;"
