-- =====================================================================
-- ENTWURF (Claude, 29.11.2026) – Nachtrag zu 2026-11-29_v1_kleinpunkte.sql: Beschreibung von known_issue 5
-- Ohne -v ausfuehren=1 endet die Datei mit ROLLBACK (Probelauf). Aufruf: docs/BEFEHLE.md §2 und §3.
-- Anlass: Die Hauptdatei (COMMIT 29.11. 22:28, Log reports/migrations/2026-11-29_v1_kleinpunkte.txt) hat nur den
--         Titel von Nr. 5 auf 453 Werte / 77 Länder gesetzt; die Beschreibung nennt noch 268 Werte / 56 Länder.
-- Was die Datei tut: description von Nr. 5 = heutiger Titel, gebunden an den alten Text.
-- =====================================================================
\set ON_ERROR_STOP on
BEGIN;

DO $$
DECLARE n integer;
BEGIN
    SELECT count(*) INTO n FROM known_issues
     WHERE id = 5 AND description LIKE 'Negative Anteile (268 Werte, 56 Länder%'
       AND title LIKE 'Negative Anteile (453 Werte%';
    IF n <> 1 THEN RAISE EXCEPTION 'Vorher: known_issue 5 nicht im erwarteten Zustand (Treffer %) – schon gelaufen?', n; END IF;
    RAISE NOTICE 'Kontrolle vorher: OK';
END $$;

UPDATE known_issues SET description = title
WHERE id = 5 AND description LIKE 'Negative Anteile (268 Werte, 56 Länder%' AND title LIKE 'Negative Anteile (453 Werte%';

DO $$
DECLARE t text;
BEGIN
    SELECT description INTO t FROM known_issues WHERE id = 5;
    IF t LIKE '%268 Werte%' THEN RAISE EXCEPTION 'Nachher: Beschreibung nennt noch 268 Werte'; END IF;
    RAISE NOTICE 'Kontrolle nachher: OK, Beschreibung 5: %', t;
END $$;

\if :{?ausfuehren}
COMMIT;
\echo 'COMMIT ausgeführt.'
\else
ROLLBACK;
\echo 'Probelauf: ROLLBACK. Zum Ausführen: -v ausfuehren=1'
\endif

-- Unabhängige Abfrage danach (Shell):
--   psql -d country_intelligence -X -P pager=off -c "SELECT id, left(title, 60), left(description, 60) FROM known_issues WHERE id = 5;"
