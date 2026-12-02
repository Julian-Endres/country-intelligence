-- =====================================================================
-- ENTWURF (Claude, 01.12.2026) – FAO_FOOD und FAO_FOOD_GRP nach dem Neuladen: 6 known_issues und loader_script
-- (nur INSERT/UPDATE, nichts gelöscht). Ohne -v ausfuehren=1 endet die Datei mit ROLLBACK (Probelauf).
-- Aufruf: docs/BEFEHLE.md §2 und §3.
-- Voraussetzung: Schreiblauf src/ci/loader/fao_food.py vom 01.12.2026 mit der Ausgabe vom 23.11.2026
--   (FAO_FOOD 831 neu, 7.188 geändert; FAO_FOOD_GRP 7.138 neu, 61.307 geändert; 0 unverändert).
-- Ersetzt ENTWURF_2026-11-25_known_issues_fao.sql (CI-182): Der Entwurf nannte 12 fehlende Länder, in der Ausgabe
--   vom 23.11.2026 fehlen noch 5 (M49 108 Burundi, 140 Zentralafrikanische Republik, 702 Singapur, 706 Somalia,
--   728 Südsudan); Benin, Tschad, Dominica, Japan, Mali, Sudan und Togo sind jetzt in der Datei und geladen.
-- Wer ausführt, entscheidet: Die 421 Werte nur in der DB bleiben (P14).
-- =====================================================================
\set ON_ERROR_STOP on
BEGIN;

DO $$
DECLARE n integer; m integer;
BEGIN
    IF NOT EXISTS (SELECT 1 FROM sources WHERE id = 38 AND short_code = 'FAO_FOOD')
       OR NOT EXISTS (SELECT 1 FROM sources WHERE id = 50 AND short_code = 'FAO_FOOD_GRP') THEN
        RAISE EXCEPTION 'Quellen 38 / 50 sind nicht FAO_FOOD / FAO_FOOD_GRP – Abbruch';
    END IF;
    IF (SELECT count(*) FROM sources WHERE id IN (38, 50) AND loaded_version LIKE 'FAOSTAT FBS 2026-11-23 %') <> 2 THEN
        RAISE EXCEPTION 'loaded_version ist nicht der Schreiblauf vom 01.12. (Ausgabe 23.11.2026) – erst laden';
    END IF;
    SELECT count(*) INTO n FROM known_issues WHERE source_id IN (38, 50);
    IF n <> 0 THEN RAISE EXCEPTION 'Vorher: % known_issues zu FAO_FOOD/FAO_FOOD_GRP existieren schon – schon gelaufen?', n; END IF;
    SELECT count(*) INTO n FROM indicators WHERE source_id = 38;
    SELECT count(*) INTO m FROM indicators WHERE source_id = 50;
    IF n <> 8064 OR m <> 68821 THEN
        RAISE EXCEPTION 'Vorher: FAO_FOOD % (erwartet 8.064), FAO_FOOD_GRP % (erwartet 68.821)', n, m;
    END IF;
    SELECT count(*) INTO n FROM indicators WHERE source_id = 38 AND obs_status = 'E';
    SELECT count(*) INTO m FROM indicators WHERE source_id = 50 AND obs_status = 'E';
    IF n <> 8019 OR m <> 68445 THEN
        RAISE EXCEPTION 'Vorher: obs_status E bei FAO_FOOD % (erwartet 8.019), FAO_FOOD_GRP % (erwartet 68.445)', n, m;
    END IF;
    -- Werte nur in der DB: Seychellen 2010–2023 und Nicaragua 2023, noch mit altem Status A
    SELECT count(*) INTO n FROM indicators WHERE source_id = 38 AND obs_status = 'A';
    SELECT count(*) INTO m FROM indicators WHERE source_id = 50 AND obs_status = 'A';
    IF n <> 45 OR m <> 376 THEN
        RAISE EXCEPTION 'Vorher: Werte nur in der DB FAO_FOOD % (erwartet 45), FAO_FOOD_GRP % (erwartet 376)', n, m;
    END IF;
    SELECT count(*) INTO n FROM indicators WHERE source_id IN (38, 50) AND obs_status = 'A'
       AND NOT ((iso_numeric = '690' AND time_period BETWEEN '2010' AND '2023') OR (iso_numeric = '558' AND time_period = '2023'));
    IF n <> 0 THEN RAISE EXCEPTION 'Vorher: % Werte mit Status A außerhalb Seychellen/Nicaragua', n; END IF;
    -- die 5 weiterhin fehlenden Länder haben wirklich keine Werte
    SELECT count(*) INTO n FROM indicators WHERE source_id IN (38, 50) AND iso_numeric IN ('108', '140', '702', '706', '728');
    IF n <> 0 THEN RAISE EXCEPTION 'Vorher: % Werte für Burundi/ZAR/Singapur/Somalia/Südsudan (erwartet 0)', n; END IF;
    -- und Japan ist jetzt da
    SELECT count(*) INTO n FROM indicators WHERE source_id IN (38, 50) AND iso_numeric = '392';
    IF n <> 435 THEN RAISE EXCEPTION 'Vorher: % Werte für Japan (erwartet 435)', n; END IF;
    SELECT count(*) INTO n FROM indicator_metadata WHERE source_id IN (38, 50) AND coalesce(loader_script, '') = '';
    IF n <> 29 THEN RAISE EXCEPTION 'Vorher: % Codes ohne loader_script (erwartet 29)', n; END IF;
    RAISE NOTICE 'Kontrolle vorher: OK';
END $$;

INSERT INTO known_issues (scope, source_id, indicator_code, title, description, decision) VALUES
('source', 38, NULL,
 'FAO_FOOD: five countries are not in the FAOSTAT Food Balances release',
 'The FAOSTAT Food Balances file of 2026-11-23 (loaded 2026-12-01) contains no data for Burundi, the Central African Republic, Singapore, Somalia and South Sudan, neither in the data nor in the area list of the file. The Food Balances release of 2025-10-14 lacked twelve countries; Benin, Chad, Dominica, Japan, Mali, Sudan and Togo are now included. Check again at the next release.',
 'accepted'),
('source', 50, NULL,
 'FAO_FOOD_GRP: five countries are not in the FAOSTAT Food Balances release',
 'The FAOSTAT Food Balances file of 2026-11-23 (loaded 2026-12-01) contains no data for Burundi, the Central African Republic, Singapore, Somalia and South Sudan, neither in the data nor in the area list of the file. The Food Balances release of 2025-10-14 lacked twelve countries; Benin, Chad, Dominica, Japan, Mali, Sudan and Togo are now included. Check again at the next release.',
 'accepted'),
('source', 38, NULL,
 'FAO_FOOD: 45 values from an earlier release are no longer in the source file',
 'The Food Balances file of 2026-11-23 no longer contains Seychelles (all years 2010-2023, 42 values) and Nicaragua 2023 (3 values), which were loaded from the release of 2025-10-14. They are kept with their old values and obs_status A (the loader never deletes, pipeline rule P14); all other values carry the FAO flag E. Treat them as withdrawn by FAO.',
 'accepted'),
('source', 50, NULL,
 'FAO_FOOD_GRP: 376 values from an earlier release are no longer in the source file',
 'The Food Balances file of 2026-11-23 no longer contains Seychelles (all years 2010-2023, 350 values) and Nicaragua 2023 (26 values), which were loaded from the release of 2025-10-14. They are kept with their old values and obs_status A (the loader never deletes, pipeline rule P14); all other values carry the FAO flag E. Treat them as withdrawn by FAO.',
 'accepted'),
('source', 38, NULL,
 'FAO_FOOD: obs_status E means a compiled FAO estimate, not an observation',
 'Every value of the release of 2026-11-23 carries the FAOSTAT flag E (estimated value); obs_status holds this flag as delivered since the reload of 2026-12-01. Food balance sheets are computed by FAO from production, trade, stocks and use, not measured per country. 3,190 values keep the same number as in the release of 2025-10-14, 3,998 changed in the revision, 831 are new (mainly 2024 and seven countries added).',
 'accepted'),
('source', 50, NULL,
 'FAO_FOOD_GRP: obs_status E means a compiled FAO estimate; fish group renamed by FAO',
 'Every value of the release of 2026-11-23 carries the FAOSTAT flag E (estimated value); obs_status holds this flag as delivered since the reload of 2026-12-01. FAO renamed the item "Fish, Seafood" (item code 2960) to "Aquatic Animals" in this release (other item names changed as well, none of them loaded here); FAO_FOOD_GRP:fish is loaded by item code and continues the series. 855 of 2,886 overlapping fish values were revised.',
 'accepted');

UPDATE indicator_metadata SET loader_script = 'src/ci/loader/fao_food.py'
WHERE source_id IN (38, 50) AND coalesce(loader_script, '') = '';

DO $$
DECLARE n integer;
BEGIN
    SELECT count(*) INTO n FROM known_issues WHERE source_id IN (38, 50);
    IF n <> 6 THEN RAISE EXCEPTION 'Nachher: % known_issues (erwartet 6)', n; END IF;
    SELECT count(*) INTO n FROM indicator_metadata WHERE source_id IN (38, 50) AND loader_script = 'src/ci/loader/fao_food.py';
    IF n <> 29 THEN RAISE EXCEPTION 'Nachher: % Codes mit loader_script (erwartet 29)', n; END IF;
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
-- SELECT id, source_id, title, decision FROM known_issues WHERE source_id IN (38, 50) ORDER BY id;
-- SELECT s.short_code, i.obs_status, count(*) FROM indicators i JOIN sources s ON s.id = i.source_id WHERE s.id IN (38, 50) GROUP BY 1, 2 ORDER BY 1, 2;
