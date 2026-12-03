-- Lesend: Keyword-Stand unabhängig vom Migrationslog (03.12.2026).
-- Erwartet NACH der Bereinigung: eigene_quelle = 0, kleinschreibung_doppelt = 0, doppelt_im_array = 0.
\set ON_ERROR_STOP on
BEGIN READ ONLY;
SELECT count(*) AS aktive_indikatoren,
       count(*) FILTER (WHERE keywords IS NULL OR cardinality(keywords) = 0) AS ohne_keywords,
       sum(cardinality(keywords)) AS eintraege
FROM indicator_metadata WHERE status = 'active';
-- Keyword = Kürzel der eigenen Quelle (soll 0 sein)
SELECT count(*) AS eigene_quelle
FROM indicator_metadata m JOIN sources s ON s.id = m.source_id, unnest(m.keywords) k
WHERE m.status = 'active' AND lower(k) = lower(s.short_code);
-- Doppelte im selben Array (soll 0 sein)
SELECT count(*) AS doppelt_im_array FROM indicator_metadata
WHERE keywords IS NOT NULL AND cardinality(keywords) <> cardinality(ARRAY(SELECT DISTINCT unnest(keywords)));
ROLLBACK;
