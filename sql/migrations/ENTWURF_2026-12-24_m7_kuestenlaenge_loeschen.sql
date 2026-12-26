-- =====================================================================
-- ENTWURF (Claude, 24.12.2026) – DB 1.5, M7: falsche Küstenlängen löschen (CI-191)
-- NICHT ausgeführt. LÖSCHT WERTE. Julian am 23.12.2026: „danach können wir den punkt schließen und bescheid geben, dass diese daten gelöscht werden“.
-- Liste der 212 Werte vorgelegt und bestätigt am 24.12.2026 (Karte: „Ja, am 29.12. nach M6“). Nur Julian startet, nach Backup.
--
-- LESEKARTE: Gelöscht werden alle 212 Werte von SAMAYO:coastline_km, sonst nichts.
--   Grund: Die Quelle liest Tausendertrennzeichen als Komma (Deutschland 2,389 statt 2.389 km). Richtige und falsche Werte sind gemischt
--   und nicht per Regel zu trennen, deshalb gehen alle, auch die richtigen (z. B. Albanien 362 km und die Nullen der Binnenländer).
--   Der Code ist seit 02.12. deprecated und in keinem Konzept verknüpft. Sein Eintrag in indicator_metadata bleibt stehen.
--   known_issue 129 wird auf fixed gesetzt und erklärt, warum der Code leer ist.
-- Rückweg: Die Tabelle soll unten enthält alle 212 Werte (time_period 'static', obs_status 'A', source_id 132), dazu das Backup davor
--   und die Rohdatei data/reference/samayo_coastline.json (Mac, bleibt).
-- Damit die Werte nicht zurückkommen: src/ci/loader/samayo/fakten.py ist gesperrt; beim Umbau den Code dort herausnehmen (Zeilen 10, 40, 91, 167).
-- Ohne -v ausfuehren=1 endet die Datei mit ROLLBACK (Probelauf). Aufruf und Backup: docs/BEFEHLE.md §2 und §3.
-- =====================================================================
\set ON_ERROR_STOP on
BEGIN;

CREATE TEMP TABLE soll (iso3 text PRIMARY KEY, value numeric NOT NULL) ON COMMIT DROP;
INSERT INTO soll VALUES
('ABW',68.5), ('AFG',0), ('AGO',1.6), ('AIA',61), ('ALB',362), ('AND',0), ('ARE',1.318), ('ARG',4.989), ('ARM',0), ('ASM',116),
('ATA',17.968), ('ATG',153), ('AUS',25.76), ('AUT',0), ('AZE',0), ('BDI',0), ('BEL',66.5), ('BEN',121), ('BFA',0), ('BGD',580),
('BGR',354), ('BHR',161), ('BIH',20), ('BLR',0), ('BLZ',386), ('BMU',103), ('BOL',0), ('BRA',7.491), ('BRB',97), ('BRN',161),
('BTN',0), ('BVT',29.6), ('BWA',0), ('CAF',0), ('CAN',202.08), ('CCK',26), ('CHE',0), ('CHL',6.435), ('CHN',14.5), ('CIV',515),
('CMR',402), ('COK',120), ('COL',3.208), ('COM',340), ('CPV',965), ('CRI',1.29), ('CUB',3.735), ('CXR',138.9), ('CYM',160), ('CYP',648),
('CZE',0), ('DEU',2.389), ('DJI',314), ('DMA',148), ('DNK',7.314), ('DOM',1.288), ('DZA',998), ('ECU',2.237), ('EGY',2.45), ('ERI',2.234),
('ESH',1.11), ('ESP',4.964), ('EST',3.794), ('ETH',0), ('FIN',1.25), ('FLK',1.288), ('FRO',1.117), ('FSM',6.112), ('GAB',885), ('GEO',310),
('GHA',539), ('GIB',12), ('GIN',320), ('GLP',581), ('GMB',80), ('GNB',350), ('GNQ',296), ('GRC',13.676), ('GRD',121), ('GRL',44.087),
('GTM',400), ('GUF',763), ('GUM',125.5), ('GUY',459), ('HKG',733), ('HMD',101.9), ('HND',832), ('HRV',6.268), ('HTI',1.771), ('HUN',0),
('IDN',54.716), ('IND',7), ('IOT',698), ('IRL',1.448), ('IRN',3.294), ('IRQ',58), ('ISL',4.97), ('ISR',273), ('ITA',7.6), ('JAM',1.022),
('JOR',26), ('JPN',29.751), ('KEN',536), ('KGZ',0), ('KHM',443), ('KIR',1.143), ('KNA',135), ('KWT',499), ('LAO',0), ('LBN',225),
('LBR',579), ('LCA',158), ('LIE',0), ('LSO',0), ('LTU',90), ('LUX',0), ('LVA',498), ('MAR',1.835), ('MCO',4.1), ('MDA',0),
('MDG',4.828), ('MDV',644), ('MEX',9.33), ('MHL',370.4), ('MLI',0), ('MLT',252.81), ('MNG',0), ('MNP',1.482), ('MOZ',2.47), ('MRT',754),
('MSR',40), ('MTQ',369), ('MUS',177), ('MWI',0), ('MYS',4.675), ('NAM',1.572), ('NCL',2.254), ('NER',0), ('NFK',32), ('NGA',853),
('NIC',910), ('NIU',64), ('NLD',451), ('NOR',25.148), ('NPL',0), ('NRU',30), ('NZL',15.134), ('OMN',2.092), ('PAK',1.046), ('PAN',2.49),
('PER',2.414), ('PHL',36.289), ('PLW',1.519), ('PNG',5.152), ('POL',440), ('PRI',501), ('PRT',1.793), ('PRY',0), ('PYF',2.525), ('QAT',563),
('REU',219), ('ROU',225), ('RWA',0), ('SAU',2.64), ('SDN',853), ('SEN',531), ('SGP',193), ('SGS',0), ('SLB',5.313), ('SLE',402),
('SLV',307), ('SMR',0), ('SOM',3.333), ('SPM',120), ('SRB',199), ('SSD',0), ('STP',209), ('SUR',386), ('SVK',0), ('SVN',46.6),
('SWE',3.218), ('SWZ',0), ('SYC',491), ('SYR',193), ('TCA',389), ('TCD',0), ('TGO',56), ('THA',3.219), ('TJK',0), ('TKL',101),
('TKM',0), ('TON',419), ('TTO',362), ('TUN',1.148), ('TUR',7.2), ('TUV',24), ('TZA',1.424), ('UGA',0), ('UKR',2.782), ('URY',660),
('USA',19.924), ('UZB',0), ('VCT',84), ('VEN',2.8), ('VNM',3.444), ('VUT',2.528), ('WLF',129), ('WSM',403), ('YEM',1.906), ('ZAF',2.798),
('ZMB',0), ('ZWE',0);

-- weg = die Zeilen, die gelöscht werden, über die Liste bestimmt (Land UND Wert müssen passen)
CREATE TEMP TABLE weg ON COMMIT DROP AS
SELECT i.id, soll.iso3, i.value
FROM soll JOIN countries c ON c.iso_code_3 = soll.iso3
JOIN indicators i ON i.iso_numeric = c.iso_numeric AND i.indicator_code = 'SAMAYO:coastline_km' AND i.time_period = 'static'
WHERE i.value::numeric = soll.value AND i.obs_status = 'A' AND i.source_id = 132;

DO $$
DECLARE n integer;
BEGIN
    SELECT count(*) INTO n FROM weg;
    IF n <> 212 THEN RAISE EXCEPTION 'Vorher: % Zeilen passen zur Liste statt 212 (schon gelaufen?) – Abbruch', n; END IF;
    SELECT count(*) INTO n FROM indicators WHERE indicator_code = 'SAMAYO:coastline_km';
    IF n <> 212 THEN RAISE EXCEPTION 'Vorher: der Code hat % Werte statt 212, Liste unvollständig – Abbruch', n; END IF;
    SELECT count(*) INTO n FROM indicator_metadata WHERE indicator_code = 'SAMAYO:coastline_km' AND status = 'deprecated';
    IF n <> 1 THEN RAISE EXCEPTION 'Vorher: Code ist nicht deprecated – Abbruch'; END IF;
    SELECT count(*) INTO n FROM known_issues WHERE id = 129 AND indicator_code = 'SAMAYO:coastline_km' AND decision = 'accepted';
    IF n <> 1 THEN RAISE EXCEPTION 'Vorher: known_issue 129 ist nicht wie erwartet – Abbruch'; END IF;
    SELECT count(*) INTO n FROM indicators;
    PERFORM set_config('m7.werte', n::text, true);
    PERFORM set_config('m7.issues', (SELECT count(*) FROM known_issues)::text, true);
    RAISE NOTICE 'Kontrolle vorher ok: 212 Zeilen, Werte gesamt %', n;
END $$;

\echo 'Kontrollländer unter den Zeilen, die gelöscht werden:'
SELECT iso3, value FROM weg WHERE iso3 IN ('BOL','DEU','USA','JPN','NGA','IRQ','MDV','TUV','CHN','PER','COL','ARG','MEX') ORDER BY iso3;

DELETE FROM indicators i USING weg WHERE i.id = weg.id;

UPDATE known_issues
SET title = 'SAMAYO: coastline_km removed, values wrong in source',
    description = 'Origin: source. The file samayo/country-json (country-by-coastline.json) stores the thousands separator as a decimal point: Germany 2.389 instead of 2,389 km, Canada 202.08 instead of 202,080 km, India 7 instead of 7,000 km. '
   || 'Some values are correct (Albania 362 km, Monaco 4.1 km), so right and wrong values cannot be separated by a rule. The file on GitHub was unchanged on 2 Dec 2026. '
   || 'All 212 values were therefore deleted for DB 1.5. The code stays in indicator_metadata as deprecated and has no values. '
   || 'The loader src/ci/loader/samayo/fakten.py is blocked and must drop this code when it is rebuilt. A replacement needs another source.',
    decision = 'fixed', decided_by = 'julian', resolved_at = now()
WHERE id = 129;

DO $$
DECLARE n integer;
BEGIN
    SELECT count(*) INTO n FROM indicators;
    IF n <> current_setting('m7.werte')::integer - 212 THEN RAISE EXCEPTION 'Nachher: % Werte, erwartet vorher - 212 – Abbruch', n; END IF;
    SELECT count(*) INTO n FROM indicators WHERE indicator_code = 'SAMAYO:coastline_km';
    IF n <> 0 THEN RAISE EXCEPTION 'Nachher: noch % Werte im Code – Abbruch', n; END IF;
    SELECT count(*) INTO n FROM known_issues WHERE id = 129 AND decision = 'fixed' AND description LIKE 'Origin: source.%';
    IF n <> 1 THEN RAISE EXCEPTION 'Nachher: known_issue 129 nicht angepasst – Abbruch'; END IF;
    SELECT count(*) INTO n FROM known_issues;
    IF n <> current_setting('m7.issues')::integer THEN RAISE EXCEPTION 'Nachher: Zahl der known_issues verändert – Abbruch'; END IF;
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
--   scripts/db_lesen.sh "SELECT count(*) FROM indicators WHERE indicator_code = 'SAMAYO:coastline_km';"
