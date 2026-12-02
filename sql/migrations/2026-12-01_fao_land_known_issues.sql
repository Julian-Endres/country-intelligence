-- =====================================================================
-- ENTWURF (Claude, 01.12.2026) – FAO_LAND nach dem Neuladen: 3 known_issues und loader_script (nur INSERT/UPDATE, nichts gelöscht)
-- Ohne -v ausfuehren=1 endet die Datei mit ROLLBACK (Probelauf). Aufruf: docs/BEFEHLE.md §2 und §3.
-- Voraussetzung: Schreiblauf src/ci/loader/fao_land.py vom 01.12.2026 (logs/2026-12-01_fao_land_schreiben.log:
--   2.060 neu, 91.829 geändert, 42.200 unverändert) und Gegenprobe-Trockenlauf mit 136.089 gleich, 101 nur in der DB.
-- Beleg Abgleich vorher: reports/fao/2026-12-01_fao_land_trocken.csv (Datei FAOSTAT Land Use vom 01.10.2026).
-- Wer ausführt, entscheidet: die 101 Werte nur in der DB bleiben (P14), verworfene Einheiten bleiben bis Weg A verworfen.
-- =====================================================================
\set ON_ERROR_STOP on
BEGIN;

DO $$
DECLARE n integer;
BEGIN
    IF NOT EXISTS (SELECT 1 FROM sources WHERE id = 36 AND short_code = 'FAO_LAND') THEN
        RAISE EXCEPTION 'Quelle 36 ist nicht FAO_LAND – Abbruch';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM sources WHERE id = 36 AND loaded_version LIKE 'FAOSTAT RL 2026-10-01 %') THEN
        RAISE EXCEPTION 'loaded_version ist nicht der Schreiblauf vom 01.12. – erst laden';
    END IF;
    SELECT count(*) INTO n FROM known_issues WHERE source_id = 36;
    IF n <> 0 THEN RAISE EXCEPTION 'Vorher: % FAO_LAND-known_issues existieren schon – schon gelaufen?', n; END IF;
    SELECT count(*) INTO n FROM indicators WHERE source_id = 36;
    IF n <> 136190 THEN RAISE EXCEPTION 'Vorher: % FAO_LAND-Werte (erwartet 136.190 = 136.089 Datei + 101 nur DB)', n; END IF;
    SELECT count(*) INTO n FROM indicators WHERE source_id = 36 AND (
           (iso_numeric = '548' AND indicator_code = 'FAO_LAND:primary_forest' AND time_period BETWEEN '1990' AND '2017')
        OR (iso_numeric = '807' AND indicator_code = 'FAO_LAND:primary_forest' AND time_period BETWEEN '1992' AND '2017')
        OR (iso_numeric = '840' AND indicator_code = 'FAO_LAND:primary_forest' AND time_period BETWEEN '1990' AND '2024')
        OR (iso_numeric = '558' AND time_period = '2023'));
    IF n <> 101 THEN RAISE EXCEPTION 'Vorher: % Werte in den vier Gruppen nur in der DB (erwartet 101)', n; END IF;
    SELECT count(*) INTO n FROM indicators WHERE source_id = 36 AND obs_status = 'I';
    IF n <> 87350 THEN RAISE EXCEPTION 'Vorher: % Werte mit obs_status I (erwartet 87.350)', n; END IF;
    SELECT count(*) INTO n FROM indicator_metadata WHERE source_id = 36 AND coalesce(loader_script, '') = '';
    IF n <> 13 THEN RAISE EXCEPTION 'Vorher: % FAO_LAND-Codes ohne loader_script (erwartet 13)', n; END IF;
    RAISE NOTICE 'Kontrolle vorher: OK';
END $$;

INSERT INTO known_issues (scope, source_id, indicator_code, title, description, decision) VALUES
('source', 36, NULL,
 'FAO_LAND: 101 values from an earlier FAOSTAT release are no longer in the source file',
 'The FAOSTAT Land Use file of 2026-10-01 (loaded 2026-12-01) no longer contains these values, which were loaded in May 2026: FAO_LAND:primary_forest for the United States 1990-2024 (35), Vanuatu 1990-2017 (28) and North Macedonia 1992-2017 (26), and all 12 Land Use codes for Nicaragua 2023. They are kept with their old values (the loader never deletes, pipeline rule P14). Treat them as withdrawn by FAO; prefer neighbouring years from the current release.',
 'accepted'),
('source', 36, NULL,
 'FAO_LAND: regional aggregates and historical units are not loaded; successor states start later',
 'The loader drops 48 FAOSTAT areas with a stated reason (src/ci/gemeinsam/laender/listen/FAOSTAT.csv): 37 regional or group aggregates, the FAO total for China (code 159; mainland China, Hong Kong, Macao and Taiwan are loaded separately), the Channel Islands (not split into Guernsey and Jersey) and historical units (USSR, Yugoslav SFR, Czechoslovakia, Serbia and Montenegro, Sudan (former), Ethiopia PDR, Netherlands Antilles, Pacific Islands Trust Territory, Belgium-Luxembourg). As a result, series of successor states start with independence, for example Russia 1992, Czechia 1993, Ethiopia 1993, Serbia 2006, Sudan 2012, Belgium and Luxembourg 2000. Historical units follow the project decision of 15.11.2026 (load later as separate units).',
 'accepted'),
('source', 36, NULL,
 'FAO_LAND: obs_status holds the FAO flag; most values are FAO imputations (I)',
 'Since the reload of 2026-12-01, obs_status carries the FAOSTAT flag as delivered: A official value, E estimated value, I value imputed by a receiving agency (here: FAO), X value from an external organization. In the release of 2026-10-01, 87,350 of 136,089 values are I, 43,847 A, 4,891 X and 1 E. Imputed values are revised between releases (29,553 values changed at the reload). The codes I and X are outside the A/E/P/F scheme used elsewhere; a common mapping is open (backlog #86).',
 'accepted');

UPDATE indicator_metadata SET loader_script = 'src/ci/loader/fao_land.py'
WHERE source_id = 36 AND coalesce(loader_script, '') = '';

DO $$
DECLARE n integer;
BEGIN
    SELECT count(*) INTO n FROM known_issues WHERE source_id = 36;
    IF n <> 3 THEN RAISE EXCEPTION 'Nachher: % known_issues (erwartet 3)', n; END IF;
    SELECT count(*) INTO n FROM indicator_metadata WHERE source_id = 36 AND loader_script = 'src/ci/loader/fao_land.py';
    IF n <> 13 THEN RAISE EXCEPTION 'Nachher: % Codes mit loader_script (erwartet 13)', n; END IF;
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
-- SELECT id, title, decision FROM known_issues WHERE source_id = 36 ORDER BY id;
-- SELECT obs_status, count(*) FROM indicators WHERE source_id = 36 GROUP BY 1 ORDER BY 1;
