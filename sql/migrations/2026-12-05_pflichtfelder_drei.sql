-- =====================================================================
-- ENTWURF (Claude, 05.12.2026) – Drei aktive Indikatoren mit leeren Pflichtfeldern füllen. Noch NICHT von Julian freigegeben.
-- Grund: reports/suche/2026-12-03_datenkontrolle_deepdive.md, Abschnitt 3, Zeile 6 (Plan 03.12., Schritt 3).
-- Abfrage 05.12.: Nur diese drei aktiven Codes haben direction, scale_type oder temporal_type leer.
-- Werte nach dem Vorbild der Geschwister-Codes (gleiche Größe, andere Quelle bzw. gleiche WB-Familie):
--   SIPRI:milex_gdp        direction neutral, scale_type percent, temporal_type annual, scale_min 0
--                          wie WB:MS.MIL.XPND.GD.ZS (Weitergabe der SIPRI-Zahl). scale_max bleibt leer:
--                          Kuwait 1991 = 117,3 % (echter Wert, Golfkrieg). Jährliche Reihe 1949–2025.
--   WB:SI.POV.DDAY         direction higher_is_worse, temporal_type irregular, scale_min 0, scale_max 100
--                          wie WB:SI.POV.NAHC und WB:SI.POV.GAPS (Haushaltsbefragungen, 63 Jahre, im Mittel 14 Werte je Land).
--   WHO:tobacco_prevalence temporal_type irregular (Werte nur 2000, 2005, 2010, 2015, 2020, 2022).
-- Nicht angefasst: scale_max = 100 bei WB:BX.GSR.TRVL.ZS, WB:TX.VAL.FUEL.ZS.UN, WB:EG.ELC.RNWX.ZS. Die Werte
--   außerhalb 0–100 sind als known_issues 69, 70 und 5 (accepted) dokumentiert; die Definition (Anteil) bleibt 0–100.
-- metadata_reviewed_at bleibt unverändert (SIPRI und SI.POV.DDAY sind noch nicht reviewt, der Sekretär findet sie weiter).
-- Jede Änderung ist an den Altwert NULL gebunden: Ist ein Feld inzwischen gesetzt, bricht die Datei ab.
-- Ändert nur indicator_metadata (3 Zeilen). Keine Werte.
-- Ohne -v ausfuehren=1 endet die Datei mit ROLLBACK (Probelauf). Aufruf: docs/BEFEHLE.md §2 und §3 (vorher Backup).
-- Unabhängige Kontrolle nach dem COMMIT: Abfrage am Dateiende (als Kommentar).
-- =====================================================================
\set ON_ERROR_STOP on
BEGIN;

DO $$
DECLARE n integer;
BEGIN
    SELECT count(*) INTO n FROM indicator_metadata
     WHERE status = 'active' AND (direction IS NULL OR scale_type IS NULL OR temporal_type IS NULL);
    RAISE NOTICE 'Vorher: aktive Codes mit leerem Pflichtfeld (erwartet 3): %', n;
    IF n <> 3 THEN RAISE EXCEPTION 'Vorher: erwartet 3, gefunden % – Bestand geändert, Abbruch', n; END IF;
END $$;

-- SIPRI:milex_gdp
UPDATE indicator_metadata
   SET direction = 'neutral', scale_type = 'percent', temporal_type = 'annual', scale_min = 0
 WHERE indicator_code = 'SIPRI:milex_gdp'
   AND direction IS NULL AND scale_type IS NULL AND temporal_type IS NULL AND scale_min IS NULL;

-- WB:SI.POV.DDAY
UPDATE indicator_metadata
   SET direction = 'higher_is_worse', temporal_type = 'irregular', scale_min = 0, scale_max = 100
 WHERE indicator_code = 'WB:SI.POV.DDAY'
   AND direction IS NULL AND temporal_type IS NULL AND scale_min IS NULL AND scale_max IS NULL
   AND scale_type = 'percent';

-- WHO:tobacco_prevalence
UPDATE indicator_metadata
   SET temporal_type = 'irregular'
 WHERE indicator_code = 'WHO:tobacco_prevalence'
   AND temporal_type IS NULL;

DO $$
DECLARE n integer;
BEGIN
    SELECT count(*) INTO n FROM indicator_metadata
     WHERE status = 'active' AND (direction IS NULL OR scale_type IS NULL OR temporal_type IS NULL);
    RAISE NOTICE 'Nachher: aktive Codes mit leerem Pflichtfeld (erwartet 0): %', n;
    IF n <> 0 THEN RAISE EXCEPTION 'Nachher: erwartet 0, gefunden % – Abbruch', n; END IF;
END $$;

SELECT indicator_code, direction, scale_type, temporal_type, scale_min, scale_max, metadata_reviewed_at
  FROM indicator_metadata
 WHERE indicator_code IN ('SIPRI:milex_gdp', 'WB:SI.POV.DDAY', 'WHO:tobacco_prevalence')
 ORDER BY 1;

\if :{?ausfuehren}
  COMMIT;
  \echo 'COMMIT ausgeführt'
\else
  ROLLBACK;
  \echo 'ROLLBACK (Probelauf). Mit -v ausfuehren=1 ausführen.'
\endif

-- Kontrolle nach dem COMMIT (lesend, erwartet 0 Zeilen):
-- SELECT indicator_code FROM indicator_metadata
--  WHERE status = 'active' AND (direction IS NULL OR scale_type IS NULL OR temporal_type IS NULL);
