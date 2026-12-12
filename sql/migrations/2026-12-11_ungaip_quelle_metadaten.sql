-- =====================================================================
-- Claude, 11.12.2026 – Neue Quelle UNGAIP (UN General Assembly Ideal Points) mit 4 Codes. Ausgeführt von Julian 12.12.2026 (Log reports/migrations/ENTWURF_2026-12-11_ungaip_quelle_metadaten_lauf_20261212_1515.txt).
-- Auftrag Julian 11.12.: „Ideal points integrieren“. Rohdatei: data/raw/ungaip/2026-07-30/ (Dataverse doi:10.7910/DVN/LEJUQZ,
--   Version 39 vom 30.07.2026, Datei IdealpointestimatesFP_2026FP.csv, Lizenz CC0 1.0, abgerufen 11.12.2026).
-- Legt an: 1 Zeile in sources, 4 Zeilen in indicator_metadata. Keine Werte (die lädt danach ci.loader.ungaip).
-- Codes = Spaltennamen der Quelle (Regel 15.05.), nur '%' entfernt (Q5%FP → Q5FP, Q95%FP → Q95FP):
--   '%' ist in LIKE ein Platzhalter, und bisher hat kein Code ein Sonderzeichen (Abfrage 11.12.: 0 von allen).
--   Das ist eine Ausnahme zu 15.05. und braucht Julians Entscheidung (Eintrag in docs/ENTSCHEIDUNGEN.md).
-- Hierarchie wie UNVOTE: International Relations & Global Integration → Diplomatic Alignment → UN Voting.
-- metadata_reviewed_at bleibt leer, damit der Sekretär die Einträge findet.
-- Bindung an den Altwert: Weder die Quelle UNGAIP noch einer der 4 Codes darf schon existieren, sonst Abbruch.
-- Ohne -v ausfuehren=1 endet die Datei mit ROLLBACK (Probelauf). Aufruf: docs/BEFEHLE.md §2 und §3 (vorher Backup).
-- Danach laden: python -m ci.loader.ungaip (trocken), dann --schreiben.
-- Unabhängige Kontrolle nach dem COMMIT: Abfrage am Dateiende (als Kommentar).
-- =====================================================================
\set ON_ERROR_STOP on
BEGIN;

DO $$
BEGIN
    IF EXISTS (SELECT 1 FROM sources WHERE short_code = 'UNGAIP') THEN
        RAISE EXCEPTION 'Quelle UNGAIP existiert schon – Abbruch';
    END IF;
    IF EXISTS (SELECT 1 FROM indicator_metadata WHERE indicator_code LIKE 'UNGAIP:%') THEN
        RAISE EXCEPTION 'Codes UNGAIP:* existieren schon – Abbruch';
    END IF;
END $$;

\echo '=== Vorher ==='
SELECT count(*) AS quellen_vorher FROM sources;
SELECT count(*) AS metadaten_vorher FROM indicator_metadata;

INSERT INTO sources (short_code, name, url, description, publisher, license, citation, documentation_url,
                     access_method, update_frequency)
VALUES ('UNGAIP', 'United Nations General Assembly Ideal Points',
        'https://doi.org/10.7910/DVN/LEJUQZ',
        'Yearly ideal point estimates of state positions from UN General Assembly roll-call votes (final passage votes), 1946-2025, Bailey/Strezhnev/Voeten method.',
        'Erik Voeten, Anton Strezhnev, Michael Bailey (Harvard Dataverse)',
        'CC0 1.0',
        'Bailey, Michael A., Anton Strezhnev, and Erik Voeten (2017). Estimating Dynamic State Preferences from United Nations Voting Data. Journal of Conflict Resolution 61(2): 430-456. Data: Voeten, Erik. United Nations General Assembly Ideal Points, Harvard Dataverse, doi:10.7910/DVN/LEJUQZ.',
        'https://doi.org/10.7910/DVN/LEJUQZ',
        'download', NULL);

CREATE TEMP TABLE neu_ungaip (
    indicator_code text PRIMARY KEY,
    name           text NOT NULL,
    description    text NOT NULL CHECK (length(description) <= 200),
    unit           text NOT NULL,
    scale_type     text NOT NULL,
    scale_min      numeric,
    keywords       text[] NOT NULL,
    key_info       text[] NOT NULL
) ON COMMIT DROP;

INSERT INTO neu_ungaip VALUES
    ('UNGAIP:IdealPointFP', 'Ideal point estimate (final passage votes)',
     'Estimated position of a country on one dimension of UN General Assembly voting; higher values are closer to the United States and Western democracies.',
     'latent scale (no unit)', 'index', NULL,
     ARRAY['ideal point', 'Idealpunkt', 'UN General Assembly', 'außenpolitische Position', 'foreign policy position', 'Voeten'],
     ARRAY['Posterior mean of a Bayesian item-response model (Bailey, Strezhnev and Voeten 2017) estimated from all recorded final passage votes of the year, including failed votes.',
           'Higher values mean voting closer to the United States and Western democracies, lower values closer to the developing-country majority; the scale has no unit and is comparable across countries and years.',
           'Unlike simple agreement rates, the model accounts for which resolutions came to a vote, so a year with many unusual votes (such as 2025) does not shift the whole scale.',
           'Only one dimension: positions on single topics (for example human rights or the Middle East) can differ from the overall value.',
           'Note: Historical states (West and East Germany, Czechoslovakia, North and South Yemen) are not loaded, so Germany has values only from 1990.']),
    ('UNGAIP:Q5FP', 'Ideal point estimate, 5th percentile (final passage votes)',
     'Lower bound of the 90 percent credible interval of the ideal point estimate for the country and year.',
     'latent scale (no unit)', 'index', NULL,
     ARRAY['ideal point', 'uncertainty', 'Unsicherheit', 'credible interval', 'Glaubwürdigkeitsintervall'],
     ARRAY['5th percentile of the posterior distribution of UNGAIP:IdealPointFP; together with UNGAIP:Q95FP it forms the 90 percent credible interval.',
           'Wide intervals mean an uncertain estimate, typically in years with few votes (see UNGAIP:NVotesFP).',
           'Two countries whose intervals overlap cannot be ranked with confidence.']),
    ('UNGAIP:Q95FP', 'Ideal point estimate, 95th percentile (final passage votes)',
     'Upper bound of the 90 percent credible interval of the ideal point estimate for the country and year.',
     'latent scale (no unit)', 'index', NULL,
     ARRAY['ideal point', 'uncertainty', 'Unsicherheit', 'credible interval', 'Glaubwürdigkeitsintervall'],
     ARRAY['95th percentile of the posterior distribution of UNGAIP:IdealPointFP; together with UNGAIP:Q5FP it forms the 90 percent credible interval.',
           'Wide intervals mean an uncertain estimate, typically in years with few votes (see UNGAIP:NVotesFP).',
           'Two countries whose intervals overlap cannot be ranked with confidence.']),
    ('UNGAIP:NVotesFP', 'Number of final passage votes used for the ideal point estimate',
     'Number of recorded UN General Assembly final passage votes in the year in which the country took part and that enter the ideal point estimate.',
     'votes', 'count', 0,
     ARRAY['number of votes', 'Anzahl Abstimmungen', 'UN General Assembly', 'roll-call votes'],
     ARRAY['Counts the recorded final passage votes of the year in which the country participated, as used in the estimation.',
           'Low counts (in the 1946-2025 file, 233 country-years below 10 votes) mean a less certain ideal point.',
           'The number of recorded votes per year depends on how often a vote is requested, not only on the number of resolutions.']);

INSERT INTO indicator_metadata
    (indicator_code, name, description, unit, source_id, domain, category, dimension, direction, scale_type,
     scale_min, data_origin, temporal_type, is_lead_indicator, keywords, reference, loader_script, status, key_info)
SELECT n.indicator_code, n.name, n.description, n.unit, s.id,
       'International Relations & Global Integration', 'Diplomatic Alignment', 'UN Voting',
       'neutral', n.scale_type, n.scale_min, CASE WHEN n.scale_type = 'index' THEN 'model_estimate' ELSE 'administrative_record' END,
       'annual', false, n.keywords,
       'Voeten, UNGA Ideal Points, Harvard Dataverse doi:10.7910/DVN/LEJUQZ v39, file IdealpointestimatesFP_2026FP.csv and Codebook_IdealPointEstimates1946-2025.txt',
       'src/ci/loader/ungaip.py', 'active', n.key_info
FROM neu_ungaip n CROSS JOIN sources s
WHERE s.short_code = 'UNGAIP';

DO $$
DECLARE n integer;
BEGIN
    SELECT count(*) INTO n FROM indicator_metadata WHERE indicator_code LIKE 'UNGAIP:%';
    IF n <> 4 THEN
        RAISE EXCEPTION 'Erwartet 4 neue Codes, angelegt %', n;
    END IF;
END $$;

\echo '=== Nachher ==='
SELECT count(*) AS quellen_nachher FROM sources;
SELECT count(*) AS metadaten_nachher FROM indicator_metadata;
SELECT indicator_code, name, unit, scale_type, data_origin, cardinality(key_info) AS key_info_n
FROM indicator_metadata WHERE indicator_code LIKE 'UNGAIP:%' ORDER BY 1;

\if :{?ausfuehren}
  COMMIT;
  \echo 'COMMIT ausgeführt'
\else
  ROLLBACK;
  \echo 'ROLLBACK (Probelauf). Mit -v ausfuehren=1 ausführen.'
\endif

-- Kontrolle nach dem COMMIT (lesend, erwartet 1 Quelle und 4 Codes mit dieser source_id):
-- SELECT s.id, s.short_code, count(m.*) AS codes FROM sources s
--   LEFT JOIN indicator_metadata m ON m.source_id = s.id
--  WHERE s.short_code = 'UNGAIP' GROUP BY 1, 2;
