# Datenkarte: Infrastructure & Technology

**Erzeugt** 11.12.2026 12:39 von `scripts/datenkarte.py` aus der DB, nie von Hand ändern · Fingerabdruck `28ddf98267191e40` · Abdeckung Stand 2026-12-11 · Übersicht und Arbeitsablauf: `docs/DATENKARTE.md`

**17 aktive Codes** aus 2 Quellen (WB 16, EIA 1); 14 mit allen 6 Fokusländern; 1 mit nicht behobenem known_issue.

Spalten: Richtung (↑ gut = höher ist besser, · = neutral), Fokus = Fokusländer mit Werten, ≥J = jedes davon hat Werte bis mindestens J (letzten Wert je Land nehmen, CI-95), Issues = nicht behobene known_issues am Code (meist accepted), Begriff = Rolle in der Begriffsebene (Pilot). Lesehinweise und known_issues stehen unter der Tabelle.

## Digital Access & Connectivity

| Code | Name | Einheit | Richtung | Länder | Zeitraum | Fokus | Issues | Begriff |
|---|---|---|---|---:|---|---|---:|---|
| `WB:IT.CEL.SETS.P2` | Mobile cellular subscriptions (per 100 people) | subscriptions per 100 people | · | 213 | 1960–2024 | 6/6, ≥2024 |  | Internet und Mobilfunk (teil) |
| `WB:IT.NET.BBND.P2` | Fixed broadband subscriptions (per 100 people) | subscriptions per 100 people | · | 208 | 1998–2024 | 6/6, ≥2024 |  | Internet und Mobilfunk (teil) |
| `WB:IT.NET.SECR.P6` | Secure Internet servers (per 1 million people) | certificates per 1 million… | · | 215 | 2010–2024 | 6/6, ≥2024 |  | Internet und Mobilfunk (teil) |
| `WB:IT.NET.USER.ZS` | Individuals using the Internet (% of population) | percent of population | · | 212 | 1990–2025 | 6/6, ≥2024 |  | Internet und Mobilfunk (haupt) |
| `WB:SE.ADT.LITR.ZS` | Literacy rate, adult total (% of people ages 15 and above) | percent of people ages 15 a… | ↑ gut | 170 | 1970–2024 | 5/6, ≥2020 (ohne DEU) |  | Bildung (variante) |

## Energy & Electricity

| Code | Name | Einheit | Richtung | Länder | Zeitraum | Fokus | Issues | Begriff |
|---|---|---|---|---:|---|---|---:|---|
| `EIA:energy_per_capita` | Primary energy consumption per capita | kilowatt-hours per person | · | 216 | 1965–2024 | 6/6, ≥2023 |  | Energiemix und Erneuerbare (variante) |
| `WB:EG.ELC.ACCS.RU.ZS` | Access to electricity, rural (% of rural population) | percent of rural population | ↑ gut | 212 | 1990–2024 | 6/6, ≥2024 |  | Zugang zu Strom (teil) |
| `WB:EG.ELC.ACCS.UR.ZS` | Access to electricity, urban (% of urban population) | percent of urban population | ↑ gut | 212 | 1990–2024 | 6/6, ≥2024 |  | Zugang zu Strom (teil) |
| `WB:EG.ELC.ACCS.ZS` | Access to electricity (% of population) | percent of population | ↑ gut | 214 | 1990–2024 | 6/6, ≥2024 |  | Zugang zu Strom (haupt) |
| `WB:EG.ELC.RNEW.ZS` | Renewable electricity output (% of total electricity output) | percent of total electricit… | · | 208 | 1990–2021 | 6/6, ≥2021 |  | Strommix (haupt) |
| `WB:EG.ELC.RNWX.ZS` | Electricity production from renewable sources, excluding hydroelectri… | percent of total electricit… | · | 208 | 1990–2021 | 6/6, ≥2021 | 1 | Strommix (teil) |

## Transport & Logistics

| Code | Name | Einheit | Richtung | Länder | Zeitraum | Fokus | Issues | Begriff |
|---|---|---|---|---:|---|---|---:|---|
| `WB:IS.AIR.GOOD.MT.K1` | Air transport, freight (million ton-km) | million ton-km | · | 184 | 1970–2023 | 6/6, ≥2023 |  | Verkehr und Logistik (teil) |
| `WB:IS.AIR.PSGR` | Air transport, passengers carried | passengers | · | 185 | 1970–2023 | 6/6, ≥2023 |  | Verkehr und Logistik (teil) |
| `WB:IS.RRS.TOTL.KM` | Rail lines (total route-km) | route kilometres | · | 116 | 1995–2021 | 3/6, ≥1998 (ohne BOL, COL, MEX) |  | Verkehr und Logistik (teil) |
| `WB:IS.SHP.GCNW.XQ` | Liner shipping connectivity index (maximum value in 2004 = 100) |  | · | 169 | 2006–2021 | 5/6, ≥2021 (ohne BOL) |  | Verkehr und Logistik (variante) |
| `WB:LP.LPI.INFR.XQ` | Logistics performance index: Quality of trade and transport-related i… |  | ↑ gut | 169 | 2007–2022 | 6/6, ≥2022 |  | Verkehr und Logistik (variante) |
| `WB:LP.LPI.OVRL.XQ` | Logistics performance index: Overall (1=low to 5=high) |  | ↑ gut | 169 | 2007–2022 | 6/6, ≥2022 |  | Verkehr und Logistik (haupt) |

## Lesehinweise je Code

Aus `key_info` (Zeilen mit „Note:“), nicht behobenen known_issues und dem Begriffe-Pilot („nicht verwechseln“). Nur Codes mit Hinweis.

- `EIA:energy_per_capita`: Underlying consumption comes from EIA International Energy Data and the Energy Institute Statistical Review; which source covers which year is not stated in the local files.
- `WB:EG.ELC.RNEW.ZS`: Includes hydropower; for renewables without hydropower see EG.ELC.RNWX.ZS.
- `WB:EG.ELC.RNWX.ZS`: Some published values are negative, which a share cannot be; treat them with caution. · known_issue 5: Negative Anteile (453 Werte, 77 Länder, min −71,06), so von der Weltbank geliefert, in der Definition nicht erklärt. Für Analysen markieren oder ausschließen
- `WB:IS.AIR.PSGR`: Countries with large hub airlines can show passenger numbers far above their population; the figure says little about how often residents fly.
- `WB:IS.RRS.TOTL.KM`: Route length counts each line once, whatever the number of tracks, so it does not show network capacity or traffic.
- `WB:IS.SHP.GCNW.XQ`: Because the reference is fixed at 2004, values above 100 are possible in later years.
- `WB:IT.CEL.SETS.P2`: People can hold several SIM cards, so values above 100 are common and do not mean that everyone has a phone.
- `WB:IT.NET.BBND.P2`: One subscription often serves a whole household, so values are far below the share of people with home internet access.
- `WB:IT.NET.SECR.P6`: Because servers are counted where they are hosted, small hosting hubs can reach extreme values; the figure does not measure domestic internet use.
- `WB:LP.LPI.INFR.XQ`: The survey is run only in some years, and small countries may be rated by few respondents, so scores there are less certain.
- `WB:LP.LPI.OVRL.XQ`: The index measures perceptions of foreign logistics professionals, not measured transport times or costs. · nicht verwechseln: Hafenumschlag oder Gewinne aus Häfen: nicht in der DB.
- `WB:SE.ADT.LITR.ZS`: Literacy data come from censuses or surveys held at irregular intervals, so the latest year differs between countries.
