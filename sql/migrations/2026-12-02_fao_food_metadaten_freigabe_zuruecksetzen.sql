-- =====================================================================
-- ENTWURF (Claude, 02.12.2026) – FAO_FOOD und FAO_FOOD_GRP: Freigabevermerk der Metadaten vom 19.11. zurücksetzen,
-- damit der Sekretär (ci.agent.batch) die 29 Codes nach dem Neuladen vom 01.12.2026 neu beschreibt.
-- Warum: batch.py wählt nur Codes mit metadata_reviewed_at IS NULL. Die alten Beschreibungen (19.11.) nennen Flag A,
-- die Ausgabe 2025-10-14 und Item-Namen; seit dem Neuladen gilt Flag E, Ausgabe 2026-11-23, 2010-2024, Item Codes.
-- Geändert wird NUR metadata_reviewed_at (29 Zeilen). Name, Beschreibung, key_info bleiben, bis review.py/apply.py den
-- neuen Vorschlag übernehmen (apply.py legt die Altwerte für das Zurücknehmen ab). Nichts wird gelöscht.
-- Rückweg: Der Probelauf zeigt die alten Zeitstempel (NOTICE und Auswahl unten); wird die Neubeschreibung abgebrochen,
--   die Zeitstempel mit der Liste aus dem Log zurücksetzen (UPDATE ... SET metadata_reviewed_at = <alter Wert>).
-- Ohne -v ausfuehren=1 endet die Datei mit ROLLBACK (Probelauf). Aufruf: docs/BEFEHLE.md §2 und §3.
-- =====================================================================
\set ON_ERROR_STOP on
BEGIN;

-- Die alten Stände sichtbar machen (Beleg im Log, unabhängig vom Ergebnis unten)
SELECT source_id, count(*) AS codes, count(metadata_reviewed_at) AS mit_freigabe,
       min(metadata_reviewed_at) AS erste_freigabe, max(metadata_reviewed_at) AS letzte_freigabe
FROM indicator_metadata WHERE source_id IN (38, 50) GROUP BY source_id ORDER BY source_id;

DO $$
DECLARE n integer;
BEGIN
    IF NOT EXISTS (SELECT 1 FROM sources WHERE id = 38 AND short_code = 'FAO_FOOD')
       OR NOT EXISTS (SELECT 1 FROM sources WHERE id = 50 AND short_code = 'FAO_FOOD_GRP') THEN
        RAISE EXCEPTION 'Quellen 38 / 50 sind nicht FAO_FOOD / FAO_FOOD_GRP – Abbruch';
    END IF;
    IF (SELECT count(*) FROM sources WHERE id IN (38, 50) AND loaded_version LIKE 'FAOSTAT FBS 2026-11-23 %') <> 2 THEN
        RAISE EXCEPTION 'loaded_version ist nicht der Schreiblauf vom 01.12. – erst laden';
    END IF;
    SELECT count(*) INTO n FROM indicator_metadata WHERE source_id IN (38, 50);
    IF n <> 29 THEN RAISE EXCEPTION 'Vorher: % Codes zu FAO_FOOD/FAO_FOOD_GRP (erwartet 29)', n; END IF;
    SELECT count(*) INTO n FROM indicator_metadata WHERE source_id IN (38, 50) AND metadata_reviewed_at IS NOT NULL;
    IF n <> 29 THEN RAISE EXCEPTION 'Vorher: % von 29 Codes mit Freigabe (erwartet 29) – schon gelaufen oder anderer Stand', n; END IF;
    RAISE NOTICE 'Kontrolle vorher: OK';
END $$;

UPDATE indicator_metadata SET metadata_reviewed_at = NULL WHERE source_id IN (38, 50);

DO $$
DECLARE n integer;
BEGIN
    SELECT count(*) INTO n FROM indicator_metadata WHERE source_id IN (38, 50) AND metadata_reviewed_at IS NULL;
    IF n <> 29 THEN RAISE EXCEPTION 'Nachher: % von 29 Codes ohne Freigabe (erwartet 29)', n; END IF;
    RAISE NOTICE 'Kontrolle nachher: OK';
END $$;

\if :{?ausfuehren}
COMMIT;
\echo 'AUSGEFÜHRT (COMMIT)'
\else
ROLLBACK;
\echo 'PROBELAUF: ROLLBACK, nichts geändert. Ausführen mit -v ausfuehren=1'
\endif

-- Ergebnis unabhängig vom Log (nur lesend):
-- SELECT source_id, count(*) FILTER (WHERE metadata_reviewed_at IS NULL) AS offen, count(*) AS codes FROM indicator_metadata WHERE source_id IN (38, 50) GROUP BY 1;
-- python3 -m ci.agent.batch FAO_FOOD --vorschau    und    python3 -m ci.agent.batch FAO_FOOD_GRP --vorschau
