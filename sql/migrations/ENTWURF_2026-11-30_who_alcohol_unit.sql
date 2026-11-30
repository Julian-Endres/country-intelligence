-- =====================================================================
-- ENTWURF (Claude, 30.11.2026) – Einheit von WHO:alcohol_per_capita wieder setzen (Entscheidung Julian 30.11., 10:47).
-- apply.py hat am 30.11. um 10:24 die Einheit „liters pure alcohol“ auf NULL gesetzt (Lauf 2026-11-30_0230), R4.2 stieg 2 → 3.
-- Beleg (abgerufen 30.11.): ourworldindata.org/grapher/total-alcohol-consumption-per-capita-litres-of-pure-alcohol
-- (.metadata.json: „liters of pure alcohol, projected estimates, 15+ years of age“, Quelle WHO GHO über World Bank).
-- Vergleich mit data/raw/owid/unbekannt/owid_alcohol_consumption_per_capita.csv: 4.164 Schlüssel, 4.103 gleich (±0,005),
-- alle innerhalb ±0,5. Schreibweise der Einheit wie bei WB:SH.ALC.PCAP.FE.LI / MA.LI.
-- Ändert genau 1 Zeile in indicator_metadata (unit, 1 Satz in key_info). Keine Datenwerte, metadata_reviewed_at bleibt.
-- Ohne -v ausfuehren=1 endet die Datei mit ROLLBACK (Probelauf). Aufruf: docs/BEFEHLE.md §2 und §3.
-- =====================================================================
\set ON_ERROR_STOP on
BEGIN;

DO $$
DECLARE
    alt_satz constant text := 'Note: Unit and age group are not stated in the file; the previous metadata said liters pure alcohol, which could not be confirmed.';
    neu_satz constant text := 'Unit according to Our World in Data (checked 2026-11-30): liters of pure alcohol per person aged 15 or older, per year; the values are estimates.';
    n integer;
BEGIN
    UPDATE indicator_metadata
       SET unit = 'liters of pure alcohol per capita (15+)',
           key_info = array_replace(key_info, alt_satz, neu_satz)
     WHERE indicator_code = 'WHO:alcohol_per_capita'
       AND unit IS NULL
       AND alt_satz = ANY (key_info);
    GET DIAGNOSTICS n = ROW_COUNT;
    IF n <> 1 THEN
        RAISE EXCEPTION 'Erwartet 1 geänderte Zeile, waren %. Altwert passt nicht (schon gelaufen?) – Abbruch', n;
    END IF;

    SELECT count(*) INTO n FROM indicator_metadata
     WHERE indicator_code = 'WHO:alcohol_per_capita'
       AND unit = 'liters of pure alcohol per capita (15+)'
       AND neu_satz = ANY (key_info)
       AND NOT (alt_satz = ANY (key_info));
    IF n <> 1 THEN RAISE EXCEPTION 'Nachher: Kontrolle fehlgeschlagen – Abbruch'; END IF;
    RAISE NOTICE 'Kontrolle nachher ok: Einheit gesetzt, key_info-Satz ersetzt';
END $$;

SELECT indicator_code, unit, key_info FROM indicator_metadata WHERE indicator_code = 'WHO:alcohol_per_capita';

\if :{?ausfuehren}
COMMIT;
\echo 'COMMIT ausgeführt.'
\else
ROLLBACK;
\echo 'Probelauf: ROLLBACK. Zum Ausführen: -v ausfuehren=1'
\endif

-- Unabhängige Abfrage danach (Shell):
--   psql -d country_intelligence -X -P pager=off -c "SELECT indicator_code, unit FROM indicator_metadata WHERE indicator_code = 'WHO:alcohol_per_capita';"
