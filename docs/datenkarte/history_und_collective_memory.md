# Datenkarte: History & Collective Memory

**Erzeugt** 11.12.2026 12:39 von `scripts/datenkarte.py` aus der DB, nie von Hand ändern · Fingerabdruck `28ddf98267191e40` · Abdeckung Stand 2026-12-11 · Übersicht und Arbeitsablauf: `docs/DATENKARTE.md`

**5 aktive Codes** aus 3 Quellen (MADDISON 2, COW 2, SAMAYO 1); 4 mit allen 6 Fokusländern; 1 mit nicht behobenem known_issue.

Spalten: Richtung (↑ gut = höher ist besser, · = neutral), Fokus = Fokusländer mit Werten, ≥J = jedes davon hat Werte bis mindestens J (letzten Wert je Land nehmen, CI-95), Issues = nicht behobene known_issues am Code (meist accepted), Begriff = Rolle in der Begriffsebene (Pilot). Lesehinweise und known_issues stehen unter der Tabelle.

## Economic History

| Code | Name | Einheit | Richtung | Länder | Zeitraum | Fokus | Issues | Begriff |
|---|---|---|---|---:|---|---|---:|---|
| `MADDISON:gdppc` | Real GDP per capita (gdppc) | 2011 international dollars… | · | 166 | 1–2022 | 6/6, ≥2022 |  | BIP pro Kopf (variante) |
| `MADDISON:pop` | Population (pop) | thousands of persons | · | 166 | 1–2022 | 6/6, ≥2022 |  | Bevölkerung (variante) |

## State & Sovereignty

| Code | Name | Einheit | Richtung | Länder | Zeitraum | Fokus | Issues | Begriff |
|---|---|---|---|---:|---|---|---:|---|
| `COW:battle_deaths` | Battle Deaths (Interstate Wars) | battle-related combatant de… | · | 80 | 1823–2003 | 6/6, ≥1862 |  | Krieg und bewaffnete Konflikte (teil) |
| `COW:interstate_wars` | Interstate Wars Participated | war participations (records) | · | 82 | 1823–2003 | 6/6, ≥1862 |  | Krieg und bewaffnete Konflikte (teil) |
| `SAMAYO:independence_year` | Year of independence | calendar year | · | 189 | static | keins | 1 | Unabhängigkeit des Staates (haupt) |

## Lesehinweise je Code

Aus `key_info` (Zeilen mit „Note:“), nicht behobenen known_issues und dem Begriffe-Pilot („nicht verwechseln“). Nur Codes mit Hinweis.

- `COW:interstate_wars`: A state that switched sides has two records and is counted twice; years without a value mean no war began, not peace or missing data.
- `MADDISON:gdppc`: Coverage thins out strongly in early years; in the database only 14 countries have a value for year 1 against 166 for 2022. · nicht verwechseln: BIP zu Wechselkursen oder laufenden Preisen (andere Quellen); dem Loader-Namen „USD 2011“, der „international-$“ verkürzt.
- `MADDISON:pop`: The documentation read does not state the unit; the stored values (USA 2022 = 333,288) indicate thousands of persons, not millions. · Early years are sparse; the database has population values for 40 countries in year 1 and 166 in 1950.
- `SAMAYO:independence_year`: known_issue 48: SAMAYO definiert Unabhängigkeit nicht; Werte mischen Reichsgründung (CHN -1523, JPN -660), Staatsgründung (USA 1776) und Ende der Besatzung (DEU 1955). Nicht als Zahl vergleichbar. · nicht verwechseln: Alter der Kultur oder Besiedlung.

## Nicht behobene known_issues der ganzen Quelle

- SAMAYO: 40: CI-172 SAMAYO: GBR-Fakten gelöscht (stammten von England/Wales), DR Kongo fehlt
