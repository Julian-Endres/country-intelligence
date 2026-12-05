# Datenkarte: Education, Science & Innovation

**Erzeugt** 05.12.2026 13:52 von `scripts/datenkarte.py` aus der DB, nie von Hand ändern · Fingerabdruck `04b8a3bf5c7490f4` · Abdeckung Stand 2026-12-02 · Übersicht und Arbeitsablauf: `docs/DATENKARTE.md`

**10 aktive Codes** aus 3 Quellen (UNDP 5, NOBEL 4, WEF_GGGI 1); 3 mit allen 6 Fokusländern; 0 mit nicht behobenem known_issue.

Spalten: Richtung (↑ gut = höher ist besser, · = neutral), Fokus = Fokusländer mit Werten, ≥J = jedes davon hat Werte bis mindestens J (letzten Wert je Land nehmen, CI-95), Issues = nicht behobene known_issues am Code (meist accepted), Begriff = Rolle in der Begriffsebene (Pilot). Lesehinweise und known_issues stehen unter der Tabelle.

## Educational Attainment & Quality

| Code | Name | Einheit | Richtung | Länder | Zeitraum | Fokus | Issues | Begriff |
|---|---|---|---|---:|---|---|---:|---|
| `UNDP:hdi` | Human Development Index |  | ↑ gut | 193 | 1990–2023 | 6/6, ≥2023 |  |  |
| `UNDP:mpi_attendance` | Contribution of deprivation in school attendance to the Multidimensio… | percent of the MPI | · | 107 | 2013–2024 | 5/6, ≥2016 (ohne DEU) |  | Armut (teil) |
| `UNDP:mpi_schooling` | Contribution of deprivation in years of schooling to the Multidimensi… | percent of the MPI | · | 106 | 2013–2024 | 5/6, ≥2016 (ohne DEU) |  | Armut (teil) |

## Literacy & Schooling

| Code | Name | Einheit | Richtung | Länder | Zeitraum | Fokus | Issues | Begriff |
|---|---|---|---|---:|---|---|---:|---|
| `WEF_GGGI:gggi_eas` | Global Gender Gap Educational Attainment Subindex |  | ↑ gut | 159 | static | keins |  |  |
| `UNDP:eys` | Expected years of schooling | years | ↑ gut | 195 | 1990–2023 | 6/6, ≥2023 |  | Bildung (haupt) |
| `UNDP:mys` | Mean years of schooling | years | ↑ gut | 193 | 1990–2023 | 6/6, ≥2023 |  | Bildung (haupt) |

## Science & Achievement

| Code | Name | Einheit | Richtung | Länder | Zeitraum | Fokus | Issues | Begriff |
|---|---|---|---|---:|---|---|---:|---|
| `NOBEL:che` | Nobel Prize Laureates – Chemistry | laureates | · | 38 | 1901–2025 | 2/6, ≥1995 (ohne ARG, BOL, COL, PER) |  |  |
| `NOBEL:med` | Nobel Prize Laureates – Medicine | laureates | · | 37 | 1901–2025 | 2/6, ≥1984 (ohne BOL, COL, MEX, PER) |  |  |
| `NOBEL:phy` | Nobel Prize Laureates – Physics | laureates | · | 30 | 1901–2025 | 1/6, ≥2021 (ohne ARG, BOL, COL, MEX, PER) |  |  |
| `NOBEL:total` | Nobel Prize Laureates – Total (excl. Economics) | laureates | · | 82 | 1901–2025 | 5/6, ≥1984 (ohne BOL) |  |  |

## Lesehinweise je Code

Aus `key_info` (Zeilen mit „Note:“), nicht behobenen known_issues und dem Begriffe-Pilot („nicht verwechseln“). Nur Codes mit Hinweis.

- `NOBEL:che`: A missing row means 0. Birth country is not the place of research.
- `NOBEL:med`: A missing row means 0. It counts prize winners, not a measure of health.
- `NOBEL:phy`: A missing row means 0. Birth country is not the place of research.
- `NOBEL:total`: Because "economics" is not contained in "economic sciences", the economics prize is not counted; the total covers only the five categories physics, chemistry, medicine, literature and peace.
- `UNDP:eys`: The database contains values above 18 (maximum 23.248), so the goalpost of 18 is not a limit of the data itself. · nicht verwechseln: tatsächlich erworbener Bildung oder Lernqualität.
- `UNDP:hdi`: Each report revises past data, so values from different report editions should not be mixed within one time series.
- `UNDP:mpi_attendance`: The value is the indicator’s percentage share of the MPI; the 10 indicator values of a country add up to about 100, so it is not a poverty rate.
- `UNDP:mpi_schooling`: The value is the indicator’s percentage share of the MPI; the 10 indicator values of a country add up to about 100, so it is not a poverty rate.
- `UNDP:mys`: It describes the adult population (25+), so it changes slowly and reflects past education, unlike expected years of schooling. · nicht verwechseln: eys.

## Nicht behobene known_issues der ganzen Quelle

- NOBEL: 132: NOBEL: Economics prize missing, organisations not counted, some countries matched by substring
