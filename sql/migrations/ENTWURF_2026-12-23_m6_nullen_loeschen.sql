-- =====================================================================
-- ENTWURF (Claude, 23.12.2026) – DB 1.5, M6: 442 falsche Nullen löschen
-- NICHT ausgeführt. LÖSCHT WERTE. Von Julian bestätigt am 23.12.2026 (Karte: „Ja, diese 442 löschen“). Nur Julian startet, am 29.12., nach M5 und Backup.
--
-- LESEKARTE: In zehn Codes steht 0, wo die Quelle keinen Wert hat. Gelöscht werden genau diese 442 Zeilen, sonst nichts.
--   Weltbank, 278 Zeilen: Sektoranteile Brasilien 1960 bis 1977/78/80 und Venezuela 1991–2011, Verarbeitung Kongo (DR) 1991;
--                         Investitionen Äthiopien 1981–2010, Venezuela 1991–2011, Angola 1985–1990, Kongo (DR) 1991
--   WID, 164 Zeilen:      CO₂-Fußabdruck Taiwan 1995–2019, Nordkorea 1980–1994, Namibia 1990 (je vier Codes)
--   Diese 442 sind ALLE Nullen der zehn Codes, eine echte 0 ist dort nicht dabei.
-- Einzelliste: /mnt/project-files/datenqualitaet/2026-12-23_einzelwerte.xlsx, Blatt „1 Nullen WB und WID“.
-- Rückweg: Alle Zeilen hatten value 0 und obs_status 'A'. Die Tabelle unten (Land, Jahre) reicht zum Wiederherstellen, dazu das Backup davor.
-- Damit die Nullen nicht zurückkommen: src/ci/loader/wb/wdi.py überspringt sie (NULL_HEISST_FEHLT); wid.py ist gesperrt, Regel in CI-110.
-- Ohne -v ausfuehren=1 endet die Datei mit ROLLBACK (Probelauf). Aufruf und Backup: docs/BEFEHLE.md §2 und §3.
-- =====================================================================
\set ON_ERROR_STOP on
BEGIN;

CREATE TEMP TABLE soll (indicator_code text, iso3 text, von integer, bis integer) ON COMMIT DROP;
INSERT INTO soll VALUES
('WB:NE.GDI.TOTL.CD','AGO',1985,1990), ('WB:NE.GDI.TOTL.CD','COD',1991,1991), ('WB:NE.GDI.TOTL.CD','ETH',1981,2010), ('WB:NE.GDI.TOTL.CD','VEN',1991,2011),
('WB:NE.GDI.TOTL.ZS','AGO',1985,1990), ('WB:NE.GDI.TOTL.ZS','COD',1991,1991), ('WB:NE.GDI.TOTL.ZS','ETH',1981,2010), ('WB:NE.GDI.TOTL.ZS','VEN',1991,2011),
('WB:NV.AGR.TOTL.ZS','BRA',1960,1980), ('WB:NV.AGR.TOTL.ZS','VEN',1991,2011),
('WB:NV.IND.MANF.ZS','BRA',1960,1978), ('WB:NV.IND.MANF.ZS','COD',1991,1991), ('WB:NV.IND.MANF.ZS','VEN',1991,2011),
('WB:NV.IND.TOTL.ZS','BRA',1960,1978), ('WB:NV.IND.TOTL.ZS','VEN',1991,2011),
('WB:NV.SRV.TOTL.ZS','BRA',1960,1977), ('WB:NV.SRV.TOTL.ZS','VEN',1991,2011);
INSERT INTO soll SELECT 'WID:lpfghgi999:' || p, l.iso3, l.von, l.bis
FROM unnest(ARRAY['p0p100','p0p50','p90p100','p99p100']) p, (VALUES ('NAM',1990,1990), ('PRK',1980,1994), ('TWN',1995,2019)) l(iso3, von, bis);

-- weg = die Zeilen, die gelöscht werden, über die Liste bestimmt (nicht über „alles, was 0 ist“)
CREATE TEMP TABLE weg ON COMMIT DROP AS
SELECT i.id, i.indicator_code, c.iso_code_3 AS iso3, i.time_period::integer AS jahr, i.value, i.obs_status
FROM soll JOIN countries c ON c.iso_code_3 = soll.iso3
JOIN indicators i ON i.indicator_code = soll.indicator_code AND i.iso_numeric = c.iso_numeric AND i.time_period::integer BETWEEN soll.von AND soll.bis;

DO $$
DECLARE n integer;
BEGIN
    SELECT count(*) INTO n FROM weg;
    IF n <> 442 THEN RAISE EXCEPTION 'Vorher: % Zeilen gefunden statt 442 (schon gelaufen?) – Abbruch', n; END IF;
    SELECT count(*) INTO n FROM weg WHERE value IS DISTINCT FROM 0 OR obs_status IS DISTINCT FROM 'A';
    IF n <> 0 THEN RAISE EXCEPTION 'Vorher: % Zeilen sind nicht 0 oder nicht Status A – Abbruch', n; END IF;
    SELECT count(*) INTO n FROM indicators WHERE value = 0 AND indicator_code IN (SELECT indicator_code FROM soll);
    IF n <> 442 THEN RAISE EXCEPTION 'Vorher: % Nullen in den zehn Codes statt 442, Liste unvollständig – Abbruch', n; END IF;
    SELECT count(*) INTO n FROM indicators;
    PERFORM set_config('m6.werte', n::text, true);
    RAISE NOTICE 'Kontrolle vorher ok: 442 Zeilen, alle 0, Werte gesamt %', n;
END $$;

\echo 'Diese Zeilen werden gelöscht:'
SELECT indicator_code, iso3, min(jahr) AS von, max(jahr) AS bis, count(*) AS zeilen FROM weg GROUP BY 1, 2 ORDER BY 1, 2;

DELETE FROM indicators i USING weg WHERE i.id = weg.id;

INSERT INTO known_issues (scope, title, description, decision, decided_by, resolved_at)
VALUES ('database',
 'WB and WID: 442 zero values that meant "no data" were removed',
 'Origin: source. All 442 zeros are in the World Bank API files of 2026-12-06 and in the WID file (checked 2026-12-23). In ten codes the source files contain 0 where no value exists: WB:NV.AGR.TOTL.ZS, WB:NV.IND.TOTL.ZS, WB:NV.IND.MANF.ZS, WB:NV.SRV.TOTL.ZS (Brazil 1960 to at most 1980, Venezuela 1991-2011, manufacturing also DR Congo 1991), WB:NE.GDI.TOTL.CD and WB:NE.GDI.TOTL.ZS (Ethiopia 1981-2010, Venezuela 1991-2011, Angola 1985-1990, DR Congo 1991) '
 || 'and WID:lpfghgi999 p0p100, p0p50, p90p100, p99p100 (Taiwan 1995-2019, North Korea 1980-1994, Namibia 1990). A whole economy without agriculture, industry or investment is impossible, and these were all zeros in the ten codes. 278 World Bank and 164 WID rows were deleted. '
 || 'src/ci/loader/wb/wdi.py treats an exact 0 in the six World Bank codes as missing; the WID loader is blocked and must get the same rule when it is rebuilt (CI-110).',
 'fixed', 'julian', now());

DO $$
DECLARE n integer;
BEGIN
    SELECT count(*) INTO n FROM indicators;
    IF n <> current_setting('m6.werte')::integer - 442 THEN RAISE EXCEPTION 'Nachher: % Werte, erwartet vorher - 442 – Abbruch', n; END IF;
    SELECT count(*) INTO n FROM indicators WHERE value = 0 AND indicator_code IN (SELECT indicator_code FROM soll);
    IF n <> 0 THEN RAISE EXCEPTION 'Nachher: noch % Nullen in den zehn Codes – Abbruch', n; END IF;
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
--   scripts/db_lesen.sh "SELECT count(*) FROM indicators WHERE value = 0 AND (indicator_code IN ('WB:NE.GDI.TOTL.CD','WB:NE.GDI.TOTL.ZS','WB:NV.AGR.TOTL.ZS','WB:NV.IND.MANF.ZS','WB:NV.IND.TOTL.ZS','WB:NV.SRV.TOTL.ZS') OR indicator_code LIKE 'WID:lpfghgi999:%');"
