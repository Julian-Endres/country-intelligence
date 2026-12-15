-- ENTWURF (Claude, 12.12.2026) – Readiness-Prüfung zu historischen Einheiten (CI-105, CI-181). NUR LESEND.
-- Aufruf (Shell, Repo-Wurzel): siehe docs/BEFEHLE.md, Abschnitt Readiness (psql, weil die Datei Backslash-Befehle nutzt).
-- Jede Prüfung soll 0 Zeilen liefern, Prüfung 1 ist eine Übersicht (so sieht man, welche Quellen historische Einheiten tragen).
-- 15.12.: Sitzung read only und Kopfzeile wie im Readiness-Check.

SET default_transaction_read_only = on;
\if :{?commit}
\else
\set commit 'unbekannt'
\endif
SELECT current_database() AS datenbank, :'commit' AS git_commit, now() AS geprueft_am,
       current_setting('transaction_read_only') AS read_only;

SELECT '== 1. Übersicht: Werte historischer Einheiten je Quelle (kein Fehler, nur Sicht; heute nur UNGAIP erwartet)' AS pruefung;
SELECT s.short_code, c.iso_numeric, c.name, count(*) AS werte, min(i.time_period) AS von, max(i.time_period) AS bis
FROM indicators i JOIN countries c ON c.iso_numeric = i.iso_numeric JOIN sources s ON s.id = i.source_id
WHERE c.kind = 'historical' GROUP BY 1, 2, 3 ORDER BY 1, 2;

SELECT '== 2. Werte außerhalb von valid_from..valid_to der historischen Einheit (erwartet 0 Zeilen)' AS pruefung;
SELECT s.short_code, c.iso_numeric, i.time_period, count(*) AS werte
FROM indicators i JOIN countries c ON c.iso_numeric = i.iso_numeric JOIN sources s ON s.id = i.source_id
WHERE c.kind = 'historical' AND i.time_period ~ '^[0-9]{4}$'
  AND (i.time_period::int < c.valid_from OR i.time_period::int > c.valid_to)
GROUP BY 1, 2, 3 ORDER BY 1, 2, 3;

SELECT '== 3. Quellen mit Werten historischer Einheiten, aber ohne Gebietskonvention (erwartet 0 Zeilen)' AS pruefung;
SELECT DISTINCT s.short_code FROM indicators i JOIN countries c ON c.iso_numeric = i.iso_numeric JOIN sources s ON s.id = i.source_id
WHERE c.kind = 'historical' AND s.territory_convention IS NULL;

SELECT '== 4. Historische Einheit ohne Nachfolger-Eintrag (erwartet 0 Zeilen)' AS pruefung;
SELECT c.iso_numeric, c.name FROM countries c
WHERE c.kind = 'historical' AND NOT EXISTS (SELECT 1 FROM country_successors s WHERE s.predecessor_iso = c.iso_numeric);

SELECT '== 5. gw_code oder cow_code doppelt über alle Einheiten (erwartet 0 Zeilen; UCDP-Loader bauen gw_code -> Land ohne Eindeutigkeitsprüfung)' AS pruefung;
SELECT 'gw_code' AS spalte, gw_code AS code, count(*) FROM countries WHERE gw_code IS NOT NULL GROUP BY gw_code HAVING count(*) > 1
UNION ALL
SELECT 'cow_code', cow_code, count(*) FROM countries WHERE cow_code IS NOT NULL GROUP BY cow_code HAVING count(*) > 1;

SELECT '== 6. Weltsicht: countries_heute hat nur kind = current (erwartet 0 Zeilen)' AS pruefung;
SELECT iso_numeric FROM countries_heute WHERE kind <> 'current';
