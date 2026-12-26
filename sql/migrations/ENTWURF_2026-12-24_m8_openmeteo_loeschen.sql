-- =====================================================================
-- ENTWURF (Claude, 24.12.2026) – DB 1.5, M8: Open-Meteo-Werte löschen (CI-193)
-- NICHT ausgeführt. LÖSCHT WERTE. Liste vorgelegt und bestätigt am 24.12.2026 (Karte: „Ja, alle drei Kennzahlen löschen“).
-- Grundlage: Julian am 24.12.2026: „vorhandene Datenprobleme wenn leicht fixbar lösen, sonst löschen wir die erstmal und bauen das dann irgendwann nochmal größer aus“.
-- Nur Julian startet, am 29.12. nach M7 und Backup. Braucht M3 (Text 6 „OPENMETEO: temperatures …“).
--
-- LESEKARTE: Gelöscht werden alle 2.652 Werte der drei Codes, je 884 (48 Länder, 15 bis 22 Jahre je Land).
--   Temperatur: passt nicht zur Quelle (Bolivien 2020: 12,38 statt 23,94 °C). Regen und Sonne: stimmen in drei Stichproben, sind aber genauso lückenhaft.
--   Außerdem: drei Codes auf deprecated, drei Zeilen in search_concept_indicators (Konzept K_KLIMA_WETTER) weg, known_issue aus M3 auf fixed.
--   Konzept und Suchwörter bleiben, wie bei sechs anderen Konzepten ohne Kennzahl. Metadaten und Quelle bleiben stehen.
-- Einzelwerte und Rückweg: /mnt/project-files/openmeteo_loeschen/2026-12-24_openmeteo_alle_werte.csv, dazu das Backup davor.
-- Damit die Werte nicht zurückkommen: src/ci/loader/openmeteo.py ist gesperrt.
-- Ohne -v ausfuehren=1 endet die Datei mit ROLLBACK (Probelauf). Aufruf und Backup: docs/BEFEHLE.md §2 und §3.
-- =====================================================================
\set ON_ERROR_STOP on
BEGIN;

CREATE TEMP TABLE soll (indicator_code text PRIMARY KEY) ON COMMIT DROP;
INSERT INTO soll VALUES ('OPENMETEO:temp_mean'), ('OPENMETEO:precip_sum'), ('OPENMETEO:sunshine');

DO $$
DECLARE n integer; h text;
BEGIN
    SELECT count(*), md5(string_agg(indicator_code || '|' || iso_numeric || '|' || time_period || '|' || value::text, ';'
             ORDER BY indicator_code COLLATE "C", iso_numeric COLLATE "C", time_period COLLATE "C"))
      INTO n, h FROM indicators WHERE indicator_code IN (SELECT indicator_code FROM soll);
    IF n <> 2652 THEN RAISE EXCEPTION 'Vorher: % Werte statt 2652 (schon gelaufen?) – Abbruch', n; END IF;
    IF h <> '145d3d59043c5c68e3f82147fb0893c6' THEN RAISE EXCEPTION 'Vorher: Werte weichen von der vorgelegten Liste ab – Abbruch'; END IF;
    SELECT count(*) INTO n FROM indicators i JOIN sources s ON s.id = i.source_id WHERE s.short_code = 'OPENMETEO';
    IF n <> 2652 THEN RAISE EXCEPTION 'Vorher: Quelle OPENMETEO hat % Werte statt 2652 – Abbruch', n; END IF;
    SELECT count(*) INTO n FROM indicator_metadata JOIN soll USING (indicator_code) WHERE status = 'active';
    IF n <> 3 THEN RAISE EXCEPTION 'Vorher: % von 3 Codes aktiv – Abbruch', n; END IF;
    SELECT count(*) INTO n FROM search_concept_indicators JOIN soll USING (indicator_code) WHERE concept_id = 'K_KLIMA_WETTER';
    IF n <> 3 OR (SELECT count(*) FROM search_concept_indicators JOIN soll USING (indicator_code)) <> 3 OR (SELECT count(*) FROM search_topic_indicators JOIN soll USING (indicator_code)) <> 0
      THEN RAISE EXCEPTION 'Vorher: Verknüpfungen anders als erwartet – Abbruch'; END IF;
    SELECT count(*) INTO n FROM known_issues WHERE title LIKE 'OPENMETEO: temperatures do not match the source%' AND decision = 'accepted';
    IF n <> 1 THEN RAISE EXCEPTION 'Vorher: Eintrag aus M3 fehlt, M3 zuerst – Abbruch'; END IF;
    PERFORM set_config('m8.werte', (SELECT count(*) FROM indicators)::text, true);
    PERFORM set_config('m8.issues', (SELECT count(*) FROM known_issues)::text, true);
    RAISE NOTICE 'Kontrolle vorher ok: 2652 Werte wie in der Liste, Werte gesamt %', current_setting('m8.werte');
END $$;

\echo 'Diese Werte werden gelöscht:'
SELECT indicator_code, count(*) AS werte, count(DISTINCT iso_numeric) AS laender, min(time_period) AS von, max(time_period) AS bis
FROM indicators JOIN soll USING (indicator_code) GROUP BY 1 ORDER BY 1;

DELETE FROM indicators i USING soll WHERE i.indicator_code = soll.indicator_code;
DELETE FROM search_concept_indicators x USING soll WHERE x.indicator_code = soll.indicator_code;
UPDATE indicator_metadata m SET status = 'deprecated' FROM soll WHERE m.indicator_code = soll.indicator_code;

UPDATE known_issues
SET title = 'OPENMETEO: all values removed, temperatures did not match the source',
    description = 'Origin: our loader for missing countries and years (failed requests were skipped); the cause of the wrong temperatures is unresolved. '
   || 'Three samples from the API (data/reference/openmeteo_*.json) were compared with the stored values on 2026-12-24. Mean temperature: Bolivia 2020 was stored as 12.38 °C, the sample gives 23.94 °C; Brazil 2023 25.50 against 26.46 °C; Afghanistan 2020 was identical. Precipitation and sunshine agreed in all three. '
   || 'Values existed for 48 countries only, each with 15 to 22 of the 24 years 2000-2023, and the raw files of the load were not kept. '
   || 'All 2,652 values (884 each for temp_mean, precip_sum, sunshine) were therefore deleted for DB 1.5. The three codes stay as deprecated without values. The loader src/ci/loader/openmeteo.py is blocked (CI-193).',
    decision = 'fixed', decided_by = 'julian', resolved_at = now()
WHERE title LIKE 'OPENMETEO: temperatures do not match the source%';

DO $$
DECLARE n integer;
BEGIN
    SELECT count(*) INTO n FROM indicators;
    IF n <> current_setting('m8.werte')::integer - 2652 THEN RAISE EXCEPTION 'Nachher: % Werte, erwartet vorher - 2652 – Abbruch', n; END IF;
    SELECT count(*) INTO n FROM indicators WHERE indicator_code LIKE 'OPENMETEO:%';
    IF n <> 0 THEN RAISE EXCEPTION 'Nachher: noch % Werte – Abbruch', n; END IF;
    SELECT count(*) INTO n FROM indicator_metadata WHERE indicator_code LIKE 'OPENMETEO:%' AND status = 'deprecated';
    IF n <> 3 THEN RAISE EXCEPTION 'Nachher: % von 3 Codes deprecated – Abbruch', n; END IF;
    SELECT count(*) INTO n FROM search_concept_indicators x JOIN indicator_metadata m USING (indicator_code) WHERE m.status <> 'active';
    IF n <> 0 THEN RAISE EXCEPTION 'Nachher: % Verknüpfungen auf stillgelegte Codes – Abbruch', n; END IF;
    SELECT count(*) INTO n FROM known_issues WHERE title LIKE 'OPENMETEO: all values removed%' AND decision = 'fixed';
    IF n <> 1 OR (SELECT count(*) FROM known_issues) <> current_setting('m8.issues')::integer THEN RAISE EXCEPTION 'Nachher: known_issue nicht wie erwartet – Abbruch'; END IF;
    RAISE NOTICE 'Kontrolle nachher ok: Werte gesamt %', (SELECT count(*) FROM indicators);
END $$;

REFRESH MATERIALIZED VIEW indicator_coverage;

\if :{?ausfuehren}
COMMIT;
\echo 'COMMIT ausgeführt.'
\else
ROLLBACK;
\echo 'Probelauf: ROLLBACK. Zum Ausführen: -v ausfuehren=1'
\endif

-- Unabhängige Abfrage danach (Shell, nur lesend), muss 0 ergeben:
--   scripts/db_lesen.sh "SELECT count(*) FROM indicators WHERE indicator_code LIKE 'OPENMETEO:%';"
