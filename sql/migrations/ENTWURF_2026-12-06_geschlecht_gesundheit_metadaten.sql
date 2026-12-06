-- =====================================================================
-- ENTWURF (Claude, 06.12.2026) – Gesundheit nach Geschlecht: 28 neue Codes in indicator_metadata. Noch NICHT von Julian geprüft.
-- Entscheidung Julian 06.12. (docs/ENTSCHEIDUNGEN.md): Variante A, je Geschlecht ein eigener Code.
--   WB  (6):  Originalcodes der Weltbank zu drei schon geladenen Gesamtcodes (SH.DYN.MORT, SP.DYN.IMRT.IN,
--             SH.STA.SUIC.P5). Namen wörtlich aus der WB-API (abgerufen 06.12.). Der WB-Loader liest seine
--             Codeliste aus indicator_metadata und lädt sie danach ohne Codeänderung.
--   WHO (22): 11 Gesamtcodes × SEX_FMLE/SEX_MLE, Code = Originalcode + "_" + Dim1 der API
--             (Ausnahme zu 15.05. „nie eigene Codes erfinden“, Entscheidung 06.12.). Auswahl: GETRENNT in
--             src/ci/loader/who/who.py. Name = Name des Gesamtcodes + ", female"/", male".
-- Übernommen vom Gesamtcode (gleiche Größe, gleiche Quelle): unit, source_id, domain, category, dimension,
--   direction, scale_type, scale_min, scale_max, data_origin, temporal_type, reference, loader_script,
--   key_info, producer_definition, value_labels. Eigen: indicator_code, name, description (ein Satz, Englisch),
--   keywords (nur Geschlechtswörter; das Thema findet die Suche über die Begriffsebene, Rolle variante).
--   metadata_reviewed_at bleibt leer, damit der Sekretär die Einträge findet.
-- VORSICHT beim Probelauf lesen: key_info und producer_definition kommen vom Gesamtcode. Steht dort
--   „both sexes“ o. Ä., meldet die Datei das als NOTICE; dann vor dem COMMIT anpassen.
--   unit bei SH.STA.SUIC.*.P5 kommt vom Gesamtcode (Bezug „population“ statt „female/male population“).
-- Bindung an den Altwert: Keiner der 28 Codes darf schon existieren, alle 14 Gesamtcodes müssen aktiv sein,
--   sonst Abbruch. Ändert nur indicator_metadata (28 neue Zeilen). Keine Werte.
-- Ohne -v ausfuehren=1 endet die Datei mit ROLLBACK (Probelauf). Aufruf: docs/BEFEHLE.md §2 und §3 (vorher Backup).
-- Danach laden: WHO mit ci.loader.who.who, WB mit ci.loader.wb.wdi (beide erst trocken).
-- Unabhängige Kontrolle nach dem COMMIT: Abfrage am Dateiende (als Kommentar).
-- =====================================================================
\set ON_ERROR_STOP on
BEGIN;

CREATE TEMP TABLE neu_geschlecht (
    indicator_code text PRIMARY KEY,
    basis_code     text NOT NULL,
    name           text,
    geschlecht     text NOT NULL CHECK (geschlecht IN ('female', 'male')),
    description    text NOT NULL CHECK (length(description) <= 200),
    keywords       text[] NOT NULL
) ON COMMIT DROP;

INSERT INTO neu_geschlecht VALUES
    ('WB:SH.DYN.MORT.FE', 'WB:SH.DYN.MORT', 'Mortality rate, under-5, female (per 1,000 live births)', 'female',
     'Probability that a newborn girl dies before reaching age five, per 1,000 female live births.',
     ARRAY['girls', 'female', 'Mädchen', 'weiblich']),
    ('WB:SP.DYN.IMRT.FE.IN', 'WB:SP.DYN.IMRT.IN', 'Mortality rate, infant, female (per 1,000 live births)', 'female',
     'Number of female infants who die before their first birthday, per 1,000 female live births.',
     ARRAY['girls', 'female', 'Mädchen', 'weiblich']),
    ('WB:SH.STA.SUIC.FE.P5', 'WB:SH.STA.SUIC.P5', 'Suicide mortality rate, female (per 100,000 female population)', 'female',
     'Suicide deaths among the female population in a year, per 100,000 female population.',
     ARRAY['women', 'female', 'Frauen', 'weiblich']),
    ('WB:SH.DYN.MORT.MA', 'WB:SH.DYN.MORT', 'Mortality rate, under-5, male (per 1,000 live births)', 'male',
     'Probability that a newborn boy dies before reaching age five, per 1,000 male live births.',
     ARRAY['boys', 'male', 'Jungen', 'männlich']),
    ('WB:SP.DYN.IMRT.MA.IN', 'WB:SP.DYN.IMRT.IN', 'Mortality rate, infant, male (per 1,000 live births)', 'male',
     'Number of male infants who die before their first birthday, per 1,000 male live births.',
     ARRAY['boys', 'male', 'Jungen', 'männlich']),
    ('WB:SH.STA.SUIC.MA.P5', 'WB:SH.STA.SUIC.P5', 'Suicide mortality rate, male (per 100,000 male population)', 'male',
     'Suicide deaths among the male population in a year, per 100,000 male population.',
     ARRAY['men', 'male', 'Männer', 'männlich']),
    ('WHO:MDG_0000000001_SEX_FMLE', 'WHO:MDG_0000000001', NULL, 'female',
     'Probability that a girl dies before the first birthday, per 1,000 female live births.',
     ARRAY['girls', 'female', 'Mädchen', 'weiblich']),
    ('WHO:MDG_0000000001_SEX_MLE', 'WHO:MDG_0000000001', NULL, 'male',
     'Probability that a boy dies before the first birthday, per 1,000 male live births.',
     ARRAY['boys', 'male', 'Jungen', 'männlich']),
    ('WHO:MDG_0000000007_SEX_FMLE', 'WHO:MDG_0000000007', NULL, 'female',
     'Probability that a girl dies before age five, per 1,000 female live births.',
     ARRAY['girls', 'female', 'Mädchen', 'weiblich']),
    ('WHO:MDG_0000000007_SEX_MLE', 'WHO:MDG_0000000007', NULL, 'male',
     'Probability that a boy dies before age five, per 1,000 male live births.',
     ARRAY['boys', 'male', 'Jungen', 'männlich']),
    ('WHO:CHILDMORT5TO14_SEX_FMLE', 'WHO:CHILDMORT5TO14', NULL, 'female',
     'Probability that a girl aged five dies before age 15, per 1,000 girls aged five.',
     ARRAY['girls', 'female', 'Mädchen', 'weiblich']),
    ('WHO:CHILDMORT5TO14_SEX_MLE', 'WHO:CHILDMORT5TO14', NULL, 'male',
     'Probability that a boy aged five dies before age 15, per 1,000 boys aged five.',
     ARRAY['boys', 'male', 'Jungen', 'männlich']),
    ('WHO:NCD_BMI_30A_SEX_FMLE', 'WHO:NCD_BMI_30A', NULL, 'female',
     'Age-standardized share of women aged 18 and older with obesity (body mass index of 30 kg/m2 or higher).',
     ARRAY['women', 'female', 'Frauen', 'weiblich']),
    ('WHO:NCD_BMI_30A_SEX_MLE', 'WHO:NCD_BMI_30A', NULL, 'male',
     'Age-standardized share of men aged 18 and older with obesity (body mass index of 30 kg/m2 or higher).',
     ARRAY['men', 'male', 'Männer', 'männlich']),
    ('WHO:NCD_BMI_25A_SEX_FMLE', 'WHO:NCD_BMI_25A', NULL, 'female',
     'Age-standardized share of women aged 18 and older with overweight (body mass index of 25 kg/m2 or higher).',
     ARRAY['women', 'female', 'Frauen', 'weiblich']),
    ('WHO:NCD_BMI_25A_SEX_MLE', 'WHO:NCD_BMI_25A', NULL, 'male',
     'Age-standardized share of men aged 18 and older with overweight (body mass index of 25 kg/m2 or higher).',
     ARRAY['men', 'male', 'Männer', 'männlich']),
    ('WHO:NCD_BMI_18A_SEX_FMLE', 'WHO:NCD_BMI_18A', NULL, 'female',
     'Age-standardized share of women aged 18 and older with underweight (body mass index below 18.5 kg/m2).',
     ARRAY['women', 'female', 'Frauen', 'weiblich']),
    ('WHO:NCD_BMI_18A_SEX_MLE', 'WHO:NCD_BMI_18A', NULL, 'male',
     'Age-standardized share of men aged 18 and older with underweight (body mass index below 18.5 kg/m2).',
     ARRAY['men', 'male', 'Männer', 'männlich']),
    ('WHO:NCD_DIABETES_PREVALENCE_AGESTD_SEX_FMLE', 'WHO:NCD_DIABETES_PREVALENCE_AGESTD', NULL, 'female',
     'Age-standardized prevalence of diabetes among women aged 18 and older.',
     ARRAY['women', 'female', 'Frauen', 'weiblich']),
    ('WHO:NCD_DIABETES_PREVALENCE_AGESTD_SEX_MLE', 'WHO:NCD_DIABETES_PREVALENCE_AGESTD', NULL, 'male',
     'Age-standardized prevalence of diabetes among men aged 18 and older.',
     ARRAY['men', 'male', 'Männer', 'männlich']),
    ('WHO:NCD_DIABETES_TREATMENT_AGESTD_SEX_FMLE', 'WHO:NCD_DIABETES_TREATMENT_AGESTD', NULL, 'female',
     'Age-standardized share of women aged 30 and older with diabetes who take medication for it.',
     ARRAY['women', 'female', 'Frauen', 'weiblich']),
    ('WHO:NCD_DIABETES_TREATMENT_AGESTD_SEX_MLE', 'WHO:NCD_DIABETES_TREATMENT_AGESTD', NULL, 'male',
     'Age-standardized share of men aged 30 and older with diabetes who take medication for it.',
     ARRAY['men', 'male', 'Männer', 'männlich']),
    ('WHO:NCD_BMI_PLUS1C_SEX_FMLE', 'WHO:NCD_BMI_PLUS1C', NULL, 'female',
     'Share of girls aged 5 to 19 with overweight (BMI-for-age more than one standard deviation above the reference median).',
     ARRAY['girls', 'female', 'Mädchen', 'weiblich']),
    ('WHO:NCD_BMI_PLUS1C_SEX_MLE', 'WHO:NCD_BMI_PLUS1C', NULL, 'male',
     'Share of boys aged 5 to 19 with overweight (BMI-for-age more than one standard deviation above the reference median).',
     ARRAY['boys', 'male', 'Jungen', 'männlich']),
    ('WHO:NCD_BMI_MINUS2C_SEX_FMLE', 'WHO:NCD_BMI_MINUS2C', NULL, 'female',
     'Share of girls aged 5 to 19 with thinness (BMI-for-age more than two standard deviations below the reference median).',
     ARRAY['girls', 'female', 'Mädchen', 'weiblich']),
    ('WHO:NCD_BMI_MINUS2C_SEX_MLE', 'WHO:NCD_BMI_MINUS2C', NULL, 'male',
     'Share of boys aged 5 to 19 with thinness (BMI-for-age more than two standard deviations below the reference median).',
     ARRAY['boys', 'male', 'Jungen', 'männlich']),
    ('WHO:NCD_PAA_SEX_FMLE', 'WHO:NCD_PAA', NULL, 'female',
     'Age-standardized share of women aged 18 and older who do not reach the recommended level of physical activity.',
     ARRAY['women', 'female', 'Frauen', 'weiblich']),
    ('WHO:NCD_PAA_SEX_MLE', 'WHO:NCD_PAA', NULL, 'male',
     'Age-standardized share of men aged 18 and older who do not reach the recommended level of physical activity.',
     ARRAY['men', 'male', 'Männer', 'männlich']);

DO $$
DECLARE n_neu integer; n_basis integer; n_da integer; n_im integer; n_ind integer;
BEGIN
    SELECT count(*) INTO n_neu FROM neu_geschlecht;
    SELECT count(DISTINCT n.basis_code) INTO n_basis
      FROM neu_geschlecht n JOIN indicator_metadata m ON m.indicator_code = n.basis_code AND m.status = 'active';
    SELECT count(*) INTO n_da FROM indicator_metadata m JOIN neu_geschlecht n USING (indicator_code);
    SELECT count(*) INTO n_ind FROM indicators i JOIN neu_geschlecht n USING (indicator_code);
    SELECT count(*) INTO n_im FROM indicator_metadata;
    RAISE NOTICE 'Vorher: indicator_metadata % Zeilen; neue Codes % (erwartet 28); aktive Gesamtcodes % (erwartet 14); schon vorhanden % (erwartet 0); Werte zu den neuen Codes % (erwartet 0)',
        n_im, n_neu, n_basis, n_da, n_ind;
    IF n_neu <> 28 OR n_basis <> 14 OR n_da <> 0 OR n_ind <> 0 THEN
        RAISE EXCEPTION 'Vorher-Kontrolle verletzt – Bestand geändert, Abbruch';
    END IF;
END $$;

-- Laut: Texte vom Gesamtcode, die auf beide Geschlechter oder einen Gesamtwert verweisen
DO $$
DECLARE r record;
BEGIN
    FOR r IN SELECT DISTINCT m.indicator_code, t.feld, t.text
               FROM neu_geschlecht n JOIN indicator_metadata m ON m.indicator_code = n.basis_code
               CROSS JOIN LATERAL (
                   SELECT 'key_info' AS feld, k AS text FROM unnest(m.key_info) k
                   UNION ALL SELECT 'producer_definition', m.producer_definition
                   UNION ALL SELECT 'unit', m.unit) t
              WHERE t.text ~* '(both sexes|btsx|total population|\mtotal\M)'
    LOOP
        RAISE NOTICE 'PRÜFEN: % · % übernimmt „%“', r.indicator_code, r.feld, r.text;
    END LOOP;
END $$;

INSERT INTO indicator_metadata (
    indicator_code, name, description, keywords,
    unit, source_id, category, domain, dimension, direction, scale_type, scale_min, scale_max,
    data_origin, temporal_type, reference, loader_script, key_info, producer_definition, value_labels, status)
SELECT n.indicator_code,
       COALESCE(n.name, m.name || ', ' || n.geschlecht),
       n.description, n.keywords,
       m.unit, m.source_id, m.category, m.domain, m.dimension, m.direction, m.scale_type, m.scale_min, m.scale_max,
       m.data_origin, m.temporal_type, m.reference, m.loader_script,
       -- key_info: „for both sexes“ des Gesamtcodes wird zu „for females“/„for males“ (Probelauf 06.12.: 11 WHO-Codes)
       CASE WHEN m.key_info IS NULL THEN NULL ELSE ARRAY(
           SELECT replace(u.k, 'for both sexes', 'for ' || CASE n.geschlecht WHEN 'female' THEN 'females' ELSE 'males' END)
             FROM unnest(m.key_info) WITH ORDINALITY AS u(k, o) ORDER BY u.o) END,
       m.producer_definition, m.value_labels,
       'active'
  FROM neu_geschlecht n
  JOIN indicator_metadata m ON m.indicator_code = n.basis_code AND m.status = 'active'
 WHERE NOT EXISTS (SELECT 1 FROM indicator_metadata x WHERE x.indicator_code = n.indicator_code);

DO $$
DECLARE n integer; n_lang integer; n_beide integer;
BEGIN
    SELECT count(*) INTO n FROM indicator_metadata m JOIN neu_geschlecht g USING (indicator_code);
    SELECT count(*) INTO n_lang FROM indicator_metadata m JOIN neu_geschlecht g USING (indicator_code)
     WHERE length(m.name) > 200;
    SELECT count(*) INTO n_beide FROM indicator_metadata m JOIN neu_geschlecht g USING (indicator_code)
     WHERE array_to_string(m.key_info, ' ') ~* 'both sexes';
    RAISE NOTICE 'Nachher: neue Codes in indicator_metadata % (erwartet 28), Name über 200 Zeichen % (erwartet 0), key_info mit „both sexes“ % (erwartet 0)', n, n_lang, n_beide;
    IF n <> 28 OR n_lang <> 0 OR n_beide <> 0 THEN RAISE EXCEPTION 'Nachher-Kontrolle verletzt – Abbruch'; END IF;
END $$;

SELECT m.indicator_code, g.basis_code, m.name, m.unit, m.direction, m.scale_type, m.temporal_type, m.key_info
  FROM indicator_metadata m JOIN neu_geschlecht g USING (indicator_code)
 ORDER BY g.basis_code, m.indicator_code;

\if :{?ausfuehren}
  COMMIT;
  \echo 'COMMIT ausgeführt'
\else
  ROLLBACK;
  \echo 'ROLLBACK (Probelauf). Mit -v ausfuehren=1 ausführen.'
\endif

-- Kontrolle nach dem COMMIT (lesend, erwartet 28 Zeilen, 14 Gesamtcodes mit je female und male):
-- SELECT regexp_replace(indicator_code, '(\.(FE|MA)(?=\.|$)|_SEX_(FMLE|MLE)$)', '') AS gesamt,
--        count(*) FILTER (WHERE indicator_code ~ '(\.FE(\.|$)|_SEX_FMLE$)') AS female,
--        count(*) FILTER (WHERE indicator_code ~ '(\.MA(\.|$)|_SEX_MLE$)') AS male
--   FROM indicator_metadata
--  WHERE added_at::date >= DATE '2026-12-06'
--    AND indicator_code ~ '(\.(FE|MA)(\.|$)|_SEX_(FMLE|MLE)$)'
--  GROUP BY 1 ORDER BY 1;
