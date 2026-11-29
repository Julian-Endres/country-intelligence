-- (Claude, 29.11.2026) – CI-106/CI-118: known_issues der 6 WGI-Codes mit dem behaltenen Loader verknüpfen
-- Entscheidung Julian 29.11. 21:52: governance.py bleibt (loader_script der 6 Codes), known_issue verweist darauf.
-- Ohne -v ausfuehren=1 endet die Datei mit ROLLBACK (Probelauf). Aufruf: docs/BEFEHLE.md §2 und §3.
-- Ändert nur die 6 Zeilen aus 2026-11-29_ci106_wb_metadaten.sql (ids 49–54), gebunden an ihren Altwert.
\set ON_ERROR_STOP on
BEGIN;

DO $$
DECLARE n integer;
BEGIN
    SELECT count(*) INTO n FROM known_issues
     WHERE indicator_code IN ('WB:CC.EST','WB:GE.EST','WB:PV.EST','WB:RL.EST','WB:RQ.EST','WB:VA.EST')
       AND title = 'WGI estimate not updatable via the World Bank API (state May 2026)'
       AND description LIKE '%(CI-118, decision Julian 29.11.2026).'
       AND description NOT LIKE '%governance.py%';
    IF n <> 6 THEN RAISE EXCEPTION 'erwartet 6 unveränderte WGI-known_issues, gefunden % (schon gelaufen?)', n; END IF;
END $$;

UPDATE known_issues
SET description = description || ' Loader of record: src/ci/loader/wb/governance.py (old route, kept as provenance and as loader_script of this code until the separate WGI route exists; it is not run).'
WHERE indicator_code IN ('WB:CC.EST','WB:GE.EST','WB:PV.EST','WB:RL.EST','WB:RQ.EST','WB:VA.EST')
  AND title = 'WGI estimate not updatable via the World Bank API (state May 2026)'
  AND description LIKE '%(CI-118, decision Julian 29.11.2026).'
  AND description NOT LIKE '%governance.py%';

DO $$
DECLARE n integer;
BEGIN
    SELECT count(*) INTO n FROM known_issues
     WHERE indicator_code LIKE 'WB:%.EST' AND description LIKE '%Loader of record: src/ci/loader/wb/governance.py%';
    IF n <> 6 THEN RAISE EXCEPTION 'erwartet 6 verknüpfte, gefunden %', n; END IF;
END $$;

SELECT id, indicator_code, right(description, 140) AS ende FROM known_issues
WHERE indicator_code LIKE 'WB:%.EST' ORDER BY id;

\if :{?ausfuehren}
    COMMIT;
\else
    ROLLBACK;
\endif
