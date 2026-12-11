-- =====================================================================
-- (Claude, 11.12.2026) – Veralteter Hinweistext im Thema Gesundheit.
-- Alt: „28 WHO-Codes sind noch keinem Konzept zugeordnet.“ Seit 11.12. haben alle 50 WHO-Codes einen Begriff (Abfrage 11.12.).
-- Ändert genau 1 Zeile in search_topics, an den Altwert gebunden. Ohne -v ausfuehren=1 ROLLBACK (Probelauf).
-- Unabhängige Kontrolle nach dem COMMIT (lesend):
--   SELECT limit_note_de FROM search_topics WHERE topic_id = 'T_GESUNDHEIT';
-- =====================================================================
\set ON_ERROR_STOP on
BEGIN;

DO $$
DECLARE n integer;
BEGIN
    UPDATE search_topics
       SET limit_note_de = 'Zeigt nur Lebenserwartung und Kindersterblichkeit. Krankheiten und Versorgung haben eigene Begriffe.'
     WHERE topic_id = 'T_GESUNDHEIT'
       AND limit_note_de = '28 WHO-Codes sind noch keinem Konzept zugeordnet.';
    GET DIAGNOSTICS n = ROW_COUNT;
    IF n <> 1 THEN
        RAISE EXCEPTION 'Erwartet 1 geänderte Zeile, es waren % – schon gelaufen? Abbruch', n;
    END IF;
END $$;

SELECT topic_id, limit_note_de FROM search_topics WHERE topic_id = 'T_GESUNDHEIT';

\if :{?ausfuehren}
    COMMIT;
    \echo 'COMMIT ausgeführt'
\else
    ROLLBACK;
    \echo 'Probelauf: ROLLBACK, nichts geändert'
\endif
