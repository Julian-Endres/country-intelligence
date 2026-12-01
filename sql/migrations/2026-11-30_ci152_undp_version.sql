-- =====================================================================
-- ENTWURF (Claude, 30.11.2026) – CI-152: UNDP-Ausgabe festhalten (sources.loaded_version, loaded_at)
--
-- Befund (Abgleich 30.11., nur lesend, Skripte in der Session):
--   * HDI-Gruppe (UNDP:hdi, gii, le, eys, mys, gnipc): 36.039 Werte, alle = HDR 2025 Zeitreihe
--     data/reference/undp_hdr25_composite_indices_time_series.csv (1990–2023), Abweichung höchstens 0,0005
--     (DB auf 3 Stellen gerundet). Die Importdatei dieser Werte liegt nicht in data/raw (geladen 25.05.2026).
--   * MPI-Gruppe (UNDP:mpi, mpi_*): 1.370 Werte, alle exakt = data/raw/undp/unbekannt/hdr-data_2.csv
--     (sha256 7a1876e292f4d3ee…, Dateidatum 25.05.2026). Die Regionszeilen der Datei tragen die Notiz „MPI 2025“,
--     also Global MPI 2025. Das MPI-Update 2026 ist NICHT geladen.
--   * time_period beim MPI = Erhebungsjahr der Survey (Spalte year), deshalb Bolivien 2023 statt 2016 (known_issue 30).
--
-- Inhalt: 1 Zeile sources (UNDP, id 3), gebunden an loaded_version IS NULL; known_issue 30 bekommt den Nachsatz
-- zur geklärten Ausgabe, gebunden an den alten Schluss „backlog #152.“. Löscht nichts, ändert keine Werte.
-- Ohne -v ausfuehren=1 endet die Datei mit ROLLBACK (Probelauf). Aufruf: docs/BEFEHLE.md §2 und §3.
-- =====================================================================
\set ON_ERROR_STOP on
BEGIN;

-- Kontrolle vorher
DO $$
DECLARE n integer; v text;
BEGIN
    SELECT loaded_version INTO v FROM sources WHERE id = 3 AND short_code = 'UNDP';
    IF NOT FOUND THEN RAISE EXCEPTION 'sources id 3 ist nicht UNDP – Abbruch'; END IF;
    IF v IS NOT NULL THEN RAISE EXCEPTION 'UNDP loaded_version schon gesetzt (%) – Abbruch', v; END IF;
    SELECT count(*) INTO n FROM indicators WHERE source_id = 3
       AND indicator_code IN ('UNDP:hdi','UNDP:gii','UNDP:le','UNDP:eys','UNDP:mys','UNDP:gnipc');
    IF n <> 36039 THEN RAISE EXCEPTION 'HDI-Gruppe: % Werte, erwartet 36039 – Abbruch', n; END IF;
    SELECT count(*) INTO n FROM indicators WHERE source_id = 3 AND indicator_code LIKE 'UNDP:mpi%';
    IF n <> 1370 THEN RAISE EXCEPTION 'MPI-Gruppe: % Werte, erwartet 1370 – Abbruch', n; END IF;
    SELECT count(*) INTO n FROM known_issues WHERE id = 30 AND description LIKE '%backlog #152.';
    IF n <> 1 THEN RAISE EXCEPTION 'known_issue 30 nicht im erwarteten Zustand – Abbruch'; END IF;
    RAISE NOTICE 'Kontrolle vorher ok: 36039 + 1370 Werte, loaded_version leer, known_issue 30 unverändert.';
END $$;

UPDATE sources
   -- varchar(50): 47 Zeichen. sha256 = hdr-data_2.csv (MPI); die HDI-Importdatei fehlt in data/raw.
   SET loaded_version = 'HDR 2025 + MPI 2025 csv sha256:7a1876e292f4d3ee',
       loaded_at      = DATE '2026-05-26'   -- letzter Ladetag laut indicators.last_updated (MPI-Teilwerte)
 WHERE id = 3 AND short_code = 'UNDP' AND loaded_version IS NULL;

UPDATE known_issues
   SET description = concat_ws(' ', description,
       '— Edition clarified 2026-11-30 (CI-152): MPI values = Global MPI 2025 (file note "MPI 2025"),',
       'time_period = survey year; the MPI 2026 update is not loaded. HDI group = HDR 2025 time series 1990–2023.')
 WHERE id = 30 AND description LIKE '%backlog #152.';

-- Kontrolle nachher
DO $$
DECLARE n integer;
BEGIN
    SELECT count(*) INTO n FROM sources WHERE id = 3 AND loaded_version LIKE 'HDR 2025%sha256:7a1876e292f4d3ee'
       AND loaded_at = DATE '2026-05-26';
    IF n <> 1 THEN RAISE EXCEPTION 'Kontrolle nachher: sources UNDP nicht gesetzt – Abbruch'; END IF;
    SELECT count(*) INTO n FROM known_issues WHERE id = 30 AND description LIKE '%(CI-152)%';
    IF n <> 1 THEN RAISE EXCEPTION 'Kontrolle nachher: known_issue 30 ohne Nachsatz – Abbruch'; END IF;
    SELECT count(*) INTO n FROM indicators WHERE source_id = 3;
    IF n <> 37409 THEN RAISE EXCEPTION 'Kontrolle nachher: UNDP % Werte, erwartet 37409 – Abbruch', n; END IF;
    RAISE NOTICE 'Kontrolle nachher ok: 1 Zeile sources, 1 known_issue, 37409 UNDP-Werte unverändert.';
END $$;

\if :{?ausfuehren}
COMMIT;
\echo 'COMMIT ausgeführt.'
\else
ROLLBACK;
\echo 'Probelauf: ROLLBACK. Zum Ausführen: -v ausfuehren=1'
\endif

-- Unabhängige Abfrage danach (Shell):
--   psql -d country_intelligence -X -P pager=off -c "SELECT s.short_code, s.loaded_version, s.loaded_at, right(k.description, 120) AS ki30 FROM sources s, known_issues k WHERE s.id = 3 AND k.id = 30;"
