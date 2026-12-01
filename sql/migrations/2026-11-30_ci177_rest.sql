-- =====================================================================
-- ENTWURF (Claude, 30.11.2026) – CI-177 Rest: known_issues nach dem Neuladen von HENLEY, TI, WHR, GITOC, FSI, KOF
-- (FH ist seit 29.11. neu geladen). Ersetzt die drei Entwürfe vom 25.11. (…_ci177_pilot_fh_henley, …_ti_whr,
-- …_gitoc_fsi_kof), die das alte Muster (COMMIT am Ende), alte Pfade und – im Pilot – einen Block (A) hatten,
-- der die am 29.11. vom Sekretär beschriebenen und von Julian freigegebenen FH:STATUS-Metadaten überschrieben hätte.
-- Block (A) entfällt deshalb ersatzlos.
--
-- Ohne -v ausfuehren=1 endet die Datei mit ROLLBACK (Probelauf). Aufruf: docs/BEFEHLE.md §2 und §3,
-- Ablauf: reports/ENTWURF_2026-11-30_v1_plan.md, Block 1.
-- Erst NACH den sechs Loadern mit --schreiben ausführen. Kontrollzahlen = Trockenläufe 25.11. an der Wegwerf-DB
-- (CHAT_DOCUMENTATION_2026-11-25_Nachtschicht_CI177, Abschnitt 1). Zeigt ein Trockenlauf am 30.11. andere Zahlen:
-- NICHT schreiben, Ausgabe an Claude, die Sollwerte hier werden angepasst.
--
-- Inhalt: 7 known_issues (Nr. 33, 34, 36, 39, 41, 43, 44) von to_fix auf fixed, je gebunden an id, Titel und
-- decision = 'to_fix'. Dazu, falls noch nicht vorhanden, 1 known_issue WHR:health (Methode, accepted).
-- Löscht nichts. Werte ändern nur die Loader (DO UPDATE: TI 13 × Serbien, WHR 4 × Mali – Korrekturen, im Trockenlauf gelistet).
-- =====================================================================
\set ON_ERROR_STOP on
BEGIN;

-- Kontrolle vorher: Stand nach den Loadern
DO $$
DECLARE
    soll jsonb := jsonb_build_object(
        'fh_pr',          9271,
        'fh_cl',          9271,
        'fh_status',      9271,
        'fh_nga',         156,     -- 52 Ausgaben × 3 Codes
        'fh_srb',         57,      -- 2006–2024 × 3 Codes
        'henley',         792,
        'henley_srb_swz', 8,
        'ti',             2480,
        'ti_nga',         14,      -- 2012–2025
        'ti_srb_2024',    35,      -- Wert, nicht Anzahl (Kosovo hatte 44)
        'whr',            8137,
        'whr_mli_2011',   3967,    -- Mali life_evaluation 2011 × 1000 (Somaliland hatte 4691)
        'gitoc',          9650,
        'fsi',            2327,
        'kof',            88164,
        'kof_neu5',       1874,    -- COD, ROU, TLS, AND, PSE
        'ki_offen',       7        -- die 7 Einträge dieser Datei stehen noch auf to_fix
    );
    ist jsonb;
    k text;
BEGIN
    SELECT jsonb_build_object(
        'fh_pr',     (SELECT count(*) FROM indicators WHERE indicator_code = 'FH:PR'),
        'fh_cl',     (SELECT count(*) FROM indicators WHERE indicator_code = 'FH:CL'),
        'fh_status', (SELECT count(*) FROM indicators WHERE indicator_code = 'FH:STATUS'),
        'fh_nga',    (SELECT count(*) FROM indicators WHERE indicator_code LIKE 'FH:%' AND iso_numeric = '566'),
        'fh_srb',    (SELECT count(*) FROM indicators WHERE indicator_code LIKE 'FH:%' AND iso_numeric = '688'),
        'henley',    (SELECT count(*) FROM indicators WHERE indicator_code LIKE 'HENLEY:%'),
        'henley_srb_swz', (SELECT count(*) FROM indicators WHERE indicator_code LIKE 'HENLEY:%' AND iso_numeric IN ('688','748')),
        'ti',        (SELECT count(*) FROM indicators WHERE indicator_code = 'TI:CPI'),
        'ti_nga',    (SELECT count(*) FROM indicators WHERE indicator_code = 'TI:CPI' AND iso_numeric = '566'),
        'ti_srb_2024', (SELECT value::int FROM indicators WHERE indicator_code = 'TI:CPI' AND iso_numeric = '688' AND time_period = '2024'),
        'whr',       (SELECT count(*) FROM indicators WHERE indicator_code LIKE 'WHR:%'),
        'whr_mli_2011', (SELECT round(value * 1000)::int FROM indicators WHERE indicator_code = 'WHR:life_evaluation' AND iso_numeric = '466' AND time_period = '2011'),
        'gitoc',     (SELECT count(*) FROM indicators WHERE indicator_code LIKE 'GITOC:%'),
        'fsi',       (SELECT count(*) FROM indicators WHERE indicator_code LIKE 'FSI:%'),
        'kof',       (SELECT count(*) FROM indicators WHERE indicator_code LIKE 'KOF:%'),
        'kof_neu5',  (SELECT count(*) FROM indicators i JOIN countries c USING (iso_numeric)
                       WHERE i.indicator_code LIKE 'KOF:%' AND c.iso_code_3 IN ('COD','ROU','TLS','AND','PSE')),
        'ki_offen',  (SELECT count(*) FROM known_issues WHERE id IN (33, 34, 36, 39, 41, 43, 44) AND decision = 'to_fix')
    ) INTO ist;
    FOR k IN SELECT jsonb_object_keys(soll) LOOP
        IF (ist ->> k)::bigint IS DISTINCT FROM (soll ->> k)::bigint THEN
            RAISE EXCEPTION 'Kontrolle vorher: % ist %, soll % – Abbruch, nichts geändert', k, ist ->> k, soll ->> k;
        END IF;
    END LOOP;
    RAISE NOTICE 'Kontrolle vorher ok: %', ist;
END $$;

-- known_issues auf fixed, je an id + Titel + to_fix gebunden (läuft nicht doppelt)
UPDATE known_issues SET decision = 'fixed', resolved_at = now(),
       description = description || ' — FIXED 2026-11-29 (CI-177): reloaded with src/ci/loader/fh.py and the country list src/ci/gemeinsam/laender/listen/FH.csv; Nigeria 1972–2024 and Serbia 2006–2024 loaded, report years 1982–1989 with their end year. Kosovo stays discarded (see known_issue on Kosovo).'
 WHERE id = 34 AND decision = 'to_fix'
   AND title = 'CI-172 FH: Nigeria ohne Werte, Serbien ab 2009 ohne Werte (waren Niger bzw. Kosovo)';

UPDATE known_issues SET decision = 'fixed', resolved_at = now(),
       description = description || ' — FIXED 2026-11-30 (CI-177): reloaded with src/ci/loader/henley.py (list HENLEY.csv); Serbia and Eswatini (Swaziland) loaded. Kosovo stays discarded.'
 WHERE id = 36 AND decision = 'to_fix'
   AND title = 'CI-172 HENLEY: Serbien ohne Werte (waren Kosovo), Eswatini fehlt';

UPDATE known_issues SET decision = 'fixed', resolved_at = now(),
       description = description || ' — FIXED 2026-11-30 (CI-177): reloaded with src/ci/loader/ti.py from CPI2025_Results.xlsx (ISO3 column of the source, list TI.csv); Nigeria 2012–2025 loaded, 2025 added. Found and corrected on the way: Serbia 2012–2024 carried the values of Kosovo (13 values, old fuzzy matching). Kosovo stays discarded.'
 WHERE id = 33 AND decision = 'to_fix'
   AND title = 'CI-172 TI:CPI: Nigeria 2012–2024 ohne Werte (Werte waren Niger)';

UPDATE known_issues SET decision = 'fixed', resolved_at = now(),
       description = description || ' — FIXED 2026-11-30 (CI-177): reloaded with src/ci/loader/whr.py without substring matching (list WHR.csv); DR Congo, Republic of the Congo and Cyprus from the file. Found and corrected on the way: Mali 2011/2012/2014/2015 (life_evaluation) carried the values of "Somaliland region" ("mali" in "somaliland"). Northern Cyprus, Somaliland and Kosovo are discarded.'
 WHERE id = 39 AND decision = 'to_fix'
   AND title = 'CI-172 WHR: DR Kongo trug Werte der Republik Kongo, Zypern teils Nordzypern';

UPDATE known_issues SET decision = 'fixed', resolved_at = now(),
       description = description || ' — FIXED 2026-11-30 (CI-177): reloaded with src/ci/loader/kof.py via ISO3 with list KOF.csv (old codes zar, rom, tmp, ado, wbg); 1,874 values added.'
 WHERE id = 41 AND decision = 'to_fix'
   AND title = 'CI-172 KOF: DR Kongo, Rumänien, Timor-Leste, Andorra, Palästina ohne Werte';

UPDATE known_issues SET decision = 'fixed', resolved_at = now(),
       description = description || ' — FIXED 2026-11-30 (CI-177): reloaded with src/ci/loader/fsi.py (list FSI.csv); 6 countries × 13 codes added. The file still covers 2022 only.'
 WHERE id = 43 AND decision = 'to_fix'
   AND title = 'CI-172 FSI: 6 Länder nicht zugeordnet (Backlog #140)';

UPDATE known_issues SET decision = 'fixed', resolved_at = now(),
       description = description || ' — FIXED 2026-11-30 (CI-177, #140, #151): reloaded with src/ci/loader/gitoc.py (list GITOC.csv incl. the comma spellings of 2023, columns per edition); 1,540 values added. 19 further CSV columns are still not loaded (#151, after v1.0).'
 WHERE id = 44 AND decision = 'to_fix'
   AND title = 'CI-172 GITOC: Länder nicht zugeordnet (Backlog #140)';

-- WHR:health: je Jahr ein Wert 0 ist Methode (Befund 15.11., geklärt 25.11.). Nur anlegen, wenn es ihn noch nicht gibt.
INSERT INTO known_issues (scope, source_id, indicator_code, title, description, decision)
SELECT 'indicator', (SELECT id FROM sources WHERE short_code = 'WHR'), 'WHR:health',
       'WHR:health: one value of 0 per year (reference country of the decomposition)',
       'The "Explained by" components of the World Happiness Report measure the contribution of a factor relative to the country with the lowest value (Dystopia benchmark). That country therefore gets exactly 0, e.g. Lesotho 2021 and 2023–2025, Mozambique 2022, Chad 2020, Central African Republic 2019. Checked against WHR26_Data_Figure_2.1.xlsx (2026-11-25). Applies to all WHR components.',
       'accepted'
 WHERE NOT EXISTS (SELECT 1 FROM known_issues WHERE indicator_code = 'WHR:health');

-- Kontrolle nachher
DO $$
DECLARE n integer;
BEGIN
    SELECT count(*) INTO n FROM known_issues WHERE id IN (33, 34, 36, 39, 41, 43, 44) AND decision = 'fixed';
    IF n <> 7 THEN RAISE EXCEPTION 'Kontrolle nachher: % von 7 auf fixed – Abbruch', n; END IF;
    SELECT count(*) INTO n FROM known_issues WHERE indicator_code = 'WHR:health';
    IF n <> 1 THEN RAISE EXCEPTION 'Kontrolle nachher: % known_issues zu WHR:health, erwartet 1', n; END IF;
    SELECT count(*) INTO n FROM known_issues WHERE decision = 'to_fix';
    RAISE NOTICE 'Kontrolle nachher ok. known_issues mit to_fix jetzt: % (erwartet 5: Nr. 37, 38, 40, 42, 45)', n;
END $$;

\if :{?ausfuehren}
COMMIT;
\echo 'COMMIT ausgeführt.'
\else
ROLLBACK;
\echo 'Probelauf: ROLLBACK. Zum Ausführen: -v ausfuehren=1'
\endif

-- Unabhängige Abfrage danach (Shell):
--   psql -d country_intelligence -X -P pager=off -c "SELECT id, decision, resolved_at::date, left(title, 70) AS titel FROM known_issues WHERE title LIKE 'CI-172%' ORDER BY id;"
