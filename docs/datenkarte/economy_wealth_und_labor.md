# Datenkarte: Economy, Wealth & Labor

**Erzeugt** 11.12.2026 12:39 von `scripts/datenkarte.py` aus der DB, nie von Hand ändern · Fingerabdruck `28ddf98267191e40` · Abdeckung Stand 2026-12-11 · Übersicht und Arbeitsablauf: `docs/DATENKARTE.md`

**144 aktive Codes** aus 7 Quellen (WB 79, WID 31, PWT 20, ILO 9, EI 3, WEF_GGGI 1, UNDP 1); 126 mit allen 6 Fokusländern; 10 mit nicht behobenem known_issue.

Spalten: Richtung (↑ gut = höher ist besser, · = neutral), Fokus = Fokusländer mit Werten, ≥J = jedes davon hat Werte bis mindestens J (letzten Wert je Land nehmen, CI-95), Issues = nicht behobene known_issues am Code (meist accepted), Begriff = Rolle in der Begriffsebene (Pilot). Lesehinweise und known_issues stehen unter der Tabelle.

## Energy & Resources

| Code | Name | Einheit | Richtung | Länder | Zeitraum | Fokus | Issues | Begriff |
|---|---|---|---|---:|---|---|---:|---|
| `EI:coal_production` | Coal production | terawatt-hours (TWh) | · | 215 | 1900–2024 | 6/6, ≥2016 |  | Rohstoffe und Bergbau (verwandt); Kohle… |
| `EI:gas_production` | Gas production | terawatt-hours (TWh) | · | 215 | 1900–2024 | 6/6, ≥2024 |  | Erdgas (haupt) |
| `EI:oil_production` | Oil production | terawatt-hours (TWh) | · | 215 | 1900–2024 | 6/6, ≥2016 |  | Öl (haupt) |
| `WB:NY.GDP.MINR.RT.ZS` | Mineral rents (% of GDP) | percent of GDP | · | 212 | 1970–2021 | 6/6, ≥2021 |  | Rohstoffe und Bergbau (variante) |
| `WB:NY.GDP.NGAS.RT.ZS` | Natural gas rents (% of GDP) | percent of GDP | · | 200 | 1970–2021 | 6/6, ≥2021 |  | Rohstoffe und Bergbau (teil); Erdgas (v… |
| `WB:NY.GDP.PETR.RT.ZS` | Oil rents (% of GDP) | percent of GDP | · | 199 | 1970–2021 | 6/6, ≥2021 |  | Rohstoffe und Bergbau (teil); Öl (varia… |
| `WB:NY.GDP.TOTL.RT.ZS` | Total natural resources rents (% of GDP) | percent of GDP | · | 212 | 1970–2021 | 6/6, ≥2021 |  | Rohstoffe und Bergbau (haupt) |
| `WB:TX.VAL.FUEL.ZS.UN` | Fuel exports (% of merchandise exports) | % of merchandise exports | · | 197 | 1962–2025 | 6/6, ≥2024 | 1 | Kohle, Öl und Gas (verwandt); Rohstoffe… |

## Equality & Distribution

| Code | Name | Einheit | Richtung | Länder | Zeitraum | Fokus | Issues | Begriff |
|---|---|---|---|---:|---|---|---:|---|
| `WB:SI.DST.10TH.10` | Income share held by highest 10% | % of total income or consum… | · | 170 | 1963–2025 | 6/6, ≥2022 |  | Einkommensungleichheit (variante) |
| `WB:SI.DST.FRST.20` | Income share held by lowest 20% | % of total income or consum… | · | 170 | 1963–2025 | 6/6, ≥2022 |  | Einkommensungleichheit (variante) |
| `WB:SI.POV.GINI` | Gini index |  | · | 170 | 1963–2025 | 6/6, ≥2022 | 1 | Einkommensungleichheit (haupt) |
| `WID:gcaincj992:p0p100` | Post-tax disposable income (Gini coefficient, total population) |  | · | 37 | 1970–2022 | 1/6, ≥2022 (ohne ARG, BOL, COL, MEX, PER) |  | Einkommensungleichheit (teil) |
| `WID:gdiincj992:p0p100` | Post-tax national income (Gini coefficient, total population) |  | · | 215 | 1913–2024 | 6/6, ≥2024 |  | Einkommensungleichheit (variante) |
| `WID:gptincj992:p0p100` | Pre-tax national income (Gini coefficient, total population) |  | · | 215 | 1820–2024 | 6/6, ≥2024 |  | Einkommensungleichheit (variante) |
| `WID:rdiincj992:p0p100` | Post-tax national income (Top 10% / Bottom 50% ratio) | ratio | · | 215 | 1913–2024 | 6/6, ≥2024 |  | Einkommensungleichheit (variante) |
| `WID:rptincj992:p0p100` | Pre-tax national income (Top 10% / Bottom 50% ratio) | ratio | · | 215 | 1820–2024 | 6/6, ≥2024 |  | Einkommensungleichheit (variante) |
| `WID:scaincj992:p0p50` | Post-tax disposable income (Share, bottom 50%) | share of total income (frac… | · | 38 | 1900–2022 | 1/6, ≥2022 (ohne ARG, BOL, COL, MEX, PER) |  | Einkommensungleichheit (teil) |
| `WID:scaincj992:p90p100` | Post-tax disposable income (Share, top 10%) | share of total income (frac… | · | 38 | 1900–2022 | 1/6, ≥2022 (ohne ARG, BOL, COL, MEX, PER) |  | Einkommensungleichheit (teil) |
| `WID:scaincj992:p99p100` | Post-tax disposable income (Share, top 1%) | share of total income (frac… | · | 38 | 1900–2022 | 1/6, ≥2022 (ohne ARG, BOL, COL, MEX, PER) |  | Einkommensungleichheit (teil) |
| `WID:sdiincj992:p0p50` | Post-tax national income (Share, bottom 50%) | share of total income (frac… | · | 215 | 1913–2024 | 6/6, ≥2024 |  | Einkommensungleichheit (teil) |
| `WID:sdiincj992:p90p100` | Post-tax national income (Share, top 10%) | share of total income (frac… | · | 215 | 1913–2024 | 6/6, ≥2024 |  | Einkommensungleichheit (variante) |
| `WID:sdiincj992:p99p100` | Post-tax national income (Share, top 1%) | share of total income (frac… | · | 215 | 1913–2024 | 6/6, ≥2024 |  | Einkommensungleichheit (teil) |
| `WID:sfiinct992:p0p50` | Fiscal income (Share, bottom 50%) | share of total income (frac… | · | 4 | 1900–2019 | 1/6, ≥2017 (ohne ARG, BOL, COL, MEX, PER) |  | Einkommensungleichheit (teil) |
| `WID:sfiinct992:p90p100` | Fiscal income (Share, top 10%) | share of total income (frac… | · | 15 | 1870–2019 | 1/6, ≥2017 (ohne ARG, BOL, COL, MEX, PER) |  | Einkommensungleichheit (teil) |
| `WID:sfiinct992:p99p100` | Fiscal income (Share, top 1%) | share of total income (frac… | · | 21 | 1870–2019 | 1/6, ≥2017 (ohne ARG, BOL, COL, MEX, PER) |  | Einkommensungleichheit (teil) |
| `WID:spllinf992:p0p50` | Pre-tax labor income [pre-tax labor income ranking] (Share, bottom 50… | share of total labor income… | · | 1 | 1970–2014 | keins |  | Einkommensungleichheit (teil) |
| `WID:spllinf992:p90p100` | Pre-tax labor income [pre-tax labor income ranking] (Share, top 10%,… | share of total labor income… | · | 1 | 1970–2014 | keins |  | Einkommensungleichheit (teil) |
| `WID:spllinf992:p99p100` | Pre-tax labor income [pre-tax labor income ranking] (Share, top 1%, f… | share of total labor income… | · | 1 | 1970–2014 | keins |  | Einkommensungleichheit (teil) |
| `WID:sptincj992:p0p50` | Pre-tax national income (Share, bottom 50%) | share of total income (frac… | · | 215 | 1820–2024 | 6/6, ≥2024 |  | Einkommensungleichheit (teil) |
| `WID:sptincj992:p90p100` | Pre-tax national income (Share, top 10%) | share of total income (frac… | · | 215 | 1820–2024 | 6/6, ≥2024 |  | Einkommensungleichheit (variante) |
| `WID:sptincj992:p99p100` | Pre-tax national income (Share, top 1%) | share of total income (frac… | · | 215 | 1820–2024 | 6/6, ≥2024 |  | Einkommensungleichheit (teil) |
| `WID:tdiincj992:p90p100` | Post-tax national income (Threshold, top 10%) | local currency units | · | 215 | 1913–2024 | 6/6, ≥2024 |  | Einkommensungleichheit (teil) |
| `WID:tdiincj992:p99p100` | Post-tax national income (Threshold, top 1%) | local currency units | · | 215 | 1913–2024 | 6/6, ≥2024 |  | Einkommensungleichheit (teil) |
| `WID:tptincj992:p90p100` | Pre-tax national income (Threshold, top 10%) | local currency units | · | 215 | 1820–2024 | 6/6, ≥2024 |  | Einkommensungleichheit (teil) |
| `WID:tptincj992:p99p100` | Pre-tax national income (Threshold, top 1%) | local currency units | · | 215 | 1820–2024 | 6/6, ≥2024 |  | Einkommensungleichheit (teil) |
| `WB:SI.POV.DDAY` | Poverty headcount ratio at $3.00 a day (2021 PPP) (% of population) | % of population | ↑ schlecht | 170 | 1963–2025 | 6/6, ≥2022 |  | Armut (haupt) |
| `WB:SI.POV.GAPS` | Poverty gap at $3.00 a day (2021 PPP) (%) | % of the poverty line | ↑ schlecht | 170 | 1963–2025 | 6/6, ≥2022 |  | Armut (variante) |
| `WB:SI.POV.NAHC` | Poverty headcount ratio at national poverty lines (% of population) | % of population | ↑ schlecht | 160 | 1985–2025 | 6/6, ≥2021 |  | Armut (variante) |
| `WID:ghwealj992:p0p100` | Net personal wealth (Gini coefficient, total population) |  | · | 215 | 1800–2024 | 6/6, ≥2024 |  | Vermögensungleichheit (haupt) |
| `WID:rhwealj992:p0p100` | Net personal wealth (Top 10% / Bottom 50% ratio) | ratio | · | 215 | 1800–2024 | 6/6, ≥2024 | 1 | Vermögensungleichheit (variante) |
| `WID:shwealj992:p0p50` | Net personal wealth (Share, bottom 50%) | share of total wealth (frac… | · | 215 | 1800–2024 | 6/6, ≥2024 | 1 | Vermögensungleichheit (teil) |
| `WID:shwealj992:p90p100` | Net personal wealth (Share, top 10%) | share of total wealth (frac… | · | 215 | 1800–2024 | 6/6, ≥2024 |  | Vermögensungleichheit (variante) |
| `WID:shwealj992:p99p100` | Net personal wealth (Share, top 1%) | share of total wealth (frac… | · | 215 | 1800–2024 | 6/6, ≥2024 |  | Vermögensungleichheit (teil) |
| `WID:thwealj992:p90p100` | Net personal wealth (Threshold, top 10%) | local currency units | · | 215 | 1800–2024 | 6/6, ≥2024 |  | Vermögensungleichheit (teil) |
| `WID:thwealj992:p99p100` | Net personal wealth (Threshold, top 1%) | local currency units | · | 215 | 1800–2024 | 6/6, ≥2024 |  | Vermögensungleichheit (teil) |

## Labour & Employment

| Code | Name | Einheit | Richtung | Länder | Zeitraum | Fokus | Issues | Begriff |
|---|---|---|---|---:|---|---|---:|---|
| `ILO:EMP_2EMP_SEX_STE_NB` | Employment by sex and status in employment -- ILO modelled estimates,… | thousands of persons | · | 188 | 2000–2025 | 6/6, ≥2025 |  | Arbeit und Beschäftigung (teil) |
| `ILO:EMP_TEMP_SEX_ECO_NB` | Employment by sex and economic activity (thousands) | thousands of persons | · | 182 | 2000–2025 | 6/6, ≥2025 |  | Wirtschaftsstruktur (teil) |
| `WB:SL.AGR.EMPL.FE.ZS` | Employment in agriculture, female (% of female employment) (modeled I… | % of female employment | · | 186 | 1991–2025 | 6/6, ≥2025 |  | Beschäftigte in der Landwirtschaft (tei… |
| `WB:SL.AGR.EMPL.MA.ZS` | Employment in agriculture, male (% of male employment) (modeled ILO e… | % of male employment | · | 186 | 1991–2025 | 6/6, ≥2025 |  | Beschäftigte in der Landwirtschaft (tei… |
| `WB:SL.AGR.EMPL.ZS` | Employment in agriculture (% of total employment) (modeled ILO estima… | % of total employment | · | 186 | 1991–2025 | 6/6, ≥2025 |  | Beschäftigte in der Landwirtschaft (hau… |
| `WB:SL.EMP.MPYR.ZS` | Employers, total (% of total employment) (modeled ILO estimate) | % of total employment | · | 186 | 1991–2025 | 6/6, ≥2025 |  | Arbeit und Beschäftigung (teil) |
| `WB:SL.EMP.SELF.ZS` | Self-employed, total (% of total employment) (modeled ILO estimate) | % of total employment | · | 186 | 1991–2025 | 6/6, ≥2025 |  | Arbeit und Beschäftigung (teil) |
| `WB:SL.EMP.WORK.ZS` | Wage and salaried workers, total (% of total employment) (modeled ILO… | % of total employment | · | 186 | 1991–2025 | 6/6, ≥2025 |  | Arbeit und Beschäftigung (teil) |
| `WB:SL.IND.EMPL.FE.ZS` | Employment in industry, female (% of female employment) (modeled ILO… | % of female employment | · | 186 | 1991–2025 | 6/6, ≥2025 |  | Beschäftigte in der Industrie (teil) |
| `WB:SL.IND.EMPL.MA.ZS` | Employment in industry, male (% of male employment) (modeled ILO esti… | % of male employment | · | 186 | 1991–2025 | 6/6, ≥2025 |  | Beschäftigte in der Industrie (teil) |
| `WB:SL.IND.EMPL.ZS` | Employment in industry (% of total employment) (modeled ILO estimate) | % of total employment | · | 186 | 1991–2025 | 6/6, ≥2025 |  | Beschäftigte in der Industrie (haupt) |
| `WB:SL.SRV.EMPL.FE.ZS` | Employment in services, female (% of female employment) (modeled ILO… | % of female employment | · | 186 | 1991–2025 | 6/6, ≥2025 |  | Beschäftigte in Dienstleistungen (teil) |
| `WB:SL.SRV.EMPL.MA.ZS` | Employment in services, male (% of male employment) (modeled ILO esti… | % of male employment | · | 186 | 1991–2025 | 6/6, ≥2025 |  | Beschäftigte in Dienstleistungen (teil) |
| `WB:SL.SRV.EMPL.ZS` | Employment in services (% of total employment) (modeled ILO estimate) | % of total employment | · | 186 | 1991–2025 | 6/6, ≥2025 |  | Beschäftigte in Dienstleistungen (haupt) |
| `WEF_GGGI:gggi_pos` | Global Gender Gap Economic Participation and Opportunity Subindex |  | ↑ gut | 159 | static | keins |  | Arbeit und Beschäftigung (verwandt); Gl… |
| `ILO:EAP_DWAP_SEX_AGE_RT` | Labour force participation rate by sex and age (%) | % | · | 219 | 2000–2025 | 6/6, ≥2025 | 1 | Arbeit und Beschäftigung (variante) |
| `ILO:ILR_TUMT_NOC_RT` | Trade union density rate (%) | % | · | 138 | 2000–2020 | 6/6, ≥2014 |  | Gewerkschaften (haupt) |
| `ILO:SDG_0831_SEX_ECO_RT` | SDG indicator 8.3.1: Proportion of informal employment in total emplo… | % | · | 147 | 2000–2025 | 6/6, ≥2022 |  | Informelle Arbeit (haupt) |
| `ILO:SDG_0852_SEX_AGE_RT` | SDG indicator 8.5.2: Unemployment rate by sex and age (%) | % | ↑ schlecht | 213 | 2000–2025 | 6/6, ≥2025 | 1 | Arbeitslosigkeit (haupt); Arbeit und Be… |
| `WB:SL.EMP.1524.SP.FE.ZS` | Employment to population ratio, ages 15-24, female (%) (modeled ILO e… | % of female population ages… | · | 186 | 1991–2025 | 6/6, ≥2025 |  | Arbeit und Beschäftigung (teil) |
| `WB:SL.EMP.1524.SP.MA.ZS` | Employment to population ratio, ages 15-24, male (%) (modeled ILO est… | % of male population ages 1… | · | 186 | 1991–2025 | 6/6, ≥2025 |  | Arbeit und Beschäftigung (teil) |
| `WB:SL.EMP.1524.SP.ZS` | Employment to population ratio, ages 15-24, total (%) (modeled ILO es… | % of population ages 15-24 | · | 186 | 1991–2025 | 6/6, ≥2025 |  | Arbeit und Beschäftigung (teil) |
| `WB:SL.TLF.CACT.ZS` | Labor force participation rate, total (% of total population ages 15+… | % of population ages 15+ | · | 186 | 1990–2025 | 6/6, ≥2025 |  | Arbeit und Beschäftigung (haupt) |
| `WB:SL.UEM.1524.FE.ZS` | Unemployment, youth female (% of female labor force ages 15-24) (mode… | % of female labor force age… | ↑ schlecht | 186 | 1991–2025 | 6/6, ≥2025 |  | Arbeitslosigkeit (teil) |
| `WB:SL.UEM.1524.MA.ZS` | Unemployment, youth male (% of male labor force ages 15-24) (modeled… | % of male labor force ages… | ↑ schlecht | 186 | 1991–2025 | 6/6, ≥2025 |  | Arbeitslosigkeit (teil) |
| `WB:SL.UEM.1524.ZS` | Unemployment, youth total (% of total labor force ages 15-24) (modele… | % of labor force ages 15-24 | ↑ schlecht | 186 | 1991–2025 | 6/6, ≥2025 |  | Arbeitslosigkeit (teil) |
| `WB:SL.UEM.TOTL.FE.ZS` | Unemployment, female (% of female labor force) (modeled ILO estimate) | % of female labor force | ↑ schlecht | 186 | 1991–2025 | 6/6, ≥2025 |  | Arbeitslosigkeit (teil) |
| `WB:SL.UEM.TOTL.MA.ZS` | Unemployment, male (% of male labor force) (modeled ILO estimate) | % of male labor force | ↑ schlecht | 186 | 1991–2025 | 6/6, ≥2025 |  | Arbeitslosigkeit (teil) |
| `ILO:EAR_EHRA_SEX_NB` | Average hourly earnings of employees by sex (local currency) | local currency units per ho… | · | 106 | 2000–2025 | 5/6, ≥2025 (ohne DEU) |  | Löhne (haupt) |
| `ILO:HOW_2TOT_SEX_NB` | Total weekly hours worked of employed persons by sex -- ILO modelled… | thousands of hours per week | · | 188 | 2005–2027 | 6/6, ≥2027 |  | Arbeitszeit (teil) |
| `ILO:HOW_TEMP_SEX_ECO_NB` | Average weekly hours actually worked per employed person by sex and e… | hours | · | 169 | 2000–2025 | 6/6, ≥2025 |  | Arbeitszeit (haupt) |
| `PWT:avh` | Average annual hours worked by persons engaged | hours per year | · | 130 | 1950–2023 | 6/6, ≥2023 |  | Produktivität (verwandt); Arbeitszeit (… |

## Output & Growth

| Code | Name | Einheit | Richtung | Länder | Zeitraum | Fokus | Issues | Begriff |
|---|---|---|---|---:|---|---|---:|---|
| `WB:FI.RES.TOTL.CD` | Total reserves (includes gold, current US$) | current US dollars | · | 181 | 1960–2025 | 6/6, ≥2025 |  | Devisenreserven (haupt) |
| `WB:FI.RES.TOTL.DT.ZS` | Total reserves (% of total external debt) | percent of total external d… | · | 112 | 1971–2024 | 5/6, ≥2024 (ohne DEU) |  | Devisenreserven (variante) |
| `WB:FI.RES.TOTL.MO` | Total reserves in months of imports | months of imports | · | 178 | 1960–2025 | 6/6, ≥2025 |  | Devisenreserven (variante) |
| `PWT:rgdpe` | Expenditure-side real GDP at chained PPPs (in million 2021 USD) | million 2021 US dollars | · | 185 | 1950–2023 | 6/6, ≥2023 |  | Wirtschaftsleistung und Wachstum (varia… |
| `PWT:rgdpna` | Real GDP at constant 2021 national prices (in million 2021 USD) | million 2021 US dollars | · | 185 | 1950–2023 | 6/6, ≥2023 |  | Wirtschaftsleistung und Wachstum (varia… |
| `PWT:rgdpo` | Output-side real GDP at chained PPPs (in million 2021 USD) | million 2021 US dollars | · | 185 | 1950–2023 | 6/6, ≥2023 |  | Wirtschaftsleistung und Wachstum (varia… |
| `UNDP:gnipc` | Gross national income (GNI) per capita | 2021 PPP dollars | ↑ gut | 193 | 1990–2023 | 6/6, ≥2023 |  | BIP pro Kopf (variante); Menschliche En… |
| `WB:NY.GDP.MKTP.CD` | GDP (current US$) | current US dollars | · | 212 | 1960–2025 | 6/6, ≥2025 |  | Wirtschaftsleistung und Wachstum (haupt) |
| `WB:NY.GDP.MKTP.KD` | GDP (constant 2015 US$) | constant 2015 US dollars | · | 211 | 1960–2025 | 6/6, ≥2025 |  | Wirtschaftsleistung und Wachstum (varia… |
| `WB:NY.GDP.MKTP.KD.ZG` | GDP growth (annual %) | annual % change | · | 212 | 1961–2025 | 6/6, ≥2025 |  | Wirtschaftsleistung und Wachstum (haupt) |
| `WB:NY.GDP.PCAP.CD` | GDP per capita (current US$) | current US dollars per pers… | · | 212 | 1960–2025 | 6/6, ≥2025 |  | BIP pro Kopf (variante); Menschliche En… |
| `WB:NY.GDP.PCAP.KD` | GDP per capita (constant 2015 US$) | constant 2015 US dollars pe… | · | 211 | 1960–2025 | 6/6, ≥2025 |  | BIP pro Kopf (variante) |
| `WB:NY.GDP.PCAP.KD.ZG` | GDP per capita growth (annual %) | annual % change | · | 212 | 1961–2025 | 6/6, ≥2025 |  | BIP pro Kopf (verwandt); Wirtschaftslei… |
| `WB:NY.GDP.PCAP.PP.CD` | GDP per capita, PPP (current international $) | current international dolla… | · | 202 | 1990–2025 | 6/6, ≥2025 |  | BIP pro Kopf (haupt) |
| `WB:NY.GDP.PCAP.PP.KD` | GDP per capita, PPP (constant 2021 international $) | constant 2021 international… | · | 198 | 1990–2025 | 6/6, ≥2025 |  | BIP pro Kopf (variante) |
| `WB:NY.GNP.MKTP.CD` | GNI (current US$) | current US dollars | · | 207 | 1960–2025 | 6/6, ≥2025 |  | Wirtschaftsleistung und Wachstum (teil) |
| `WB:NY.GNP.PCAP.CD` | GNI per capita, Atlas method (current US$) | current US dollars per pers… | · | 206 | 1962–2025 | 6/6, ≥2025 |  | BIP pro Kopf (variante) |
| `PWT:pl_gdpo` | Price level of CGDPo (PPP/XR, price level of USA GDPo in 2021 = 1) |  | · | 185 | 1950–2023 | 6/6, ≥2023 |  | Preisniveau (haupt) |
| `WB:FP.CPI.TOTL` | Consumer price index (2010 = 100) |  | · | 191 | 1960–2025 | 5/6, ≥2025 (ohne ARG) |  | Inflation und Preise (teil) |
| `WB:FP.CPI.TOTL.ZG` | Inflation, consumer prices (annual %) | annual % change | · | 192 | 1960–2025 | 6/6, ≥2024 |  | Inflation und Preise (haupt) |
| `WB:NY.GDP.DEFL.KD.ZG` | Inflation, GDP deflator (annual %) | annual % change | · | 211 | 1961–2025 | 6/6, ≥2025 |  | Inflation und Preise (variante) |
| `WB:PA.NUS.FCRF` | Official exchange rate (LCU per US$, period average) | local currency units per US… | · | 212 | 1960–2025 | 6/6, ≥2025 |  | Wechselkurs und Währung (haupt) |
| `WB:BX.KLT.DINV.CD.WD` | Foreign direct investment, net inflows (BoP, current US$) | current US dollars | · | 204 | 1970–2025 | 6/6, ≥2025 |  | Investitionen und Kapital (haupt) |
| `WB:NE.GDI.TOTL.CD` | Gross capital formation (current US$) | current US dollars | · | 186 | 1960–2025 | 6/6, ≥2024 |  | Investitionen und Kapital (variante) |
| `WB:NE.GDI.TOTL.ZS` | Gross capital formation (% of GDP) | percent of GDP | · | 186 | 1960–2025 | 6/6, ≥2024 |  | Investitionen und Kapital (haupt) |
| `WB:NY.ADJ.AEDU.GN.ZS` | Adjusted savings: education expenditure (% of GNI) | percent of GNI | · | 200 | 1970–2021 | 6/6, ≥2021 |  | Bildung (teil); Staatsausgaben (teil) |
| `PWT:ccon` | Real consumption of households and government, at current PPPs (in mi… | million 2021 US dollars | · | 185 | 1950–2023 | 6/6, ≥2023 |  | Wirtschaftsleistung und Wachstum (teil) |
| `PWT:cn` | Capital stock at current PPPs (in million 2021 USD) | million 2021 US dollars | · | 180 | 1950–2023 | 6/6, ≥2023 |  | Investitionen und Kapital (teil) |
| `PWT:csh_c` | Share of household consumption at current PPPs | fraction of GDP | · | 185 | 1950–2023 | 6/6, ≥2023 |  | Wirtschaftsleistung und Wachstum (teil) |
| `PWT:csh_g` | Share of government consumption at current PPPs | fraction of GDP | · | 185 | 1950–2023 | 6/6, ≥2023 |  | Staatsausgaben (variante) |
| `PWT:csh_i` | Share of gross capital formation at current PPPs | fraction of GDP | · | 185 | 1950–2023 | 6/6, ≥2023 |  | Investitionen und Kapital (variante) |
| `PWT:csh_m` | Share of merchandise imports at current PPPs | fraction of GDP | · | 185 | 1950–2023 | 6/6, ≥2023 |  | Importe (teil) |
| `PWT:csh_x` | Share of merchandise exports at current PPPs | fraction of GDP | · | 185 | 1950–2023 | 6/6, ≥2023 |  | Exporte (teil) |
| `PWT:ctfp` | TFP level at current PPPs (USA = 1) |  | · | 120 | 1954–2023 | 6/6, ≥2023 |  | Produktivität (haupt) |
| `PWT:cwtfp` | Welfare-relevant TFP levels at current PPPs (USA = 1) |  | · | 120 | 1954–2023 | 6/6, ≥2023 |  | Produktivität (variante) |
| `PWT:delta` | Average depreciation rate of the capital stock | fraction per year | · | 180 | 1950–2023 | 6/6, ≥2023 |  | Investitionen und Kapital (teil) |
| `PWT:emp` | Number of persons engaged (in millions) | millions of persons | · | 184 | 1950–2023 | 6/6, ≥2023 |  | Arbeit und Beschäftigung (teil) |
| `PWT:hc` | Human capital index, based on years of schooling and returns to educa… |  | · | 145 | 1950–2023 | 6/6, ≥2023 |  | Bildung (variante); Produktivität (verw… |
| `PWT:irr` | Real internal rate of return | fraction per year | · | 139 | 1950–2023 | 6/6, ≥2023 |  | Investitionen und Kapital (teil) |
| `PWT:labsh` | Share of labour compensation in GDP at current national prices | fraction of GDP | · | 140 | 1950–2023 | 6/6, ≥2023 |  | Produktivität (verwandt); Löhne (verwan… |
| `PWT:xr` | Exchange rate, national currency/USD (market and estimated) | national currency units per… | · | 185 | 1950–2023 | 6/6, ≥2023 |  | Wechselkurs und Währung (variante) |
| `WB:NV.AGR.TOTL.ZS` | Agriculture, forestry, and fishing, value added (% of GDP) | percent of GDP | · | 204 | 1960–2025 | 6/6, ≥2024 |  | Landwirtschaft (haupt) |
| `WB:NV.IND.MANF.ZS` | Manufacturing, value added (% of GDP) | percent of GDP | · | 202 | 1960–2025 | 6/6, ≥2024 |  | Industrie (teil) |
| `WB:NV.IND.TOTL.ZS` | Industry (including construction), value added (% of GDP) | percent of GDP | · | 206 | 1960–2025 | 6/6, ≥2024 |  | Industrie (haupt) |
| `WB:NV.SRV.TOTL.ZS` | Services, value added (% of GDP) | percent of GDP | · | 203 | 1960–2025 | 6/6, ≥2024 |  | Dienstleistungen (haupt) |

## Public Finance

| Code | Name | Einheit | Richtung | Länder | Zeitraum | Fokus | Issues | Begriff |
|---|---|---|---|---:|---|---|---:|---|
| `WB:DT.ODA.ALLD.CD` | Net official development assistance and official aid received (curren… | current US dollars | · | 179 | 1960–2023 | 5/6, ≥2023 (ohne DEU) |  | Entwicklungshilfe (variante) |
| `WB:DT.ODA.ODAT.GN.ZS` | Net ODA received (% of GNI) | percent of GNI | · | 161 | 1960–2023 | 5/6, ≥2023 (ohne DEU) |  | Entwicklungshilfe (haupt) |
| `WB:DT.ODA.ODAT.PC.ZS` | Net ODA received per capita (current US$) | current US dollars per pers… | · | 169 | 1960–2023 | 5/6, ≥2023 (ohne DEU) |  | Entwicklungshilfe (variante) |
| `WB:GC.DOD.TOTL.GD.ZS` | Central government debt, total (% of GDP) | percent of GDP | · | 109 | 1970–2024 | 5/6, ≥1990 (ohne ARG) |  | Staatsschulden (haupt) |
| `WB:GC.TAX.TOTL.GD.ZS` | Tax revenue (% of GDP) | percent of GDP | · | 161 | 1972–2024 | 6/6, ≥2007 |  | Steuern (haupt) |
| `WB:GC.XPN.TOTL.GD.ZS` | Expense (% of GDP) | percent of GDP | · | 161 | 1972–2024 | 6/6, ≥2007 |  | Staatsausgaben (haupt) |

## Trade & External Sector

| Code | Name | Einheit | Richtung | Länder | Zeitraum | Fokus | Issues | Begriff |
|---|---|---|---|---:|---|---|---:|---|
| `WB:BM.GSR.TRVL.ZS` | Travel services (% of service imports, BoP) | percent of service imports | · | 197 | 1960–2025 | 6/6, ≥2025 |  | Tourismus (teil) |
| `WB:BM.TRF.PWKR.CD.DT` | Personal remittances, paid (current US$) | current US dollars | · | 201 | 1966–2025 | 6/6, ≥2025 | 1 | Geldsendungen von Migranten (verwandt) |
| `WB:BX.GSR.TRVL.ZS` | Travel services (% of service exports, BoP) | percent of service exports | · | 197 | 1960–2025 | 6/6, ≥2025 | 1 | Tourismus (teil) |
| `WB:BX.TRF.PWKR.CD.DT` | Personal remittances, received (current US$) | current US dollars | · | 198 | 1970–2025 | 6/6, ≥2025 |  | Geldsendungen von Migranten (haupt) |
| `WB:BX.TRF.PWKR.DT.GD.ZS` | Personal remittances, received (% of GDP) | percent of GDP | · | 198 | 1970–2025 | 6/6, ≥2025 |  | Geldsendungen von Migranten (haupt) |
| `WB:ST.INT.ARVL` | International tourism, number of arrivals | arrivals | · | 203 | 1995–2020 | 6/6, ≥2019 |  | Tourismus (haupt) |
| `WB:ST.INT.DPRT` | International tourism, number of departures | departures | · | 133 | 1995–2020 | 6/6, ≥2019 |  | Tourismus (teil) |
| `WB:ST.INT.RCPT.CD` | International tourism, receipts (current US$) | current US dollars | · | 203 | 1995–2020 | 6/6, ≥2019 |  | Tourismus (variante) |
| `WB:ST.INT.XPND.CD` | International tourism, expenditures (current US$) | current US dollars | · | 199 | 1995–2020 | 6/6, ≥2019 |  | Tourismus (teil) |
| `WB:TX.MNF.TECH.ZS.UN` | Medium and high-tech exports (% manufactured exports) | % of manufactured exports | · | 153 | 1990–2024 | 6/6, ≥2024 |  | Exporte (teil) |
| `WB:BN.CAB.XOKA.GD.ZS` | Current account balance (% of GDP) | percent of GDP | · | 199 | 1960–2025 | 6/6, ≥2025 |  | Leistungsbilanz (haupt) |
| `WB:TG.VAL.TOTL.GD.ZS` | Merchandise trade (% of GDP) | % of GDP | · | 205 | 1960–2025 | 6/6, ≥2025 |  | Außenhandel (haupt) |
| `WB:TM.QTY.MRCH.XD.WD` | Import volume index (2015 = 100) |  | · | 204 | 2000–2024 | 6/6, ≥2024 | 1 | Importe (teil) |
| `WB:TM.VAL.MRCH.CD.WT` | Merchandise imports (current US$) | current US dollars | · | 207 | 1960–2025 | 6/6, ≥2025 |  | Importe (haupt) |
| `WB:TX.QTY.MRCH.XD.WD` | Export volume index (2015 = 100) |  | · | 204 | 2000–2024 | 6/6, ≥2024 | 1 | Exporte (teil) |
| `WB:TX.VAL.MRCH.CD.WT` | Merchandise exports (current US$) | current US dollars | · | 207 | 1960–2025 | 6/6, ≥2025 |  | Exporte (haupt) |

## Lesehinweise je Code

Aus `key_info` (Zeilen mit „Note:“), nicht behobenen known_issues und dem Begriffe-Pilot („nicht verwechseln“). Nur Codes mit Hinweis.

- `EI:coal_production`: nicht verwechseln: Verbrauch (für Verbrennen: `OWID_CO2:coal_co2` oder `EI:coal_share_energy`). Alte OWID-Ausgabe, wird nicht mehr aktualisiert.
- `EI:gas_production`: nicht verwechseln: Verbrauch und Gaseinnahmen (`WB:NY.GDP.NGAS.RT.ZS`).
- `EI:oil_production`: nicht verwechseln: Verbrauch und Öleinnahmen (`WB:NY.GDP.PETR.RT.ZS`).
- `ILO:EAP_DWAP_SEX_AGE_RT`: The database holds only the total slice (both sexes, all ages 15+); the source also breaks values down by sex and age group. · known_issue 77: ILO: source value labour force participation 100 % (Montserrat 2001, 2011)
- `ILO:EAR_EHRA_SEX_NB`: Currency changes over time (e.g. redenominations) can distort trends within a country; not checked in the source.
- `ILO:EMP_2EMP_SEX_STE_NB`: The database holds only the total slice (both sexes, all statuses combined).
- `ILO:EMP_TEMP_SEX_ECO_NB`: The database holds only the total slice (both sexes, all economic activities); it is not a sector breakdown.
- `ILO:HOW_2TOT_SEX_NB`: The catalogue and the raw file contain 2026 and 2027, i.e. years after the Nov. 2025 release; the source material read here does not say whether these are projections.
- `ILO:HOW_TEMP_SEX_ECO_NB`: The database holds only the total slice (both sexes, all economic activities).
- `ILO:ILR_TUMT_NOC_RT`: The catalogue lists data only up to 2020 and the last update is June 2024, so recent years are missing.
- `ILO:SDG_0831_SEX_ECO_RT`: The database holds only the total slice (both sexes, all economic activities).
- `ILO:SDG_0852_SEX_AGE_RT`: The database holds only the total slice (both sexes, ages 15+). · known_issue 78: ILO: source value unemployment rate 0.0 (Sierra Leone 2004) · nicht verwechseln: Erwerbsquote (EAP_DWAP) und nationalen Arbeitslosenzahlen (Registerarbeitslose), die anders definiert sein können.
- `PWT:avh`: Used together with employment (emp) and the human capital index (hc) to measure labor input.
- `PWT:ccon`: Values are in millions of US dollars, not per person; divide by population (pop) for per-person comparisons.
- `PWT:csh_c`: Expressed as a fraction (1 = 100 percent of GDP); the shares of consumption, investment, government, exports and imports are reported together.
- `PWT:csh_g`: Expressed as a fraction (1 = 100 percent of GDP).
- `PWT:csh_i`: Expressed as a fraction (1 = 100 percent of GDP); can be slightly below zero in single years.
- `PWT:csh_m`: In the database all values are negative (imports are subtracted from GDP), so a larger import share means a more negative number.
- `PWT:csh_x`: Expressed as a fraction (1 = 100 percent of GDP).
- `PWT:hc`: nicht verwechseln: Schuljahre (yr_sch, nicht in der DB).
- `PWT:rgdpe`: Chained PPP real GDP holds prices constant over time; the C variables (current PPPs) are better for comparisons within one year.
- `PWT:rgdpna`: It uses national prices, so it is not designed for comparing income levels between countries.
- `PWT:rgdpo`: It also accounts for export and import prices, so it can differ from expenditure-side GDP (rgdpe).
- `PWT:xr`: Different currencies have very different scales, so values are not comparable across countries.
- `UNDP:gnipc`: The HDI caps income at 75,000 dollars and uses its logarithm, but the raw values here are not capped (maximum 175,851 for Liechtenstein, 2020).
- `WB:BM.GSR.TRVL.ZS`: A high share can reflect much outbound tourism or a small base of other service imports; it says nothing about the absolute amount.
- `WB:BM.TRF.PWKR.CD.DT`: Current US dollars, not adjusted for inflation; transfers through informal channels are likely missing. · known_issue 66: Values no longer supplied by the World Bank: 513 country-years
- `WB:BN.CAB.XOKA.GD.ZS`: Values can be far outside -100 to 100 for very small or resource-exporting economies.
- `WB:BX.GSR.TRVL.ZS`: A share, not an amount; a high value shows dependence on tourism within service exports. · known_issue 70: Values above 100 % as supplied by the World Bank: Albania 1997–1998
- `WB:BX.KLT.DINV.CD.WD`: Net inflows can be negative when foreign investors withdraw more than they invest; current US dollars, not adjusted for inflation. · nicht verwechseln: Herkunft der Investoren: nur Zufluss je Empfängerland, nicht nach Geberland.
- `WB:BX.TRF.PWKR.CD.DT`: Current US dollars, not adjusted for inflation; money sent through informal channels is likely not fully captured.
- `WB:BX.TRF.PWKR.DT.GD.ZS`: Shows how dependent an economy is on remittances; for amounts use the current US$ series.
- `WB:DT.ODA.ALLD.CD`: Net values can be negative when repayments exceed new disbursements; current US dollars, not adjusted for inflation.
- `WB:DT.ODA.ODAT.GN.ZS`: Shows aid dependence; net values can be negative when repayments exceed disbursements.
- `WB:DT.ODA.ODAT.PC.ZS`: Net values can be negative; current US dollars, not adjusted for inflation.
- `WB:FI.RES.TOTL.CD`: For scale-independent comparison use reserves in months of imports or as a share of external debt.
- `WB:FI.RES.TOTL.DT.ZS`: Values above 100 mean reserves exceed total external debt; available mainly for countries reporting to the debt statistics.
- `WB:FI.RES.TOTL.MO`: A common measure of how well a country can withstand a sudden stop in foreign currency inflows.
- `WB:FP.CPI.TOTL`: Index levels only show change within a country over time; they cannot be used to compare price levels between countries.
- `WB:FP.CPI.TOTL.ZG`: Negative values mean falling prices (deflation); hyperinflation years produce very large values.
- `WB:GC.DOD.TOTL.GD.ZS`: Because only central government is covered, federal countries look less indebted than with general government debt figures. · nicht verwechseln: Gesamtstaat: nur Zentralregierung, nur 109 Länder.
- `WB:GC.TAX.TOTL.GD.ZS`: Coverage of government levels can differ between countries, which limits comparability.
- `WB:GC.XPN.TOTL.GD.ZS`: "Expense" in this accounting sense excludes purchases of assets, so it is not the same as total government spending.
- `WB:NE.GDI.TOTL.CD`: Can be negative when inventories fall strongly.
- `WB:NE.GDI.TOTL.ZS`: The investment rate; can be negative in rare cases when inventories fall strongly.
- `WB:NV.IND.MANF.ZS`: Manufacturing is a part of industry (NV.IND.TOTL.ZS), which also includes mining, construction and utilities.
- `WB:NV.IND.TOTL.ZS`: Oil and mining economies show high industry shares without being industrialised; use manufacturing (NV.IND.MANF.ZS) for that question.
- `WB:NV.SRV.TOTL.ZS`: Agriculture, industry and services do not always add up to exactly 100, because taxes and subsidies on products are part of GDP but not of sector value added.
- `WB:NY.ADJ.AEDU.GN.ZS`: Part of the adjusted net savings framework, where education spending is treated as investment in human capital; not identical to UNESCO public education spending figures.
- `WB:NY.GDP.DEFL.KD.ZG`: Can differ strongly from consumer price inflation (FP.CPI.TOTL.ZG), e.g. when export prices such as oil change; hyperinflation produces extreme values.
- `WB:NY.GDP.MINR.RT.ZS`: A modelled figure, not a reported one; it measures resource dependence, not government revenue.
- `WB:NY.GDP.MKTP.CD`: Exchange-rate movements change the dollar value even without real change; for growth use constant prices, for living standards use per capita or PPP series. · nicht verwechseln: BIP pro Kopf (`K_BIP_KOPF`); laufende Dollar, für Wachstum die Reihe zu konstanten Preisen.
- `WB:NY.GDP.MKTP.KD`: Suited for comparing real growth over time within a country; not adjusted for price level differences between countries (use PPP series for that).
- `WB:NY.GDP.MKTP.KD.ZG`: Negative values mean the economy shrank; wars, disasters or crises produce extreme values.
- `WB:NY.GDP.NGAS.RT.ZS`: Moves strongly with world energy prices, so changes over time do not necessarily reflect changes in production.
- `WB:NY.GDP.PCAP.CD`: Exchange-rate based; for comparing living standards between countries the PPP series (NY.GDP.PCAP.PP.KD) is usually more suitable. · nicht verwechseln: dem BIP insgesamt (NY.GDP.MKTP.CD) und dem BNE pro Kopf nach der Atlas-Methode, auf dem die Einkommensgruppen beruhen. · nicht verwechseln: Nur Einkommen. Der HDI mischt Lebenserwartung, Bildung und Einkommen.
- `WB:NY.GDP.PCAP.KD`: Best for real development of income per person within a country over time.
- `WB:NY.GDP.PCAP.KD.ZG`: Lower than total GDP growth when the population grows; negative values mean output per person fell.
- `WB:NY.GDP.PCAP.PP.CD`: Current international dollars; for real change over time use the constant PPP series (NY.GDP.PCAP.PP.KD). · nicht verwechseln: NY.GDP.PCAP.CD (zum Wechselkurs umgerechnet). Wegen der Verkettung passt die Reihe für historische Jahre laut Weltbank nicht unbedingt zu anderen Reihen der Gesamtrechnung in der Datenbank.
- `WB:NY.GDP.PCAP.PP.KD`: The usual choice for comparing living standards across countries and over time; values change when a new ICP round is adopted.
- `WB:NY.GDP.PETR.RT.ZS`: Moves strongly with the oil price; a common measure of oil dependence.
- `WB:NY.GDP.TOTL.RT.ZS`: The component series are World Bank staff estimates (Changing Wealth of Nations), so this total is a modelled figure too. · nicht verwechseln: Fördermengen einzelner Rohstoffe (nicht in der DB, außer Kohle/Öl/Gas über EI).
- `WB:NY.GNP.MKTP.CD`: Differs clearly from GDP in countries with large foreign-owned sectors or many workers abroad.
- `WB:NY.GNP.PCAP.CD`: The World Bank uses this series for its income group classification of countries.
- `WB:PA.NUS.FCRF`: Values are in each country's own currency, so levels cannot be compared across countries; currency redenominations and hyperinflation produce extreme values.
- `WB:SI.DST.10TH.10`: Some countries measure income and others consumption, and surveys are not held every year, which limits comparisons across countries and years.
- `WB:SI.DST.FRST.20`: Some countries measure income and others consumption, and surveys are not held every year, which limits comparisons.
- `WB:SI.POV.DDAY`: nicht verwechseln: der früheren Fassung desselben Codes (2,15 US$, Kaufkraft von 2017). Laut Weltbank sind die Quoten wegen der neuen PPP nicht mit früheren Ausgaben vergleichbar.
- `WB:SI.POV.GAPS`: The World Bank changed the line from $2.15 (2017 PPP) to $3.00 (2021 PPP); values from different line versions must not be mixed.
- `WB:SI.POV.GINI`: Some countries measure income, others consumption; mixing both limits comparability. · known_issue 2: Gini (WB) sehr dünn besetzt
- `WB:SI.POV.NAHC`: National poverty lines differ widely, so levels are suited for trends within a country, not for comparing countries.
- `WB:SL.AGR.EMPL.FE.ZS`: Modelled values fill gaps where no survey exists, so they are smoother and less certain than direct observations; agriculture, industry and services together cover all employment.
- `WB:SL.AGR.EMPL.MA.ZS`: Modelled values fill gaps where no survey exists, so they are smoother and less certain than direct observations.
- `WB:SL.AGR.EMPL.ZS`: Modelled values fill gaps where no survey exists, so they are smoother and less certain than direct observations; agriculture, industry and services together cover all employment.
- `WB:SL.EMP.1524.SP.FE.ZS`: A low value can reflect long schooling as well as lack of jobs, so the ratio is not a simple good-or-bad measure for young people.
- `WB:SL.EMP.1524.SP.MA.ZS`: A low value can reflect long schooling as well as lack of jobs, so the ratio is not a simple good-or-bad measure for young people.
- `WB:SL.EMP.1524.SP.ZS`: A low value can reflect long schooling as well as lack of jobs, so the ratio is not a simple good-or-bad measure for young people.
- `WB:SL.EMP.MPYR.ZS`: Employers are a subgroup of the self-employed.
- `WB:SL.EMP.SELF.ZS`: Self-employed and wage and salaried workers together make up total employment.
- `WB:SL.EMP.WORK.ZS`: Wage and salaried workers and the self-employed together make up total employment.
- `WB:SL.IND.EMPL.FE.ZS`: Modelled values fill gaps where no survey exists and are less certain than direct observations.
- `WB:SL.IND.EMPL.MA.ZS`: Modelled values fill gaps where no survey exists and are less certain than direct observations.
- `WB:SL.IND.EMPL.ZS`: Modelled values fill gaps where no survey exists and are less certain than direct observations.
- `WB:SL.SRV.EMPL.FE.ZS`: Modelled values fill gaps where no survey exists and are less certain than direct observations.
- `WB:SL.SRV.EMPL.MA.ZS`: Modelled values fill gaps where no survey exists and are less certain than direct observations.
- `WB:SL.SRV.EMPL.ZS`: Modelled values fill gaps where no survey exists and are less certain than direct observations.
- `WB:SL.TLF.CACT.ZS`: Participation depends strongly on age structure, schooling and retirement, so differences between countries are not simply good or bad.
- `WB:SL.UEM.1524.FE.ZS`: Because students who are not looking for work are outside the labor force, the rate can be high even when few young people in total are unemployed.
- `WB:SL.UEM.1524.MA.ZS`: Because students who are not looking for work are outside the labor force, the rate can be high even when few young people in total are unemployed.
- `WB:SL.UEM.1524.ZS`: Because students who are not looking for work are outside the labor force, the rate can be high even when few young people in total are unemployed.
- `WB:SL.UEM.TOTL.FE.ZS`: National unemployment figures can differ from these modelled ILO estimates.
- `WB:SL.UEM.TOTL.MA.ZS`: National unemployment figures can differ from these modelled ILO estimates.
- `WB:ST.INT.ARVL`: nicht verwechseln: Einwohnerzahl; Ankünfte zählen Reisen, nicht Personen.
- `WB:TG.VAL.TOTL.GD.ZS`: Because exports and imports are added, values can exceed 100, especially for small trading hubs.
- `WB:TM.QTY.MRCH.XD.WD`: The base year 2015 equals 100; values show change over time within a country, not levels that can be compared across countries. · known_issue 65: Values no longer supplied by the World Bank: 2000–2004
- `WB:TM.VAL.MRCH.CD.WT`: Absolute values scale with economy size; for comparisons across countries relate them to GDP or population.
- `WB:TX.QTY.MRCH.XD.WD`: The base year 2015 equals 100; values show change over time within a country, and very small exporters can show extreme index values. · known_issue 64: Values no longer supplied by the World Bank: 2000–2004
- `WB:TX.VAL.FUEL.ZS.UN`: A high share signals dependence on fuel exports rather than export size. · known_issue 69: Values above 100 % as supplied by the World Bank: Laos 1962–1973, Qatar 1972
- `WB:TX.VAL.MRCH.CD.WT`: Absolute values scale with economy size; for comparisons across countries relate them to GDP or population.
- `WEF_GGGI:gggi_pos`: In the project database this subindex was previously labelled as Political Empowerment; the QoG codebook assigns gggi_pos to Economic Participation and Opportunity.
- `WID:rhwealj992:p0p100`: Because the bottom 50% can hold zero or negative net wealth, the ratio can become extremely large or negative. · known_issue 90: WID: wealth ratio top 10 % / bottom 50 % is negative or extreme where bottom wealth is negative
- `WID:shwealj992:p0p50`: known_issue 89: WID: negative wealth share of the bottom 50 % is a source value (218 values, 14 countries)

## Nicht behobene known_issues der ganzen Quelle

- ILO: 31: ILO obs_status: B/U are ILO flags, A is ambiguous, some datasets are model estimates · 75: ILO: Kosovo (KOS) is not loaded · 76: ILO: clean-up of 14.11.2026 (duplicates and withdrawn values removed)
- WID: 88: WID: many income series are extrapolated or imputed but stored with obs_status A · 92: WID: further source values outside the expected range (negative values, Gini above 1) · 93: WID: spllinf992 percentile codes exist only for France; female labour income share not loaded
