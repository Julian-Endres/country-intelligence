-- =====================================================================
-- ENTWURF (Claude, 30.11.2026) – R5.1-Rest: 5 known_issues aus CI-172 für v1.0 von to_fix auf accepted
-- Entscheidung Julian 30.11., 01:49: 38 „notieren und zurückstellen“ (historische Daten werden nach v1.0 festgelegt),
-- 40 ok, 42 ok, 45 accepted; 37 mit Rückfrage („ist das korrigiert?“) – Antwort im Thread: Werte am 24.11. gelöscht,
-- Codes seit 29.11. deprecated, Loader gesperrt. Vorbild: 15.11. V-Dem/POLITY5 to_fix → accepted mit Verweis auf #105.
-- Ohne -v ausfuehren=1 endet die Datei mit ROLLBACK (Probelauf). Aufruf: docs/BEFEHLE.md §2 und §3.
-- Jede Änderung an id + decision = 'to_fix' gebunden (läuft nicht doppelt). Löscht nichts, ändert keine Werte.
-- =====================================================================
\set ON_ERROR_STOP on
BEGIN;

DO $$
DECLARE n integer;
BEGIN
    SELECT count(*) INTO n FROM known_issues WHERE id IN (37, 38, 40, 42, 45) AND decision = 'to_fix' AND title LIKE 'CI-172 %';
    IF n <> 5 THEN RAISE EXCEPTION 'Vorher: % von 5 Einträgen auf to_fix – Abbruch', n; END IF;
    -- Beleg zu 37: die drei EPR-Codes sind deprecated und haben keine Werte
    SELECT count(*) INTO n FROM indicator_metadata
     WHERE indicator_code IN ('EPR:discriminated_share', 'EPR:excluded_share', 'EPR:n_groups') AND status = 'deprecated';
    IF n <> 3 THEN RAISE EXCEPTION 'Vorher: % von 3 EPR-Codes deprecated – Abbruch', n; END IF;
    SELECT count(*) INTO n FROM indicators WHERE indicator_code IN ('EPR:discriminated_share', 'EPR:excluded_share', 'EPR:n_groups');
    IF n <> 0 THEN RAISE EXCEPTION 'Vorher: EPR-Codes haben noch % Werte – Abbruch', n; END IF;
    SELECT count(*) INTO n FROM known_issues WHERE decision = 'to_fix';
    RAISE NOTICE 'Kontrolle vorher ok: to_fix gesamt %, EPR deprecated ohne Werte', n;
END $$;

UPDATE known_issues SET decision = 'accepted',
       description = description || ' — ACCEPTED for DB v1.0 (2026-11-30, Julian): no wrong values remain (deleted 2026-11-24, codes deprecated since 2026-11-29), loader src/ci/loader/epr.py is blocked. Rebuild after v1.0 (decision 2026-11-24, 3B).'
 WHERE id = 37 AND decision = 'to_fix';

UPDATE known_issues SET decision = 'accepted',
       description = description || ' — ACCEPTED for DB v1.0 (2026-11-30, Julian), deferred: CAUTION, rows still wrong. Rows of GW 365 (Russia) and GW 345 (Yugoslavia) assigned to successor states via is_successor are not valid, especially for years after 1991. Do not use them for successor states. Rules for historical states are set after v1.0 (Weg A, CI-105); loader src/ci/loader/epr.py is blocked.'
 WHERE id = 38 AND decision = 'to_fix';

UPDATE known_issues SET decision = 'accepted',
       description = description || ' — ACCEPTED for DB v1.0 (2026-11-30, Julian): only gaps remain (GBR in country_facts and national_dishes, DR Congo), no wrong values. Loaders src/ci/loader/samayo/ are blocked; reload after v1.0.'
 WHERE id = 40 AND decision = 'to_fix';

UPDATE known_issues SET decision = 'accepted',
       description = description || ' — ACCEPTED for DB v1.0 (2026-11-30, Julian): only gaps remain (DR Congo, Republic of the Congo partly, other discarded spellings), no wrong values (Colombia corrected 2026-11-15). Loader src/ci/loader/caf_wgi.py is blocked; reload with a country list after v1.0.'
 WHERE id = 42 AND decision = 'to_fix';

UPDATE known_issues SET decision = 'accepted',
       description = description || ' — ACCEPTED for DB v1.0 (2026-11-30, Julian): only gaps remain. Côte d''Ivoire and the Holy See are real gaps; historical states and Kosovo stay discarded until Weg A (CI-105). Loader src/ci/loader/ddr.py is blocked.'
 WHERE id = 45 AND decision = 'to_fix';

DO $$
DECLARE n integer;
BEGIN
    SELECT count(*) INTO n FROM known_issues WHERE id IN (37, 38, 40, 42, 45) AND decision = 'accepted';
    IF n <> 5 THEN RAISE EXCEPTION 'Nachher: % von 5 auf accepted – Abbruch', n; END IF;
    SELECT count(*) INTO n FROM known_issues WHERE decision = 'to_fix';
    IF n <> 0 THEN RAISE EXCEPTION 'Nachher: noch % known_issues auf to_fix (erwartet 0) – Abbruch', n; END IF;
    RAISE NOTICE 'Kontrolle nachher ok: 5 accepted, to_fix gesamt 0 (R5.1 = 0)';
END $$;

\if :{?ausfuehren}
COMMIT;
\echo 'COMMIT ausgeführt.'
\else
ROLLBACK;
\echo 'Probelauf: ROLLBACK. Zum Ausführen: -v ausfuehren=1'
\endif

-- Unabhängige Abfrage danach (Shell):
--   psql -d country_intelligence -X -P pager=off -c "SELECT id, decision, left(title, 70) AS titel FROM known_issues WHERE id IN (37, 38, 40, 42, 45) ORDER BY id;"
