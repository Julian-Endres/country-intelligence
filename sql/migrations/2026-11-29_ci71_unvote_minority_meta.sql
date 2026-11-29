-- (Claude, 29.11.2026) – CI-71: Metadaten UNVOTE:minority_share (Mindestzahl 3, neuer Loaderpfad)
-- Ausgeführt am 29.11.2026 (Julian), Log: reports/migrations/2026-11-29_ci71_meta_lauf.txt. Ohne -v ausfuehren=1 endet die Datei mit ROLLBACK (Probelauf). Aufruf: docs/BEFEHLE.md §2 und §3.
-- Altwerte aus backups/agent/indicator_metadata_2026-11-28_150235.csv; weicht die DB ab, bricht die Datei ab.
\set ON_ERROR_STOP on
BEGIN;

DO $$
DECLARE n integer;
BEGIN
    UPDATE indicator_metadata SET
        key_info[1] = key_info[1] || ' A value is computed only if the country cast at least 3 Yes or No votes in that year.',
        key_info[3] = 'Note: In the raw file 2026_02_06_ga_voting.csv (checked 29.11.2026) no resolution has fewer Yes than No votes, so the value equals the No share among Yes and No votes.',
        reference = 'src/ci/loader/unvote.py, minority share block in the aggregation loop'
    WHERE indicator_code = 'UNVOTE:minority_share'
      AND reference = 'load_un_voting.py (scripts/pipeline/international), minority share block in the aggregation loop'
      AND key_info[1] = 'Only Yes and No votes count; abstentions and non-voting are excluded from numerator and denominator.'
      AND key_info[3] LIKE 'Note: Because the source lists only adopted resolutions,%';
    GET DIAGNOSTICS n = ROW_COUNT;
    IF n <> 1 THEN
        RAISE EXCEPTION 'erwartet 1 geänderte Zeile, es waren % (Altwert weicht ab oder schon gelaufen)', n;
    END IF;
END $$;

-- Kontrolle nachher
SELECT indicator_code, reference, unnest(key_info) AS key_info
FROM indicator_metadata WHERE indicator_code = 'UNVOTE:minority_share';

\if :{?ausfuehren}
    COMMIT;
\else
    ROLLBACK;
\endif
