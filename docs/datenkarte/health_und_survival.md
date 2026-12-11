# Datenkarte: Health & Survival

**Erzeugt** 11.12.2026 12:39 von `scripts/datenkarte.py` aus der DB, nie von Hand ändern · Fingerabdruck `28ddf98267191e40` · Abdeckung Stand 2026-12-11 · Übersicht und Arbeitsablauf: `docs/DATENKARTE.md`

**149 aktive Codes** aus 8 Quellen (WB 56, WHO 49, FAO_FOOD_GRP 26, UNDP 12, FAO_FOOD 3, GHI 1, SAMAYO 1, WEF_GGGI 1); 129 mit allen 6 Fokusländern; 6 mit nicht behobenem known_issue.

Spalten: Richtung (↑ gut = höher ist besser, · = neutral), Fokus = Fokusländer mit Werten, ≥J = jedes davon hat Werte bis mindestens J (letzten Wert je Land nehmen, CI-95), Issues = nicht behobene known_issues am Code (meist accepted), Begriff = Rolle in der Begriffsebene (Pilot). Lesehinweise und known_issues stehen unter der Tabelle.

## Disease & Burden

| Code | Name | Einheit | Richtung | Länder | Zeitraum | Fokus | Issues | Begriff |
|---|---|---|---|---:|---|---|---:|---|
| `WB:SH.DYN.AIDS.FE.ZS` | Women's share of population ages 15+ living with HIV (%) | percent of people ages 15+… | · | 172 | 1990–2024 | 6/6, ≥2024 |  | HIV und Aids (teil) |
| `WB:SH.DYN.AIDS.ZS` | Prevalence of HIV, total (% of population ages 15-49) | percent of population ages… | ↑ schlecht | 153 | 1990–2024 | 6/6, ≥2024 |  | HIV und Aids (haupt) |
| `WB:SH.DYN.NCOM.FE.ZS` | Mortality from CVD, cancer, diabetes or CRD between exact ages 30 and… | percent | ↑ schlecht | 185 | 2000–2021 | 6/6, ≥2021 |  | Chronische Krankheiten (teil) |
| `WB:SH.DYN.NCOM.MA.ZS` | Mortality from CVD, cancer, diabetes or CRD between exact ages 30 and… | percent | ↑ schlecht | 185 | 2000–2021 | 6/6, ≥2021 |  | Chronische Krankheiten (teil) |
| `WB:SH.DYN.NCOM.ZS` | Mortality from CVD, cancer, diabetes or CRD between exact ages 30 and… | percent | ↑ schlecht | 185 | 2000–2021 | 6/6, ≥2021 |  | Chronische Krankheiten (haupt) |
| `WB:SH.HIV.1524.FE.ZS` | Prevalence of HIV, female (% ages 15-24) | percent of females ages 15-… | ↑ schlecht | 146 | 1990–2024 | 5/6, ≥2024 (ohne DEU) |  | HIV und Aids (teil) |
| `WB:SH.HIV.1524.MA.ZS` | Prevalence of HIV, male (% ages 15-24) | percent of males ages 15-24 | ↑ schlecht | 146 | 1990–2024 | 5/6, ≥2024 (ohne DEU) |  | HIV und Aids (teil) |
| `WB:SH.HIV.ARTC.ZS` | Antiretroviral therapy coverage (% of people living with HIV) | percent of people living wi… | ↑ gut | 144 | 2000–2024 | 6/6, ≥2023 |  | HIV und Aids (teil) |
| `WB:SH.HIV.INCD.ZS` | Incidence of HIV, ages 15-49 (per 1,000 uninfected population ages 15… | new infections per 1,000 un… | ↑ schlecht | 146 | 1990–2024 | 6/6, ≥2023 |  | HIV und Aids (variante) |
| `WB:SH.MLR.INCD.P3` | Incidence of malaria (per 1,000 population at risk) | new cases per 1,000 populat… | ↑ schlecht | 107 | 2000–2024 | 5/6, ≥2024 (ohne DEU) |  | Malaria (haupt) |
| `WB:SH.STA.DIAB.ZS` | Diabetes prevalence (% of population ages 20 to 79) | percent of population ages… | ↑ schlecht | 208 | 2000–2024 | 6/6, ≥2024 |  | Diabetes (variante) |
| `WB:SH.TBS.CURE.ZS` | Tuberculosis treatment success rate (% of new cases) | percent of new cases | ↑ gut | 209 | 2000–2023 | 6/6, ≥2023 |  | Tuberkulose (teil) |
| `WB:SH.TBS.DTEC.ZS` | Tuberculosis case detection rate (%, all forms) | percent of estimated incide… | · | 208 | 2000–2024 | 6/6, ≥2024 |  | Tuberkulose (teil) |
| `WB:SH.TBS.INCD` | Incidence of tuberculosis (per 100,000 people) | new cases per 100,000 people | ↑ schlecht | 208 | 2000–2024 | 6/6, ≥2024 |  | Tuberkulose (haupt) |
| `WHO:NCD_DIABETES_PREVALENCE_AGESTD` | Prevalence of diabetes, age-standardized | percent | ↑ schlecht | 199 | 1990–2022 | 6/6, ≥2022 |  | Diabetes (haupt) |
| `WHO:NCD_DIABETES_PREVALENCE_AGESTD_SEX_FMLE` | Prevalence of diabetes, age-standardized, female | percent | ↑ schlecht | 199 | 1990–2022 | 6/6, ≥2022 |  |  |
| `WHO:NCD_DIABETES_PREVALENCE_AGESTD_SEX_MLE` | Prevalence of diabetes, age-standardized, male | percent | ↑ schlecht | 199 | 1990–2022 | 6/6, ≥2022 |  |  |
| `WHO:NCD_DIABETES_TREATMENT_AGESTD` | Diabetes treatment coverage, age-standardized | percent | ↑ gut | 199 | 1990–2022 | 6/6, ≥2022 |  | Diabetes (teil) |
| `WHO:NCD_DIABETES_TREATMENT_AGESTD_SEX_FMLE` | Diabetes treatment coverage, age-standardized, female | percent | ↑ gut | 199 | 1990–2022 | 6/6, ≥2022 |  |  |
| `WHO:NCD_DIABETES_TREATMENT_AGESTD_SEX_MLE` | Diabetes treatment coverage, age-standardized, male | percent | ↑ gut | 199 | 1990–2022 | 6/6, ≥2022 |  |  |
| `WHO:TB_c_new_tsr` | Tuberculosis treatment success rate: new TB cases (%) | percent | ↑ gut | 198 | 1995–2023 | 6/6, ≥2023 | 1 | Tuberkulose (teil) |
| `WHO:TB_c_newinc` | Tuberculosis - new and relapse cases | cases | · | 197 | 2000–2025 | 6/6, ≥2024 |  | Tuberkulose (variante) |
| `WHO:WHS3_41` | Diphtheria - number of reported cases | cases | · | 213 | 1974–2025 | 6/6, ≥2025 |  | Masern und Kinderkrankheiten (teil) |
| `WHO:WHS3_43` | Pertussis - number of reported cases | cases | · | 213 | 1974–2025 | 6/6, ≥2025 |  | Masern und Kinderkrankheiten (teil) |
| `WHO:WHS3_53` | Mumps - number of reported cases | cases | · | 202 | 1999–2025 | 6/6, ≥2021 |  | Masern und Kinderkrankheiten (teil) |
| `WHO:WHS3_57` | Rubella - number of reported cases | cases | · | 213 | 1997–2025 | 6/6, ≥2025 |  | Masern und Kinderkrankheiten (teil) |
| `WHO:WHS3_62` | Measles - number of reported cases | cases | · | 213 | 1974–2025 | 6/6, ≥2025 |  | Impfungen (verwandt); Masern und Kinder… |
| `UNDP:le` | Life expectancy at birth | years | ↑ gut | 195 | 1990–2023 | 6/6, ≥2023 | 1 | Lebenserwartung (variante); Menschliche… |
| `WB:SH.STA.SUIC.FE.P5` | Suicide mortality rate, female (per 100,000 female population) | suicide deaths per 100,000… | ↑ schlecht | 185 | 2000–2021 | 6/6, ≥2021 |  |  |
| `WB:SH.STA.SUIC.MA.P5` | Suicide mortality rate, male (per 100,000 male population) | suicide deaths per 100,000… | ↑ schlecht | 185 | 2000–2021 | 6/6, ≥2021 |  |  |
| `WB:SH.STA.SUIC.P5` | Suicide mortality rate (per 100,000 population) | suicide deaths per 100,000… | ↑ schlecht | 185 | 2000–2021 | 6/6, ≥2021 |  | Suizid (haupt) |

## Environment & WASH

| Code | Name | Einheit | Richtung | Länder | Zeitraum | Fokus | Issues | Begriff |
|---|---|---|---|---:|---|---|---:|---|
| `WB:SH.H2O.BASW.RU.ZS` | People using at least basic drinking water services, rural (% of rura… | percent of rural population | ↑ gut | 174 | 2000–2024 | 6/6, ≥2016 |  | Trinkwasser (teil) |
| `WB:SH.H2O.BASW.UR.ZS` | People using at least basic drinking water services, urban (% of urba… | percent of urban population | ↑ gut | 184 | 2000–2024 | 6/6, ≥2024 |  | Trinkwasser (teil) |
| `WB:SH.H2O.BASW.ZS` | People using at least basic drinking water services (% of population) | percent of population | ↑ gut | 214 | 2000–2024 | 6/6, ≥2016 |  | Trinkwasser (haupt) |
| `WB:SH.H2O.SMDW.ZS` | People using safely managed drinking water services (% of population) | percent of population | ↑ gut | 151 | 2000–2024 | 4/6, ≥2024 (ohne ARG, BOL) |  | Trinkwasser (variante) |
| `WB:SH.STA.BASS.RU.ZS` | People using at least basic sanitation services, rural (% of rural po… | percent of rural population | ↑ gut | 171 | 2000–2024 | 6/6, ≥2016 |  | Toiletten und Abwasser (teil) |
| `WB:SH.STA.BASS.UR.ZS` | People using at least basic sanitation services, urban (% of urban po… | percent of urban population | ↑ gut | 182 | 2000–2024 | 6/6, ≥2024 |  | Toiletten und Abwasser (teil) |
| `WB:SH.STA.BASS.ZS` | People using at least basic sanitation services (% of population) | percent of population | ↑ gut | 214 | 2000–2024 | 6/6, ≥2016 |  | Toiletten und Abwasser (haupt) |
| `WB:SH.STA.SMSS.ZS` | People using safely managed sanitation services (% of population) | percent of population | ↑ gut | 146 | 2000–2024 | 5/6, ≥2016 (ohne BOL) |  | Toiletten und Abwasser (variante) |
| `WB:SH.STA.WASH.P5` | Mortality rate attributed to unsafe water, unsafe sanitation and lack… | deaths per 100,000 populati… | ↑ schlecht | 183 | 2019–2019 | 6/6, ≥2019 |  | Trinkwasser und Toiletten (verwandt) |
| `WHO:WSH_SANITATION_BASIC` | Population using at least basic sanitation services (%) | percent | ↑ gut | 226 | 2000–2024 | 6/6, ≥2016 |  | Toiletten und Abwasser (variante) |
| `WHO:WSH_WATER_BASIC` | Population using at least basic drinking-water services (%) | percent | ↑ gut | 226 | 2000–2024 | 6/6, ≥2016 |  | Trinkwasser (variante) |

## Health System

| Code | Name | Einheit | Richtung | Länder | Zeitraum | Fokus | Issues | Begriff |
|---|---|---|---|---:|---|---|---:|---|
| `WB:SH.MED.BEDS.ZS` | Hospital beds (per 1,000 people) | beds per 1,000 people | · | 200 | 1960–2023 | 6/6, ≥2020 |  | Gesundheitssystem (teil) |
| `WB:SH.MED.NUMW.P3` | Nurses and midwives (per 1,000 people) | nurses and midwives per 1,0… | · | 198 | 1990–2023 | 6/6, ≥2021 |  | Gesundheitssystem (teil) |
| `WB:SH.MED.PHYS.ZS` | Physicians (per 1,000 people) | physicians per 1,000 people | · | 207 | 1960–2023 | 6/6, ≥2021 |  | Gesundheitssystem (teil) |
| `WB:SH.XPD.CHEX.GD.ZS` | Current health expenditure (% of GDP) | percent of GDP | · | 193 | 2000–2024 | 6/6, ≥2023 |  | Gesundheitssystem (haupt); Staatsausgab… |
| `WB:SH.XPD.CHEX.PC.CD` | Current health expenditure per capita (current US$) | current US dollars per pers… | · | 193 | 2000–2024 | 6/6, ≥2023 |  | Gesundheitssystem (variante) |
| `WHO:UHC_INDEX_REPORTED` | UHC Service Coverage Index (SDG 3.8.1) |  | ↑ gut | 195 | 2000–2023 | 6/6, ≥2023 |  | Gesundheitssystem (haupt) |
| `WB:SH.IMM.HEPB` | Immunization, HepB3 (% of one-year-old children) | percent of children ages 12… | ↑ gut | 189 | 1989–2024 | 6/6, ≥2024 |  | Impfungen (variante) |
| `WB:SH.IMM.IDPT` | Immunization, DPT (% of children ages 12-23 months) | percent of children ages 12… | ↑ gut | 193 | 1980–2024 | 6/6, ≥2024 |  | Impfungen (variante) |
| `WB:SH.IMM.MEAS` | Immunization, measles (% of children ages 12-23 months) | percent of children ages 12… | ↑ gut | 193 | 1980–2024 | 6/6, ≥2024 |  | Impfungen (haupt); Gesundheitssystem (v… |

## Nutrition & Food

| Code | Name | Einheit | Richtung | Länder | Zeitraum | Fokus | Issues | Begriff |
|---|---|---|---|---:|---|---|---:|---|
| `FAO_FOOD:fat_per_capita` | Fat supply quantity (g/capita/day) | grams per capita per day | · | 185 | 2010–2024 | 6/6, ≥2024 |  | Ernährung (teil) |
| `FAO_FOOD:kcal_per_capita` | Food supply (kcal/capita/day) | kcal per capita per day | · | 185 | 2010–2024 | 6/6, ≥2024 |  | Ernährung (haupt); Übergewicht (verwand… |
| `FAO_FOOD:protein_per_capita` | Protein supply quantity (g/capita/day) | grams per capita per day | · | 185 | 2010–2024 | 6/6, ≥2024 |  | Ernährung (teil) |
| `FAO_FOOD_GRP:alcohol` | Food supply quantity (kg/capita/yr): Alcoholic Beverages | kg per capita per year | · | 185 | 2010–2024 | 6/6, ≥2024 |  | Ernährung (teil); Alkohol (nicht_gleich) |
| `FAO_FOOD_GRP:beef` | Food supply quantity (kg/capita/yr): Bovine Meat | kg per capita per year | · | 185 | 2010–2024 | 6/6, ≥2024 |  | Ernährung (teil) |
| `FAO_FOOD_GRP:beer` | Food supply quantity (kg/capita/yr): Beer | kg per capita per year | · | 185 | 2010–2024 | 6/6, ≥2024 |  | Ernährung (teil) |
| `FAO_FOOD_GRP:cereals` | Food supply quantity (kg/capita/yr): Cereals - Excluding Beer | kg per capita per year | · | 185 | 2010–2024 | 6/6, ≥2024 |  | Ernährung (teil) |
| `FAO_FOOD_GRP:coffee` | Food supply quantity (kg/capita/yr): Coffee and products | kg per capita per year | · | 185 | 2010–2024 | 6/6, ≥2024 |  | Ernährung (teil) |
| `FAO_FOOD_GRP:eggs` | Food supply quantity (kg/capita/yr): Eggs | kg per capita per year | · | 185 | 2010–2024 | 6/6, ≥2024 |  | Ernährung (teil) |
| `FAO_FOOD_GRP:fish` | Food supply quantity (kg/capita/yr): Aquatic Animals | kg per capita per year | · | 185 | 2010–2024 | 6/6, ≥2024 |  | Ernährung (teil) |
| `FAO_FOOD_GRP:fruits` | Food supply quantity (kg/capita/yr): Fruits - Excluding Wine | kg per capita per year | · | 185 | 2010–2024 | 6/6, ≥2024 |  | Ernährung (teil) |
| `FAO_FOOD_GRP:maize` | Food supply quantity (kg/capita/yr): Maize and products | kg per capita per year | · | 182 | 2010–2024 | 6/6, ≥2024 |  | Ernährung (teil) |
| `FAO_FOOD_GRP:meat` | Food supply quantity (kg/capita/yr): Meat | kg per capita per year | · | 185 | 2010–2024 | 6/6, ≥2024 |  | Ernährung (teil) |
| `FAO_FOOD_GRP:milk` | Food supply quantity (kg/capita/yr): Milk - Excluding Butter | kg per capita per year | · | 185 | 2010–2024 | 6/6, ≥2024 |  | Ernährung (teil) |
| `FAO_FOOD_GRP:mutton_goat` | Food supply quantity (kg/capita/yr): Mutton & Goat Meat | kg per capita per year | · | 185 | 2010–2024 | 6/6, ≥2024 |  | Ernährung (teil) |
| `FAO_FOOD_GRP:olive_oil` | Food supply quantity (kg/capita/yr): Olive Oil | kg per capita per year | · | 185 | 2010–2024 | 6/6, ≥2024 |  | Ernährung (teil) |
| `FAO_FOOD_GRP:palm_oil` | Food supply quantity (kg/capita/yr): Palm Oil | kg per capita per year | · | 135 | 2010–2024 | 3/6, ≥2024 (ohne DEU, ARG, BOL) |  | Ernährung (teil) |
| `FAO_FOOD_GRP:pork` | Food supply quantity (kg/capita/yr): Pigmeat | kg per capita per year | · | 185 | 2010–2024 | 6/6, ≥2024 |  | Ernährung (teil) |
| `FAO_FOOD_GRP:potatoes` | Food supply quantity (kg/capita/yr): Potatoes and products | kg per capita per year | · | 185 | 2010–2024 | 6/6, ≥2024 |  | Ernährung (teil) |
| `FAO_FOOD_GRP:poultry` | Food supply quantity (kg/capita/yr): Poultry Meat | kg per capita per year | · | 185 | 2010–2024 | 6/6, ≥2024 |  | Ernährung (teil) |
| `FAO_FOOD_GRP:pulses` | Food supply quantity (kg/capita/yr): Pulses | kg per capita per year | · | 185 | 2010–2024 | 6/6, ≥2024 |  | Ernährung (teil) |
| `FAO_FOOD_GRP:rice` | Food supply quantity (kg/capita/yr): Rice and products | kg per capita per year | · | 185 | 2010–2024 | 6/6, ≥2024 |  | Ernährung (teil) |
| `FAO_FOOD_GRP:starchy_roots` | Food supply quantity (kg/capita/yr): Starchy Roots | kg per capita per year | · | 185 | 2010–2024 | 6/6, ≥2024 |  | Ernährung (teil) |
| `FAO_FOOD_GRP:sugar` | Food supply quantity (kg/capita/yr): Sugar & Sweeteners | kg per capita per year | · | 185 | 2010–2024 | 6/6, ≥2024 |  | Ernährung (teil) |
| `FAO_FOOD_GRP:tea` | Food supply quantity (kg/capita/yr): Tea (including mate) | kg per capita per year | · | 185 | 2010–2024 | 6/6, ≥2024 |  | Ernährung (teil) |
| `FAO_FOOD_GRP:vegetable_oils` | Food supply quantity (kg/capita/yr): Vegetable Oils | kg per capita per year | · | 185 | 2010–2024 | 6/6, ≥2024 |  | Ernährung (teil) |
| `FAO_FOOD_GRP:vegetables` | Food supply quantity (kg/capita/yr): Vegetables | kg per capita per year | · | 185 | 2010–2024 | 6/6, ≥2024 |  | Ernährung (teil) |
| `FAO_FOOD_GRP:wheat` | Food supply quantity (kg/capita/yr): Wheat and products | kg per capita per year | · | 185 | 2010–2024 | 6/6, ≥2024 |  | Ernährung (teil) |
| `FAO_FOOD_GRP:wine` | Food supply quantity (kg/capita/yr): Wine | kg per capita per year | · | 185 | 2010–2024 | 6/6, ≥2024 |  | Ernährung (teil) |
| `GHI:score` | Global Hunger Index Score |  | ↑ schlecht | 126 | 2000–2025 | 5/6, ≥2025 (ohne DEU) | 1 | Kindersterblichkeit (verwandt); Ernähru… |
| `WB:SH.ANM.ALLW.ZS` | Prevalence of anemia among women of reproductive age (% of women ages… | percent of women ages 15-49 | ↑ schlecht | 192 | 2000–2023 | 6/6, ≥2023 |  | Unterernährung (teil) |
| `WB:SH.ANM.CHLD.ZS` | Prevalence of anemia among children (% of children ages 6-59 months) | percent of children ages 6-… | ↑ schlecht | 190 | 2000–2019 | 6/6, ≥2019 |  | Unterernährung (variante) |
| `WB:SH.ANM.NPRG.ZS` | Prevalence of anemia among non-pregnant women (% of women ages 15-49) | percent of women ages 15-49 | ↑ schlecht | 192 | 2000–2023 | 6/6, ≥2023 |  | Unterernährung (teil) |
| `WB:SH.PRG.ANEM` | Prevalence of anemia among pregnant women (%) | percent of pregnant women | ↑ schlecht | 192 | 2000–2023 | 6/6, ≥2023 |  | Unterernährung (teil); Müttergesundheit… |
| `WB:SH.STA.OWGH.ME.FE.ZS` | Prevalence of overweight, weight for height, female (modeled estimate… | percent of female children… | ↑ schlecht | 163 | 2000–2024 | 6/6, ≥2024 |  | Übergewicht (teil) |
| `WB:SH.STA.OWGH.ME.MA.ZS` | Prevalence of overweight, weight for height, male (modeled estimate,… | percent of male children un… | ↑ schlecht | 163 | 2000–2024 | 6/6, ≥2024 |  | Übergewicht (teil) |
| `WB:SH.STA.OWGH.ME.ZS` | Prevalence of overweight, weight for height (modeled estimate, % of c… | percent of children under 5 | ↑ schlecht | 163 | 2000–2024 | 6/6, ≥2024 |  | Übergewicht (teil) |
| `WB:SH.STA.STNT.ME.FE.ZS` | Prevalence of stunting, height for age, female (modeled estimate, % o… | percent of female children… | ↑ schlecht | 162 | 2000–2024 | 6/6, ≥2024 |  | Unterernährung (teil) |
| `WB:SH.STA.STNT.ME.MA.ZS` | Prevalence of stunting, height for age, male (modeled estimate, % of… | percent of male children un… | ↑ schlecht | 162 | 2000–2024 | 6/6, ≥2024 |  | Unterernährung (teil) |
| `WB:SH.STA.STNT.ME.ZS` | Prevalence of stunting, height for age (modeled estimate, % of childr… | percent of children under 5 | ↑ schlecht | 162 | 2000–2024 | 6/6, ≥2024 |  | Unterernährung (haupt) |
| `WHO:NCD_BMI_18A` | Underweight among adults, BMI < 18.5 kg/m2 (age-standardized estimate… | percent | · | 199 | 1980–2024 | 6/6, ≥2024 |  | Unterernährung (variante) |
| `WHO:NCD_BMI_18A_SEX_FMLE` | Underweight among adults, BMI < 18.5 kg/m2 (age-standardized estimate… | percent | · | 199 | 1980–2024 | 6/6, ≥2024 |  |  |
| `WHO:NCD_BMI_18A_SEX_MLE` | Underweight among adults, BMI < 18.5 kg/m2 (age-standardized estimate… | percent | · | 199 | 1980–2024 | 6/6, ≥2024 |  |  |
| `WHO:NCD_BMI_25A` | Overweight among adults, BMI ≥ 25 kg/m2 (age-standardized estimate) (… | percent | ↑ schlecht | 199 | 1980–2024 | 6/6, ≥2024 |  | Übergewicht (variante) |
| `WHO:NCD_BMI_25A_SEX_FMLE` | Overweight among adults, BMI ≥ 25 kg/m2 (age-standardized estimate) (… | percent | ↑ schlecht | 199 | 1980–2024 | 6/6, ≥2024 |  |  |
| `WHO:NCD_BMI_25A_SEX_MLE` | Overweight among adults, BMI ≥ 25 kg/m2 (age-standardized estimate) (… | percent | ↑ schlecht | 199 | 1980–2024 | 6/6, ≥2024 |  |  |
| `WHO:NCD_BMI_30A` | Obesity among adults, BMI ≥ 30 kg/m2 (age-standardized estimate) (%) | percent | ↑ schlecht | 199 | 1980–2024 | 6/6, ≥2024 |  | Ernährung (verwandt); Chronische Krankh… |
| `WHO:NCD_BMI_30A_SEX_FMLE` | Obesity among adults, BMI ≥ 30 kg/m2 (age-standardized estimate) (%),… | percent | ↑ schlecht | 199 | 1980–2024 | 6/6, ≥2024 |  |  |
| `WHO:NCD_BMI_30A_SEX_MLE` | Obesity among adults, BMI ≥ 30 kg/m2 (age-standardized estimate) (%),… | percent | ↑ schlecht | 199 | 1980–2024 | 6/6, ≥2024 |  |  |
| `WHO:NCD_BMI_MINUS2C` | Thinness among children and adolescents, BMI-for-age < -2 standard de… | percent | · | 199 | 1980–2024 | 6/6, ≥2024 |  | Unterernährung (variante) |
| `WHO:NCD_BMI_MINUS2C_SEX_FMLE` | Thinness among children and adolescents, BMI-for-age < -2 standard de… | percent | · | 199 | 1980–2024 | 6/6, ≥2024 |  |  |
| `WHO:NCD_BMI_MINUS2C_SEX_MLE` | Thinness among children and adolescents, BMI-for-age < -2 standard de… | percent | · | 199 | 1980–2024 | 6/6, ≥2024 |  |  |
| `WHO:NCD_BMI_PLUS1C` | Overweight among children and adolescents, BMI-for-age > +1 standard… | percent | ↑ schlecht | 199 | 1980–2024 | 6/6, ≥2024 |  | Übergewicht (teil) |
| `WHO:NCD_BMI_PLUS1C_SEX_FMLE` | Overweight among children and adolescents, BMI-for-age > +1 standard… | percent | ↑ schlecht | 199 | 1980–2024 | 6/6, ≥2024 |  |  |
| `WHO:NCD_BMI_PLUS1C_SEX_MLE` | Overweight among children and adolescents, BMI-for-age > +1 standard… | percent | ↑ schlecht | 199 | 1980–2024 | 6/6, ≥2024 |  |  |

## Risk Behavior

| Code | Name | Einheit | Richtung | Länder | Zeitraum | Fokus | Issues | Begriff |
|---|---|---|---|---:|---|---|---:|---|
| `WHO:MDG_0000000003` | Adolescent birth rate (per 1000 women) | births per 1,000 women aged… | · | 198 | 2000–2023 | 6/6, ≥2015 |  | Geburten und Kinderzahl (teil); Mütterg… |
| `WB:SH.ALC.PCAP.FE.LI` | Total alcohol consumption per capita, female (liters of pure alcohol,… | liters of pure alcohol per… | ↑ schlecht | 187 | 2000–2020 | 6/6, ≥2020 |  | Alkohol (teil) |
| `WB:SH.ALC.PCAP.MA.LI` | Total alcohol consumption per capita, male (liters of pure alcohol, p… | liters of pure alcohol per… | ↑ schlecht | 187 | 2000–2020 | 6/6, ≥2020 |  | Alkohol (teil) |
| `WHO:NCD_PAA` | Prevalence of insufficient physical activity among adults aged 18+ ye… | percent | ↑ schlecht | 195 | 2000–2022 | 6/6, ≥2022 |  | Bewegungsmangel (haupt) |
| `WHO:NCD_PAA_SEX_FMLE` | Prevalence of insufficient physical activity among adults aged 18+ ye… | percent | ↑ schlecht | 195 | 2000–2022 | 6/6, ≥2022 |  |  |
| `WHO:NCD_PAA_SEX_MLE` | Prevalence of insufficient physical activity among adults aged 18+ ye… | percent | ↑ schlecht | 195 | 2000–2022 | 6/6, ≥2022 |  |  |
| `WHO:alcohol_per_capita` | Alcohol consumption | liters of pure alcohol per… | · | 187 | 2000–2020 | 6/6, ≥2020 |  | Alkohol (haupt) |
| `WHO:binge_drinking` | Alcohol, heavy episodic drinking (15+), drinkers only, past 30 days (… | percent | ↑ schlecht | 189 | 2000–2020 | 6/6, ≥2020 |  | Alkohol (variante) |
| `WHO:drug_deaths` | Total deaths from mental and substance use disorders among both sexes | deaths | ↑ schlecht | 194 | 2000–2021 | 6/6, ≥2021 |  | Drogenhandel (nicht_gleich); Suizid (ni… |
| `WHO:tobacco_prevalence` | Age-standardized prevalence of current tobacco use among persons aged… | percent | ↑ schlecht | 164 | 2000–2022 | 6/6, ≥2022 |  | Chronische Krankheiten (verwandt); Rauc… |

## Survival & Mortality

| Code | Name | Einheit | Richtung | Länder | Zeitraum | Fokus | Issues | Begriff |
|---|---|---|---|---:|---|---|---:|---|
| `SAMAYO:avg_male_height` | Average male height (cm) | cm | · | 86 | static | keins | 1 |  |
| `WHO:CHILDMORT5TO14` | Mortality rate for 5-14 year-olds (probability of dying per 1000 chil… | deaths per 1,000 children a… | ↑ schlecht | 199 | 1990–2024 | 6/6, ≥2024 |  | Kindersterblichkeit (variante) |
| `WHO:CHILDMORT5TO14_SEX_FMLE` | Mortality rate for 5-14 year-olds (probability of dying per 1000 chil… | deaths per 1,000 children a… | ↑ schlecht | 199 | 1990–2024 | 6/6, ≥2024 |  |  |
| `WHO:CHILDMORT5TO14_SEX_MLE` | Mortality rate for 5-14 year-olds (probability of dying per 1000 chil… | deaths per 1,000 children a… | ↑ schlecht | 199 | 1990–2024 | 6/6, ≥2024 |  |  |
| `WHO:MDG_0000000001` | Infant mortality rate (probability of dying between birth and age 1 p… | deaths per 1,000 live births | ↑ schlecht | 199 | 1931–2024 | 6/6, ≥2024 |  | Kindersterblichkeit (variante) |
| `WHO:MDG_0000000001_SEX_FMLE` | Infant mortality rate (probability of dying between birth and age 1 p… | deaths per 1,000 live births | ↑ schlecht | 199 | 1950–2024 | 6/6, ≥2024 |  |  |
| `WHO:MDG_0000000001_SEX_MLE` | Infant mortality rate (probability of dying between birth and age 1 p… | deaths per 1,000 live births | ↑ schlecht | 199 | 1950–2024 | 6/6, ≥2024 |  |  |
| `WHO:MDG_0000000007` | Under-five mortality rate (probability of dying by age 5 per 1000 liv… | deaths per 1,000 live births | ↑ schlecht | 199 | 1931–2024 | 6/6, ≥2024 |  | Kindersterblichkeit (haupt) |
| `WHO:MDG_0000000007_SEX_FMLE` | Under-five mortality rate (probability of dying by age 5 per 1000 liv… | deaths per 1,000 live births | ↑ schlecht | 199 | 1950–2024 | 6/6, ≥2024 |  |  |
| `WHO:MDG_0000000007_SEX_MLE` | Under-five mortality rate (probability of dying by age 5 per 1000 liv… | deaths per 1,000 live births | ↑ schlecht | 199 | 1950–2024 | 6/6, ≥2024 |  |  |
| `WHO:WHOSIS_000014` | Stillbirth rate (per 1000 total births) | stillbirths per 1,000 total… | ↑ schlecht | 199 | 2000–2023 | 6/6, ≥2023 |  | Kindersterblichkeit (verwandt); Mütterg… |
| `WEF_GGGI:gggi_hss` | Global Gender Gap Health and Survival Subindex |  | ↑ gut | 159 | static | keins |  | Gleichstellung der Geschlechter (teil) |
| `UNDP:mpi` | Multidimensional Poverty Index |  | ↑ schlecht | 109 | 2013–2024 | 5/6, ≥2016 (ohne DEU) | 1 | Armut (haupt) |
| `UNDP:mpi_assets` | Contribution of deprivation in assets to the Multidimensional Poverty… | percent of the MPI | · | 108 | 2013–2024 | 5/6, ≥2016 (ohne DEU) |  | Armut (teil) |
| `UNDP:mpi_child_mortality` | Contribution of deprivation in child mortality to the Multidimensiona… | percent of the MPI | · | 106 | 2013–2024 | 4/6, ≥2016 (ohne DEU, MEX) |  | Armut (teil); Kindersterblichkeit (verw… |
| `UNDP:mpi_cooking_fuel` | Contribution of deprivation in cooking fuel to the Multidimensional P… | percent of the MPI | · | 101 | 2013–2024 | 5/6, ≥2016 (ohne DEU) |  | Armut (teil) |
| `UNDP:mpi_drinking_water` | Contribution of deprivation in drinking water to the Multidimensional… | percent of the MPI | · | 104 | 2013–2024 | 5/6, ≥2016 (ohne DEU) |  | Armut (teil); Trinkwasser (verwandt) |
| `UNDP:mpi_electricity` | Contribution of deprivation in electricity to the Multidimensional Po… | percent of the MPI | · | 101 | 2013–2024 | 5/6, ≥2016 (ohne DEU) |  | Armut (teil); Zugang zu Strom (verwandt) |
| `UNDP:mpi_headcount` | Multidimensional poverty headcount | percent of the population | ↑ schlecht | 109 | 2013–2024 | 5/6, ≥2016 (ohne DEU) |  | Armut (variante) |
| `UNDP:mpi_housing` | Contribution of deprivation in housing to the Multidimensional Povert… | percent of the MPI | · | 105 | 2013–2024 | 5/6, ≥2016 (ohne DEU) |  | Armut (teil) |
| `UNDP:mpi_intensity` | Intensity of deprivation of multidimensional poverty | percent of weighted depriva… | ↑ schlecht | 109 | 2013–2024 | 5/6, ≥2016 (ohne DEU) |  | Armut (variante) |
| `UNDP:mpi_nutrition` | Contribution of deprivation in nutrition to the Multidimensional Pove… | percent of the MPI | · | 98 | 2013–2024 | 4/6, ≥2020 (ohne DEU, COL) |  | Armut (teil); Unterernährung (verwandt) |
| `UNDP:mpi_sanitation` | Contribution of deprivation in sanitation to the Multidimensional Pov… | percent of the MPI | · | 107 | 2013–2024 | 5/6, ≥2016 (ohne DEU) |  | Armut (teil); Toiletten und Abwasser (v… |
| `WB:SH.DYN.MORT` | Mortality rate, under-5 (per 1,000 live births) | deaths per 1,000 live births | ↑ schlecht | 195 | 1960–2024 | 6/6, ≥2024 |  | Kindersterblichkeit (variante) |
| `WB:SH.DYN.MORT.FE` | Mortality rate, under-5, female (per 1,000 live births) | deaths per 1,000 live births | ↑ schlecht | 195 | 1960–2024 | 6/6, ≥2024 |  |  |
| `WB:SH.DYN.MORT.MA` | Mortality rate, under-5, male (per 1,000 live births) | deaths per 1,000 live births | ↑ schlecht | 195 | 1960–2024 | 6/6, ≥2024 |  |  |
| `WB:SH.STA.MMRT` | Maternal mortality ratio (modeled estimate, per 100,000 live births) | maternal deaths per 100,000… | ↑ schlecht | 194 | 1985–2023 | 6/6, ≥2023 |  | Müttergesundheit (haupt) |
| `WB:SP.DYN.IMRT.FE.IN` | Mortality rate, infant, female (per 1,000 live births) | deaths per 1,000 live births | ↑ schlecht | 195 | 1960–2024 | 6/6, ≥2024 |  |  |
| `WB:SP.DYN.IMRT.IN` | Mortality rate, infant (per 1,000 live births) | deaths per 1,000 live births | ↑ schlecht | 195 | 1960–2024 | 6/6, ≥2024 |  | Kindersterblichkeit (variante) |
| `WB:SP.DYN.IMRT.MA.IN` | Mortality rate, infant, male (per 1,000 live births) | deaths per 1,000 live births | ↑ schlecht | 195 | 1960–2024 | 6/6, ≥2024 |  |  |
| `WB:SP.DYN.LE00.FE.IN` | Life expectancy at birth, female (years) | years | ↑ gut | 215 | 1960–2024 | 6/6, ≥2024 |  | Lebenserwartung (teil) |
| `WB:SP.DYN.LE00.IN` | Life expectancy at birth, total (years) | years | ↑ gut | 215 | 1960–2024 | 6/6, ≥2024 | 1 | Lebenserwartung (haupt) |
| `WB:SP.DYN.LE00.MA.IN` | Life expectancy at birth, male (years) | years | ↑ gut | 215 | 1960–2024 | 6/6, ≥2024 |  | Lebenserwartung (teil) |

## Lesehinweise je Code

Aus `key_info` (Zeilen mit „Note:“), nicht behobenen known_issues und dem Begriffe-Pilot („nicht verwechseln“). Nur Codes mit Hinweis.

- `FAO_FOOD:fat_per_capita`: Release of 23.11.2026, years 2010-2024, item Grand Total (code 2901). Burundi, Central African Republic, Singapore, Somalia and South Sudan are not in the release; Seychelles and Nicaragua 2023 are older values (flag A) from the release of 2025-10-14.
- `FAO_FOOD:kcal_per_capita`: Release of 23.11.2026, years 2010-2024, item Grand Total (code 2901). Burundi, Central African Republic, Singapore, Somalia and South Sudan are not in the release; Seychelles and Nicaragua 2023 are older values (flag A) from the release of 2025-10-14. · nicht verwechseln: Tatsächlichem Verzehr: Es ist das Angebot, es überschätzt, was gegessen wird. Hunger: `GHI:score`.
- `FAO_FOOD:protein_per_capita`: Release of 23.11.2026, years 2010-2024, item Grand Total (code 2901), plant and animal protein together. Burundi, Central African Republic, Singapore, Somalia and South Sudan are not in the release; Seychelles and Nicaragua 2023 are older values (flag A) from…
- `FAO_FOOD_GRP:alcohol`: nicht verwechseln: Nahrungsangebot alkoholischer Getränke in kg pro Kopf, nicht reiner Alkohol; überschätzt den Konsum.
- `GHI:score`: known_issue 10: GHI: nur Bericht 2025 geladen; "<5" als 2,5 (obs_status E) · nicht verwechseln: Prävalenz der Unterernährung (FAO) oder Stunting-Raten – das sind nur Einzelkomponenten; und nicht mit Werten anderer GHI-Ausgaben. · nicht verwechseln: Hunger und Unterernährung, nicht was gegessen wird.
- `SAMAYO:avg_male_height`: The source documents no origin for its entries; its README only asks for a source for non-minor changes "if possible". · known_issue 47: SAMAYO nennt weder Herkunft, Bezugsjahr noch Altersgruppe; nur 86 Länder mit Wert (BOL fehlt). Ersatz prüfen (NCD-RisC).
- `UNDP:le`: The value is a hypothetical average based on death rates of the given year, not a forecast for the people born then. · known_issue 29: Life expectancy: single crisis-year drops as published (UN WPP 2024) · nicht verwechseln: gesunder Lebenserwartung.
- `UNDP:mpi`: It covers only developing countries with suitable surveys, one value per country in the database. · known_issue 30: MPI Bolivia: survey 2023 (online export), not 2016 (HDR 2025 report) · nicht verwechseln: Einkommensarmut; HDI-Gruppen.
- `UNDP:mpi_assets`: The value is the indicator’s percentage share of the MPI; the 10 indicator values of a country add up to about 100, so it is not a poverty rate.
- `UNDP:mpi_child_mortality`: The value is the indicator’s percentage share of the MPI; the 10 indicator values of a country add up to about 100, so it is not a poverty rate.
- `UNDP:mpi_cooking_fuel`: The value is the indicator’s percentage share of the MPI; the 10 indicator values of a country add up to about 100, so it is not a poverty rate.
- `UNDP:mpi_drinking_water`: The value is the indicator’s percentage share of the MPI; the 10 indicator values of a country add up to about 100, so it is not a poverty rate.
- `UNDP:mpi_electricity`: The value is the indicator’s percentage share of the MPI; the 10 indicator values of a country add up to about 100, so it is not a poverty rate.
- `UNDP:mpi_headcount`: Headcount ignores how badly off the poor are; the intensity measures that. · nicht verwechseln: mpi (Produkt aus Quote und Intensität).
- `UNDP:mpi_housing`: The value is the indicator’s percentage share of the MPI; the 10 indicator values of a country add up to about 100, so it is not a poverty rate.
- `UNDP:mpi_intensity`: Together with the headcount it gives the MPI (MPI = headcount x intensity).
- `UNDP:mpi_nutrition`: The value is the indicator’s percentage share of the MPI; the 10 indicator values of a country add up to about 100, so it is not a poverty rate.
- `UNDP:mpi_sanitation`: The value is the indicator’s percentage share of the MPI; the 10 indicator values of a country add up to about 100, so it is not a poverty rate.
- `WB:SH.DYN.AIDS.FE.ZS`: Says nothing about how widespread HIV is; use SH.DYN.AIDS.ZS for prevalence.
- `WB:SH.DYN.AIDS.ZS`: For new infections see SH.HIV.INCD.ZS; rising prevalence can also reflect longer survival on treatment.
- `WB:SH.DYN.MORT`: Probability per 1,000, so values cannot exceed 1,000. · nicht verwechseln: Sterberaten für engere Altersspannen wie dem ersten Lebensjahr. Es ist eine Wahrscheinlichkeit, kein Anteil an allen Todesfällen.
- `WB:SH.DYN.MORT.FE`: Probability per 1,000, so values cannot exceed 1,000.
- `WB:SH.DYN.MORT.MA`: Probability per 1,000, so values cannot exceed 1,000.
- `WB:SH.H2O.BASW.RU.ZS`: data_origin population_survey is an assumption (household surveys and censuses); not stated in the definition.
- `WB:SH.H2O.BASW.UR.ZS`: data_origin population_survey is an assumption; not stated in the definition.
- `WB:SH.H2O.BASW.ZS`: The stricter standard is safely managed water (SH.H2O.SMDW.ZS); data_origin population_survey is an assumption.
- `WB:SH.H2O.SMDW.ZS`: Stricter than basic water services (SH.H2O.BASW.ZS); fewer countries have data.
- `WB:SH.HIV.INCD.ZS`: Measures new cases (flow); prevalence SH.DYN.AIDS.ZS measures existing cases (stock).
- `WB:SH.IMM.MEAS`: Because only one dose is required, this is not the same as full two-dose measles coverage.
- `WB:SH.MLR.INCD.P3`: Only about half of the countries have values, so a missing value may reflect no malaria risk rather than a data gap; check before interpreting.
- `WB:SH.STA.BASS.ZS`: The stricter safely managed level is a separate indicator (SH.STA.SMSS.ZS).
- `WB:SH.STA.DIAB.ZS`: Values are available only for a few years, not every year.
- `WB:SH.STA.WASH.P5`: Only one reference year is available, so the indicator cannot show trends.
- `WB:SH.TBS.DTEC.ZS`: Because the denominator is an estimate, values above 100 can occur.
- `WB:SH.XPD.CHEX.PC.CD`: Current dollars are not adjusted for inflation or price levels, so exchange-rate swings affect comparisons.
- `WB:SP.DYN.LE00.IN`: known_issue 28: Life expectancy: single crisis-year drops as published (UN WPP 2024) · nicht verwechseln: den getrennten Reihen für Männer und Frauen, aus denen dieser Gesamtwert abgeleitet ist.
- `WEF_GGGI:gggi_hss`: Because of these benchmarks and truncation, values in the database lie in a narrow band (0.937 to 0.98).
- `WHO:CHILDMORT5TO14`: The method is not documented in the sources read. · nicht verwechseln: Under-five mortality.
- `WHO:CHILDMORT5TO14_SEX_FMLE`: The method is not documented in the sources read.
- `WHO:CHILDMORT5TO14_SEX_MLE`: The method is not documented in the sources read.
- `WHO:MDG_0000000001`: The related WHO page on under-five mortality names a UN IGME model estimate; for this series the method was not read. · nicht verwechseln: Under-five mortality; Totgeburten (WHOSIS_000014).
- `WHO:MDG_0000000001_SEX_FMLE`: The related WHO page on under-five mortality names a UN IGME model estimate; for this series the method was not read.
- `WHO:MDG_0000000001_SEX_MLE`: The related WHO page on under-five mortality names a UN IGME model estimate; for this series the method was not read.
- `WHO:MDG_0000000007`: According to the WHO metadata page (IMR 7, via the guide) the values come from a Bayesian model with bias adjustment and need not match official national data. · nicht verwechseln: Säuglingssterblichkeit, Sterblichkeit 5–14.
- `WHO:MDG_0000000007_SEX_FMLE`: According to the WHO metadata page (IMR 7, via the guide) the values come from a Bayesian model with bias adjustment and need not match official national data.
- `WHO:MDG_0000000007_SEX_MLE`: According to the WHO metadata page (IMR 7, via the guide) the values come from a Bayesian model with bias adjustment and need not match official national data.
- `WHO:NCD_BMI_18A`: Age-standardized means the shares are weighted to a fixed reference population; the method behind this series was not read.
- `WHO:NCD_BMI_18A_SEX_FMLE`: Age-standardized means the shares are weighted to a fixed reference population; the method behind this series was not read.
- `WHO:NCD_BMI_18A_SEX_MLE`: Age-standardized means the shares are weighted to a fixed reference population; the method behind this series was not read.
- `WHO:NCD_BMI_25A`: The threshold BMI 25 or higher includes people who are also counted as obese (BMI 30 or higher).
- `WHO:NCD_BMI_25A_SEX_FMLE`: The threshold BMI 25 or higher includes people who are also counted as obese (BMI 30 or higher).
- `WHO:NCD_BMI_25A_SEX_MLE`: The threshold BMI 25 or higher includes people who are also counted as obese (BMI 30 or higher).
- `WHO:NCD_BMI_30A`: A separate crude (not age-standardized) version exists in the API and is not loaded.
- `WHO:NCD_BMI_30A_SEX_FMLE`: A separate crude (not age-standardized) version exists in the API and is not loaded.
- `WHO:NCD_BMI_30A_SEX_MLE`: A separate crude (not age-standardized) version exists in the API and is not loaded.
- `WHO:NCD_BMI_MINUS2C`: The name gives no age-standardization, unlike the adult series.
- `WHO:NCD_BMI_MINUS2C_SEX_FMLE`: The name gives no age-standardization, unlike the adult series.
- `WHO:NCD_BMI_MINUS2C_SEX_MLE`: The name gives no age-standardization, unlike the adult series.
- `WHO:NCD_DIABETES_PREVALENCE_AGESTD`: According to the WHO metadata page (IMR 3356, via the guide) a Bayesian model estimates all country-years; fasting plasma glucose, HbA1c or glucose-lowering medication define diabetes there.
- `WHO:NCD_DIABETES_PREVALENCE_AGESTD_SEX_FMLE`: According to the WHO metadata page (IMR 3356, via the guide) a Bayesian model estimates all country-years; fasting plasma glucose, HbA1c or glucose-lowering medication define diabetes there.
- `WHO:NCD_DIABETES_PREVALENCE_AGESTD_SEX_MLE`: According to the WHO metadata page (IMR 3356, via the guide) a Bayesian model estimates all country-years; fasting plasma glucose, HbA1c or glucose-lowering medication define diabetes there.
- `WHO:NCD_PAA`: The threshold for insufficient activity is not given in the sources read.
- `WHO:NCD_PAA_SEX_FMLE`: The threshold for insufficient activity is not given in the sources read.
- `WHO:NCD_PAA_SEX_MLE`: The threshold for insufficient activity is not given in the sources read.
- `WHO:TB_c_new_tsr`: known_issue 95: CI-174 WHO:TB_c_new_tsr suspended: values loaded 2026-05-25 cannot be verified
- `WHO:TB_c_newinc`: It is an absolute number, not adjusted for population size, so large countries have high values.
- `WHO:UHC_INDEX_REPORTED`: According to the WHO metadata page (IMR 4834, via the guide) the index is a geometric mean of four sub-indices on a scale of 0 to 100; the page describes an older 14-indicator version, and a revised concept was decided in 2025.
- `WHO:WHOSIS_000014`: The definition of a stillbirth (gestational age threshold) is not given in the sources read.
- `WHO:WHS3_41`: The count is absolute and depends on how well a country detects and reports cases; whether 0 means no cases or no report is not documented in the sources read.
- `WHO:WHS3_43`: The count is absolute and depends on how well a country detects and reports cases; whether 0 means no cases or no report is not documented in the sources read.
- `WHO:WHS3_53`: The count is absolute and depends on how well a country detects and reports cases; whether 0 means no cases or no report is not documented in the sources read.
- `WHO:WHS3_57`: The count is absolute and depends on how well a country detects and reports cases; whether 0 means no cases or no report is not documented in the sources read.
- `WHO:WHS3_62`: The count is absolute and depends on how well a country detects and reports cases; whether 0 means no cases or no report is not documented in the sources read.
- `WHO:WSH_SANITATION_BASIC`: The definition of the basic service level was not found in the sources read.
- `WHO:WSH_WATER_BASIC`: The definition of the basic service level was not confirmed from a primary page in this run.
- `WHO:drug_deaths`: nicht verwechseln: Trotz Name und Keyword „Drogentote“: Todesfälle durch psychische Störungen **und** Substanzstörungen zusammen, absolute Zahl. · nicht verwechseln: Tote durch psychische und Substanzstörungen zusammen, keine Suizide.

## Nicht behobene known_issues der ganzen Quelle

- FAO_FOOD: 111: FAO_FOOD: five countries are not in the FAOSTAT Food Balances release · 113: FAO_FOOD: 45 values from an earlier release are no longer in the source file · 115: FAO_FOOD: obs_status E means a compiled FAO estimate, not an observation
- FAO_FOOD_GRP: 112: FAO_FOOD_GRP: five countries are not in the FAOSTAT Food Balances release · 114: FAO_FOOD_GRP: 376 values from an earlier release are no longer in the source file · 116: FAO_FOOD_GRP: obs_status E means a compiled FAO estimate; fish group renamed by FAO
- SAMAYO: 40: CI-172 SAMAYO: GBR-Fakten gelöscht (stammten von England/Wales), DR Kongo fehlt
- WHO: 82: WHO: one population group per code (CI-174)
