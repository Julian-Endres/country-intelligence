# Datenkarte: Culture, Society & Beliefs

**Erzeugt** 11.12.2026 12:39 von `scripts/datenkarte.py` aus der DB, nie von Hand ändern · Fingerabdruck `28ddf98267191e40` · Abdeckung Stand 2026-12-11 · Übersicht und Arbeitsablauf: `docs/DATENKARTE.md`

**97 aktive Codes** aus 13 Quellen (EDELMAN 36, WVS 19, PEW_REL 8, WHR 7, HOFSTEDE 6, CAF_WGI 4, UNESCO_WHC 4, IMDB 3, UNESCO_ICH 3, GLOTTOLOG 3, NOBEL 2, SAMAYO 1, UNDP 1); 47 mit allen 6 Fokusländern; 1 mit nicht behobenem known_issue.

Spalten: Richtung (↑ gut = höher ist besser, · = neutral), Fokus = Fokusländer mit Werten, ≥J = jedes davon hat Werte bis mindestens J (letzten Wert je Land nehmen, CI-95), Issues = nicht behobene known_issues am Code (meist accepted), Begriff = Rolle in der Begriffsebene (Pilot). Lesehinweise und known_issues stehen unter der Tabelle.

## Civic Life

| Code | Name | Einheit | Richtung | Länder | Zeitraum | Fokus | Issues | Begriff |
|---|---|---|---|---:|---|---|---:|---|
| `CAF_WGI:donating_money` | Donated money in past month | percent of respondents | · | 161 | 2010–2024 | 6/6, ≥2024 |  | Spenden und Ehrenamt (teil) |
| `CAF_WGI:helping_stranger` | Helped a stranger in past month | percent of respondents | · | 161 | 2010–2024 | 6/6, ≥2024 |  | Spenden und Ehrenamt (teil) |
| `CAF_WGI:total_score` | World Giving Index total score |  | · | 161 | 2010–2024 | 6/6, ≥2024 |  | Spenden und Ehrenamt (haupt) |
| `CAF_WGI:volunteering_time` | Volunteered time in past month | percent of respondents | · | 161 | 2010–2024 | 6/6, ≥2024 |  | Spenden und Ehrenamt (teil) |

## Cultural Production

| Code | Name | Einheit | Richtung | Länder | Zeitraum | Fokus | Issues | Begriff |
|---|---|---|---|---:|---|---|---:|---|
| `IMDB:movies` | IMDb – Movies Produced | number of titles | · | 221 | 1900–2025 | 6/6, ≥2025 |  | Film und Fernsehen (teil) |
| `IMDB:total` | IMDb – Total Titles Produced | number of titles | · | 229 | 1900–2025 | 6/6, ≥2025 |  | Film und Fernsehen (haupt) |
| `IMDB:tvseries` | IMDb – TV Series Produced | number of titles | · | 223 | 1927–2025 | 6/6, ≥2025 |  | Film und Fernsehen (teil) |
| `SAMAYO:has_national_dish` | Has recognized national dish (1=yes) |  | · | 235 | static | keins |  |  |
| `NOBEL:lit` | Nobel Prize Laureates – Literature | laureates | · | 45 | 1901–2025 | 4/6, ≥1972 (ohne ARG, BOL) |  | Nobelpreise (teil) |
| `NOBEL:pea` | Nobel Prize Laureates – Peace | laureates | · | 49 | 1901–2025 | 4/6, ≥1973 (ohne BOL, PER) |  | Nobelpreise (teil) |

## Heritage & Memory

| Code | Name | Einheit | Richtung | Länder | Zeitraum | Fokus | Issues | Begriff |
|---|---|---|---|---:|---|---|---:|---|
| `UNESCO_ICH:rl` | UNESCO ICH – Representative List Elements | number of elements | · | 152 | 2008–2025 | 6/6, ≥2023 |  | Kulturerbe (teil) |
| `UNESCO_ICH:total` | UNESCO Intangible Cultural Heritage – Total Elements | number of elements | · | 157 | 2008–2025 | 6/6, ≥2023 |  | Kulturerbe (variante) |
| `UNESCO_ICH:usl` | UNESCO ICH – Urgent Safeguarding List Elements | number of elements | · | 47 | 2009–2025 | 2/6, ≥2011 (ohne DEU, ARG, BOL, MEX) |  | Kulturerbe (teil) |
| `UNESCO_WHC:cultural` | UNESCO World Heritage Sites - Cultural | sites | · | 151 | 2024–2024 | 6/6, ≥2024 |  | Kulturerbe (teil) |
| `UNESCO_WHC:mixed` | UNESCO World Heritage Sites - Mixed | sites | · | 32 | 2024–2024 | 3/6, ≥2024 (ohne DEU, ARG, BOL) |  | Kulturerbe (teil) |
| `UNESCO_WHC:natural` | UNESCO World Heritage Sites - Natural | sites | · | 108 | 2024–2024 | 6/6, ≥2024 |  | Kulturerbe (teil) |
| `UNESCO_WHC:total` | UNESCO World Heritage Sites - Total | sites | · | 170 | 2024–2024 | 6/6, ≥2024 |  | Kulturerbe (haupt) |

## Identity & Values

| Code | Name | Einheit | Richtung | Länder | Zeitraum | Fokus | Issues | Begriff |
|---|---|---|---|---:|---|---|---:|---|
| `HOFSTEDE:idv` | Individualism |  | · | 69 | 2015–2015 | 5/6, ≥2015 (ohne BOL) |  | Werte und Einstellungen (verwandt); Ind… |
| `HOFSTEDE:ivr` | Indulgence versus Restraint |  | · | 93 | 2015–2015 | 5/6, ≥2015 (ohne BOL) |  | Werte und Einstellungen (verwandt); Gen… |
| `HOFSTEDE:lto` | Long-term Orientation (WVS-based version, column ltowvs) |  | · | 92 | 2015–2015 | 5/6, ≥2015 (ohne BOL) |  | Langzeitorientierung (haupt) |
| `HOFSTEDE:mas` | Masculinity |  | · | 69 | 2015–2015 | 5/6, ≥2015 (ohne BOL) |  | Maskulinität (haupt) |
| `HOFSTEDE:pdi` | Power Distance Index |  | · | 69 | 2015–2015 | 5/6, ≥2015 (ohne BOL) |  | Machtdistanz (haupt) |
| `HOFSTEDE:uai` | Uncertainty Avoidance |  | · | 69 | 2015–2015 | 5/6, ≥2015 (ohne BOL) |  | Unsicherheitsvermeidung (haupt) |
| `GLOTTOLOG:ldi` | Linguistic Diversity Index (0-1) |  | · | 244 | static | keins |  | Sprachen (variante) |
| `GLOTTOLOG:n_families` | Number of language families | language families | · | 244 | static | keins |  | Sprachen (teil) |
| `GLOTTOLOG:n_languages` | Number of languages spoken | languages | · | 244 | static | keins |  | Sprachen (haupt) |
| `WVS:A001` | Important in life: Family |  | · | 106 | 1989–2023 | 6/6, ≥2017 |  | Werte und Einstellungen (teil) |
| `WVS:A002` | Important in life: Friends |  | · | 106 | 1989–2023 | 6/6, ≥2017 |  | Werte und Einstellungen (teil) |
| `WVS:A006` | Important in life: Religion |  | · | 106 | 1989–2023 | 6/6, ≥2017 |  | Religiosität (haupt) |
| `WVS:A008` | Feeling of happiness |  | ↑ schlecht | 107 | 1981–2023 | 6/6, ≥2017 |  | Glück und Lebenszufriedenheit (variante) |
| `WVS:A165` | Most people can be trusted | percent of respondents | · | 107 | 1981–2023 | 6/6, ≥2017 |  | Vertrauen (haupt) |
| `WVS:E035` | Incomes should be made more equal vs There should be greater incentiv… |  | · | 107 | 1989–2023 | 6/6, ≥2017 |  | Ungleichheit (verwandt); Werte und Eins… |
| `WVS:E069_01` | Confidence: Churches |  | · | 106 | 1981–2023 | 6/6, ≥2017 |  | Vertrauen (teil); Religiosität (verwand… |
| `WVS:E069_02` | Confidence: Armed Forces |  | · | 104 | 1981–2023 | 6/6, ≥2017 |  | Vertrauen (teil) |
| `WVS:E069_07` | Confidence: The Government |  | · | 105 | 1981–2023 | 6/6, ≥2017 |  | Vertrauen (variante) |
| `WVS:E069_11` | Confidence: Major Companies |  | · | 105 | 1990–2023 | 6/6, ≥2017 |  | Vertrauen (teil) |
| `WVS:E069_12` | Confidence: The Environmental Protection Movement |  | · | 103 | 1990–2023 | 6/6, ≥2017 |  | Vertrauen (teil) |
| `WVS:F034` | Religious person | percent of respondents | · | 106 | 1981–2023 | 6/6, ≥2017 |  | Religiosität (variante) |
| `WVS:F063` | How important is God in your life |  | · | 106 | 1981–2023 | 6/6, ≥2017 |  | Religiosität (variante) |
| `WVS:F118` | Justifiable: homosexuality |  | · | 105 | 1981–2023 | 6/6, ≥2017 |  | Werte und Einstellungen (teil); Gleichs… |
| `WVS:F120` | Justifiable: abortion |  | · | 107 | 1981–2023 | 6/6, ≥2017 |  | Werte und Einstellungen (teil) |
| `WVS:F121` | Justifiable: Divorce |  | · | 107 | 1981–2023 | 6/6, ≥2017 |  | Werte und Einstellungen (teil) |
| `WVS:survsagg` | SurvSAgg |  | · | 101 | 1981–2023 | 6/6, ≥2017 |  | Werte und Einstellungen (haupt) |
| `WVS:tradagg` | TradAgg |  | · | 101 | 1981–2023 | 6/6, ≥2017 |  | Werte und Einstellungen (haupt) |
| `WVS:tradrat5` | tradrat5 |  | · | 101 | 1981–2023 | 6/6, ≥2017 |  | Werte und Einstellungen (variante) |

## Religion & Belief

| Code | Name | Einheit | Richtung | Länder | Zeitraum | Fokus | Issues | Begriff |
|---|---|---|---|---:|---|---|---:|---|
| `PEW_REL:buddhists` | Buddhists (share of population) | percent of total population | · | 199 | 2010–2020 | 6/6, ≥2020 |  | Religionszugehörigkeit (teil) |
| `PEW_REL:christians` | Christians (share of population) | percent of total population | · | 199 | 2010–2020 | 6/6, ≥2020 |  | Religionszugehörigkeit (haupt) |
| `PEW_REL:hindus` | Hindus (share of population) | percent of total population | · | 199 | 2010–2020 | 6/6, ≥2020 |  | Religionszugehörigkeit (teil) |
| `PEW_REL:jews` | Jews (share of population) | percent of total population | · | 199 | 2010–2020 | 6/6, ≥2020 |  | Religionszugehörigkeit (teil) |
| `PEW_REL:muslims` | Muslims (share of population) | percent of total population | · | 199 | 2010–2020 | 6/6, ≥2020 |  | Religionszugehörigkeit (haupt) |
| `PEW_REL:other_religions` | Other religions (share of population) | percent of total population | · | 199 | 2010–2020 | 6/6, ≥2020 |  | Religionszugehörigkeit (teil) |
| `PEW_REL:rdi` | Religious Diversity Index (RDI) |  | · | 199 | 2010–2020 | 6/6, ≥2020 |  | Religionszugehörigkeit (teil) |
| `PEW_REL:unaffiliated` | Religiously unaffiliated (share of population) | percent of total population | · | 199 | 2010–2020 | 6/6, ≥2020 |  | Religionszugehörigkeit (haupt) |

## Trust & Social Cohesion

| Code | Name | Einheit | Richtung | Länder | Zeitraum | Fokus | Issues | Begriff |
|---|---|---|---|---:|---|---|---:|---|
| `UNDP:gii` | Gender Inequality Index |  | ↑ schlecht | 172 | 1990–2023 | 6/6, ≥2023 |  | Ungleichheit (nicht_gleich); Gleichstel… |
| `EDELMAN:trust_business:age18_34` | Trust in Business (Ages 18-34) | percent of respondents | · | 28 | 2012–2025 | 4/6, ≥2025 (ohne BOL, PER) |  | Vertrauen (teil) |
| `EDELMAN:trust_business:age35_54` | Trust in Business (Ages 35-54) | percent of respondents | · | 28 | 2012–2025 | 4/6, ≥2025 (ohne BOL, PER) |  | Vertrauen (teil) |
| `EDELMAN:trust_business:age55plus` | Trust in Business (Ages 55+) | percent of respondents | · | 26 | 2012–2025 | 4/6, ≥2025 (ohne BOL, PER) |  | Vertrauen (teil) |
| `EDELMAN:trust_business:high_income` | Trust in Business (High Income) | percent of respondents | · | 28 | 2012–2025 | 4/6, ≥2025 (ohne BOL, PER) |  | Vertrauen (teil) |
| `EDELMAN:trust_business:low_income` | Trust in Business (Low Income) | percent of respondents | · | 28 | 2012–2025 | 4/6, ≥2025 (ohne BOL, PER) |  | Vertrauen (teil) |
| `EDELMAN:trust_business:men` | Trust in Business (Men) | percent of respondents | · | 28 | 2012–2025 | 4/6, ≥2025 (ohne BOL, PER) |  | Vertrauen (teil) |
| `EDELMAN:trust_business:middle_income` | Trust in Business (Middle Income) | percent of respondents | · | 28 | 2012–2025 | 4/6, ≥2025 (ohne BOL, PER) |  | Vertrauen (teil) |
| `EDELMAN:trust_business:total` | Trust in Business (Total) | percent of respondents | · | 28 | 2012–2025 | 4/6, ≥2025 (ohne BOL, PER) |  | Vertrauen (variante) |
| `EDELMAN:trust_business:women` | Trust in Business (Women) | percent of respondents | · | 28 | 2012–2025 | 4/6, ≥2025 (ohne BOL, PER) |  | Vertrauen (teil) |
| `EDELMAN:trust_government:age18_34` | Trust in Government (Ages 18-34) | percent of respondents | · | 28 | 2012–2025 | 4/6, ≥2025 (ohne BOL, PER) |  | Vertrauen (teil) |
| `EDELMAN:trust_government:age35_54` | Trust in Government (Ages 35-54) | percent of respondents | · | 28 | 2012–2025 | 4/6, ≥2025 (ohne BOL, PER) |  | Vertrauen (teil) |
| `EDELMAN:trust_government:age55plus` | Trust in Government (Ages 55+) | percent of respondents | · | 26 | 2012–2025 | 4/6, ≥2025 (ohne BOL, PER) |  | Vertrauen (teil) |
| `EDELMAN:trust_government:high_income` | Trust in Government (High Income) | percent of respondents | · | 28 | 2012–2025 | 4/6, ≥2025 (ohne BOL, PER) |  | Vertrauen (teil) |
| `EDELMAN:trust_government:low_income` | Trust in Government (Low Income) | percent of respondents | · | 28 | 2012–2025 | 4/6, ≥2025 (ohne BOL, PER) |  | Vertrauen (teil) |
| `EDELMAN:trust_government:men` | Trust in Government (Men) | percent of respondents | · | 28 | 2012–2025 | 4/6, ≥2025 (ohne BOL, PER) |  | Vertrauen (teil) |
| `EDELMAN:trust_government:middle_income` | Trust in Government (Middle Income) | percent of respondents | · | 28 | 2012–2025 | 4/6, ≥2025 (ohne BOL, PER) |  | Vertrauen (teil) |
| `EDELMAN:trust_government:total` | Trust in Government (Total) | percent of respondents | · | 28 | 2012–2025 | 4/6, ≥2025 (ohne BOL, PER) |  | Vertrauen (variante) |
| `EDELMAN:trust_government:women` | Trust in Government (Women) | percent of respondents | · | 28 | 2012–2025 | 4/6, ≥2025 (ohne BOL, PER) |  | Vertrauen (teil) |
| `EDELMAN:trust_media:age18_34` | Trust in Media (Ages 18-34) | percent of respondents | · | 28 | 2012–2025 | 4/6, ≥2025 (ohne BOL, PER) |  | Vertrauen (teil) |
| `EDELMAN:trust_media:age35_54` | Trust in Media (Ages 35-54) | percent of respondents | · | 28 | 2012–2025 | 4/6, ≥2025 (ohne BOL, PER) |  | Vertrauen (teil) |
| `EDELMAN:trust_media:age55plus` | Trust in Media (Ages 55+) | percent of respondents | · | 26 | 2012–2025 | 4/6, ≥2025 (ohne BOL, PER) |  | Vertrauen (teil) |
| `EDELMAN:trust_media:high_income` | Trust in Media (High Income) | percent of respondents | · | 28 | 2012–2025 | 4/6, ≥2025 (ohne BOL, PER) |  | Vertrauen (teil) |
| `EDELMAN:trust_media:low_income` | Trust in Media (Low Income) | percent of respondents | · | 28 | 2012–2025 | 4/6, ≥2025 (ohne BOL, PER) |  | Vertrauen (teil) |
| `EDELMAN:trust_media:men` | Trust in Media (Men) | percent of respondents | · | 28 | 2012–2025 | 4/6, ≥2025 (ohne BOL, PER) |  | Vertrauen (teil) |
| `EDELMAN:trust_media:middle_income` | Trust in Media (Middle Income) | percent of respondents | · | 28 | 2012–2025 | 4/6, ≥2025 (ohne BOL, PER) |  | Vertrauen (teil) |
| `EDELMAN:trust_media:total` | Trust in Media (Total) | percent of respondents | · | 28 | 2012–2025 | 4/6, ≥2025 (ohne BOL, PER) |  | Vertrauen (variante) |
| `EDELMAN:trust_media:women` | Trust in Media (Women) | percent of respondents | · | 28 | 2012–2025 | 4/6, ≥2025 (ohne BOL, PER) |  | Vertrauen (teil) |
| `EDELMAN:trust_ngo:age18_34` | Trust in NGOs (Ages 18-34) | percent of respondents | · | 28 | 2012–2025 | 4/6, ≥2025 (ohne BOL, PER) |  | Vertrauen (teil) |
| `EDELMAN:trust_ngo:age35_54` | Trust in NGOs (Ages 35-54) | percent of respondents | · | 28 | 2012–2025 | 4/6, ≥2025 (ohne BOL, PER) |  | Vertrauen (teil) |
| `EDELMAN:trust_ngo:age55plus` | Trust in NGOs (Ages 55+) | percent of respondents | · | 26 | 2012–2025 | 4/6, ≥2025 (ohne BOL, PER) |  | Vertrauen (teil) |
| `EDELMAN:trust_ngo:high_income` | Trust in NGOs (High Income) | percent of respondents | · | 28 | 2012–2025 | 4/6, ≥2025 (ohne BOL, PER) |  | Vertrauen (teil) |
| `EDELMAN:trust_ngo:low_income` | Trust in NGOs (Low Income) | percent of respondents | · | 28 | 2012–2025 | 4/6, ≥2025 (ohne BOL, PER) |  | Vertrauen (teil) |
| `EDELMAN:trust_ngo:men` | Trust in NGOs (Men) | percent of respondents | · | 28 | 2012–2025 | 4/6, ≥2025 (ohne BOL, PER) |  | Vertrauen (teil) |
| `EDELMAN:trust_ngo:middle_income` | Trust in NGOs (Middle Income) | percent of respondents | · | 28 | 2012–2025 | 4/6, ≥2025 (ohne BOL, PER) |  | Vertrauen (teil) |
| `EDELMAN:trust_ngo:total` | Trust in NGOs (Total) | percent of respondents | · | 28 | 2012–2025 | 4/6, ≥2025 (ohne BOL, PER) |  | Vertrauen (variante) |
| `EDELMAN:trust_ngo:women` | Trust in NGOs (Women) | percent of respondents | · | 28 | 2012–2025 | 4/6, ≥2025 (ohne BOL, PER) |  | Vertrauen (teil) |

## Wellbeing

| Code | Name | Einheit | Richtung | Länder | Zeitraum | Fokus | Issues | Begriff |
|---|---|---|---|---:|---|---|---:|---|
| `WHR:corruption` | Explained by: Perceptions of corruption | ladder points (contribution) | · | 154 | 2019–2025 | 6/6, ≥2025 |  | Korruption (nicht_gleich) |
| `WHR:freedom` | Explained by: Freedom to make life choices | ladder points (contribution) | · | 154 | 2019–2025 | 6/6, ≥2025 |  | Glück und Lebenszufriedenheit (teil) |
| `WHR:gdp_component` | Explained by: Log GDP per capita | ladder points (contribution) | · | 154 | 2019–2025 | 6/6, ≥2025 |  | BIP pro Kopf (nicht_gleich) |
| `WHR:generosity` | Explained by: Generosity | ladder points (contribution) | · | 154 | 2019–2025 | 6/6, ≥2025 |  | Glück und Lebenszufriedenheit (teil); S… |
| `WHR:health` | Explained by: Healthy life expectancy | ladder points (contribution) | · | 154 | 2019–2025 | 6/6, ≥2025 | 1 | Lebenserwartung (variante) |
| `WHR:life_evaluation` | Life evaluation (3-year average) | points on the Cantril ladder | ↑ gut | 164 | 2011–2025 | 6/6, ≥2025 |  | Glück und Lebenszufriedenheit (haupt) |
| `WHR:social_support` | Explained by: Social support | ladder points (contribution) | · | 154 | 2019–2025 | 6/6, ≥2025 |  | Glück und Lebenszufriedenheit (teil) |

## Lesehinweise je Code

Aus `key_info` (Zeilen mit „Note:“), nicht behobenen known_issues und dem Begriffe-Pilot („nicht verwechseln“). Nur Codes mit Hinweis.

- `CAF_WGI:donating_money`: The year in the database is the edition year; CAF states that an edition refers to data collected in the previous year (edition 2010 = data from 2009).
- `CAF_WGI:helping_stranger`: The year in the database is the edition year; CAF states that an edition refers to data collected in the previous year (edition 2010 = data from 2009).
- `CAF_WGI:total_score`: The year in the database is the edition year; CAF states that an edition refers to data collected in the previous year (edition 2010 = data from 2009).
- `CAF_WGI:volunteering_time`: The year in the database is the edition year; CAF states that an edition refers to data collected in the previous year (edition 2010 = data from 2009).
- `EDELMAN:trust_business:age18_34`: time_period is the edition year of the Trust Barometer; fieldwork usually lies in the autumn before (documented only for the 2025 edition). · The age band is taken from the block title "Ages 18-34" in the raw files; group sizes per country are not documented.
- `EDELMAN:trust_business:age35_54`: time_period is the edition year of the Trust Barometer; fieldwork usually lies in the autumn before (documented only for the 2025 edition). · The age band is taken from the block title "Ages 35-54" in the raw files; group sizes per country are not documented.
- `EDELMAN:trust_business:age55plus`: time_period is the edition year of the Trust Barometer; fieldwork usually lies in the autumn before (documented only for the 2025 edition). · The age band is taken from the block title "Ages 55+" in the raw files; group sizes per country are not documented.
- `EDELMAN:trust_business:high_income`: time_period is the edition year of the Trust Barometer; fieldwork usually lies in the autumn before (documented only for the 2025 edition). · The group is labelled "High Income" in the raw files; how it is delimited is not documented.
- `EDELMAN:trust_business:low_income`: time_period is the edition year of the Trust Barometer; fieldwork usually lies in the autumn before (documented only for the 2025 edition). · The group is labelled "Low Income" in the raw files; its cut-off is not documented in the raw files (secondary search summaries mention income quartiles within each country, not verified).
- `EDELMAN:trust_business:men`: time_period is the edition year of the Trust Barometer; fieldwork usually lies in the autumn before (documented only for the 2025 edition). · The group is taken from the block title "Men" in the raw files; how gender was recorded and the group size per country are not documented.
- `EDELMAN:trust_business:middle_income`: time_period is the edition year of the Trust Barometer; fieldwork usually lies in the autumn before (documented only for the 2025 edition). · The group is labelled "Middle Income" in the raw files; how it is delimited is not documented.
- `EDELMAN:trust_business:total`: time_period is the edition year of the Trust Barometer; fieldwork usually lies in the autumn before (documented only for the 2025 edition). · Total covers the whole country sample; sample size and weighting are not documented in the raw files.
- `EDELMAN:trust_business:women`: time_period is the edition year of the Trust Barometer; fieldwork usually lies in the autumn before (documented only for the 2025 edition). · The group is taken from the block title "Women" in the raw files; how gender was recorded and the group size per country are not documented.
- `EDELMAN:trust_government:age18_34`: time_period is the edition year of the Trust Barometer; fieldwork usually lies in the autumn before (documented only for the 2025 edition). · The age band is taken from the block title "Ages 18-34" in the raw files; group sizes per country are not documented.
- `EDELMAN:trust_government:age35_54`: time_period is the edition year of the Trust Barometer; fieldwork usually lies in the autumn before (documented only for the 2025 edition). · The age band is taken from the block title "Ages 35-54" in the raw files; group sizes per country are not documented.
- `EDELMAN:trust_government:age55plus`: time_period is the edition year of the Trust Barometer; fieldwork usually lies in the autumn before (documented only for the 2025 edition). · The age band is taken from the block title "Ages 55+" in the raw files; group sizes per country are not documented.
- `EDELMAN:trust_government:high_income`: time_period is the edition year of the Trust Barometer; fieldwork usually lies in the autumn before (documented only for the 2025 edition). · The group is labelled "High Income" in the raw files; how it is delimited is not documented.
- `EDELMAN:trust_government:low_income`: time_period is the edition year of the Trust Barometer; fieldwork usually lies in the autumn before (documented only for the 2025 edition). · The group is labelled "Low Income" in the raw files; its cut-off is not documented in the raw files (secondary search summaries mention income quartiles within each country, not verified).
- `EDELMAN:trust_government:men`: time_period is the edition year of the Trust Barometer; fieldwork usually lies in the autumn before (documented only for the 2025 edition). · The group is taken from the block title "Men" in the raw files; how gender was recorded and the group size per country are not documented.
- `EDELMAN:trust_government:middle_income`: time_period is the edition year of the Trust Barometer; fieldwork usually lies in the autumn before (documented only for the 2025 edition). · The group is labelled "Middle Income" in the raw files; how it is delimited is not documented.
- `EDELMAN:trust_government:total`: time_period is the edition year of the Trust Barometer; fieldwork usually lies in the autumn before (documented only for the 2025 edition). · Total covers the whole country sample; sample size and weighting are not documented in the raw files. · nicht verwechseln: Nur 28 Länder, Umfrage der PR-Agentur Edelman, nicht repräsentativ für ärmere Länder.
- `EDELMAN:trust_government:women`: time_period is the edition year of the Trust Barometer; fieldwork usually lies in the autumn before (documented only for the 2025 edition). · The group is taken from the block title "Women" in the raw files; how gender was recorded and the group size per country are not documented.
- `EDELMAN:trust_media:age18_34`: time_period is the edition year of the Trust Barometer; fieldwork usually lies in the autumn before (documented only for the 2025 edition). · The age band is taken from the block title "Ages 18-34" in the raw files; group sizes per country are not documented.
- `EDELMAN:trust_media:age35_54`: time_period is the edition year of the Trust Barometer; fieldwork usually lies in the autumn before (documented only for the 2025 edition). · The age band is taken from the block title "Ages 35-54" in the raw files; group sizes per country are not documented.
- `EDELMAN:trust_media:age55plus`: time_period is the edition year of the Trust Barometer; fieldwork usually lies in the autumn before (documented only for the 2025 edition). · The age band is taken from the block title "Ages 55+" in the raw files; group sizes per country are not documented.
- `EDELMAN:trust_media:high_income`: time_period is the edition year of the Trust Barometer; fieldwork usually lies in the autumn before (documented only for the 2025 edition). · The group is labelled "High Income" in the raw files; how it is delimited is not documented.
- `EDELMAN:trust_media:low_income`: time_period is the edition year of the Trust Barometer; fieldwork usually lies in the autumn before (documented only for the 2025 edition). · The group is labelled "Low Income" in the raw files; its cut-off is not documented in the raw files (secondary search summaries mention income quartiles within each country, not verified).
- `EDELMAN:trust_media:men`: time_period is the edition year of the Trust Barometer; fieldwork usually lies in the autumn before (documented only for the 2025 edition). · The group is taken from the block title "Men" in the raw files; how gender was recorded and the group size per country are not documented.
- `EDELMAN:trust_media:middle_income`: time_period is the edition year of the Trust Barometer; fieldwork usually lies in the autumn before (documented only for the 2025 edition). · The group is labelled "Middle Income" in the raw files; how it is delimited is not documented.
- `EDELMAN:trust_media:total`: time_period is the edition year of the Trust Barometer; fieldwork usually lies in the autumn before (documented only for the 2025 edition). · Total covers the whole country sample; which media types are meant is not defined in the raw files.
- `EDELMAN:trust_media:women`: time_period is the edition year of the Trust Barometer; fieldwork usually lies in the autumn before (documented only for the 2025 edition). · The group is taken from the block title "Women" in the raw files; how gender was recorded and the group size per country are not documented.
- `EDELMAN:trust_ngo:age18_34`: time_period is the edition year of the Trust Barometer; fieldwork usually lies in the autumn before (documented only for the 2025 edition). · The age band is taken from the block title "Ages 18-34" in the raw files; group sizes per country are not documented.
- `EDELMAN:trust_ngo:age35_54`: time_period is the edition year of the Trust Barometer; fieldwork usually lies in the autumn before (documented only for the 2025 edition). · The age band is taken from the block title "Ages 35-54" in the raw files; group sizes per country are not documented.
- `EDELMAN:trust_ngo:age55plus`: time_period is the edition year of the Trust Barometer; fieldwork usually lies in the autumn before (documented only for the 2025 edition). · The age band is taken from the block title "Ages 55+" in the raw files; group sizes per country are not documented.
- `EDELMAN:trust_ngo:high_income`: time_period is the edition year of the Trust Barometer; fieldwork usually lies in the autumn before (documented only for the 2025 edition). · The group is labelled "High Income" in the raw files; how it is delimited is not documented.
- `EDELMAN:trust_ngo:low_income`: time_period is the edition year of the Trust Barometer; fieldwork usually lies in the autumn before (documented only for the 2025 edition). · The group is labelled "Low Income" in the raw files; its cut-off is not documented in the raw files (secondary search summaries mention income quartiles within each country, not verified).
- `EDELMAN:trust_ngo:men`: time_period is the edition year of the Trust Barometer; fieldwork usually lies in the autumn before (documented only for the 2025 edition). · The group is taken from the block title "Men" in the raw files; how gender was recorded and the group size per country are not documented.
- `EDELMAN:trust_ngo:middle_income`: time_period is the edition year of the Trust Barometer; fieldwork usually lies in the autumn before (documented only for the 2025 edition). · The group is labelled "Middle Income" in the raw files; how it is delimited is not documented.
- `EDELMAN:trust_ngo:total`: time_period is the edition year of the Trust Barometer; fieldwork usually lies in the autumn before (documented only for the 2025 edition). · Total covers the whole country sample; sample size and weighting are not documented in the raw files.
- `EDELMAN:trust_ngo:women`: time_period is the edition year of the Trust Barometer; fieldwork usually lies in the autumn before (documented only for the 2025 edition). · The group is taken from the block title "Women" in the raw files; how gender was recorded and the group size per country are not documented.
- `GLOTTOLOG:ldi`: Equivalent to a Greenberg-type index only if all languages had equal speaker shares; it adds no information beyond n_languages.
- `GLOTTOLOG:n_families`: Glottolog top-level units also include collective categories such as pidgin, sign language, artificial language, mixed language and bookkeeping, which count like genetic families.
- `GLOTTOLOG:n_languages`: Extinct languages, sign languages, pidgins, constructed languages and bookkeeping entries with a country code are also counted, so the value is a catalogue count, not a count of living languages or speakers.
- `HOFSTEDE:idv`: country-level position relative to other countries, not a measurement of individuals; a high score means more individualist, a low score more collectivist. · time_period 2015 is the file edition, not a survey year; there is no time series.
- `HOFSTEDE:ivr`: country-level position relative to other countries, not a measurement of individuals; a high score means more indulgence, a low score more restraint. · time_period 2015 is the file edition, not a survey year; there is no time series.
- `HOFSTEDE:lto`: country-level position relative to other countries, not a measurement of individuals; coverage is larger than for pdi, idv, mas and uai. · time_period 2015 is the file edition, not a survey year; there is no time series.
- `HOFSTEDE:mas`: country-level position relative to other countries, not a measurement of individuals; high scores mean more masculine, low scores more feminine. · time_period 2015 is the file edition, not a survey year; there is no time series.
- `HOFSTEDE:pdi`: country-level position relative to other countries, not a measurement of individuals; a higher score means more acceptance of unequal power. · time_period 2015 is the file edition, not a survey year; there is no time series. · nicht verwechseln: Nur 69 Länder, Werte aus Befragungen von IBM-Mitarbeitern (1970er), kein Zeitverlauf.
- `HOFSTEDE:uai`: country-level position relative to other countries, not a measurement of individuals; a higher score means less tolerance for uncertainty and ambiguity. · time_period 2015 is the file edition, not a survey year; there is no time series.
- `NOBEL:lit`: A missing row means no laureate (0); zeros are not stored. Birth country is not citizenship, residence or language of the author.
- `PEW_REL:christians`: Measures religious affiliation, not belief intensity or practice. · nicht verwechseln: Religiosität (wie gläubig): WVS `A006`, `F063`.
- `PEW_REL:rdi`: The index measures how evenly groups are distributed, not which group dominates.
- `SAMAYO:has_national_dish`: 0 means no entry in the source, not that the country has no national dish.
- `UNDP:gii`: nicht verwechseln: GDI (misst den Unterschied im HDI zwischen Frauen und Männern; dort bedeutet ein Wert nahe 1 Gleichstand, beim GII dagegen nahe 0 – eigene Folgerung aus den Formeln).
- `UNESCO_ICH:rl`: Many inscriptions fall in 2008, the first year of the list.
- `UNESCO_ICH:total`: Countries without inscriptions, such as the USA, have no rows.
- `UNESCO_ICH:usl`: A higher value means more elements in need of urgent safeguarding were listed, not better heritage protection.
- `UNESCO_WHC:total`: A higher count reflects the number of inscribed properties, not their quality or the cultural wealth of a country.
- `WHR:corruption`: Because the coefficient is negative, a higher contribution means less perceived corruption than in Dystopia; it is apparently coefficient x (country value - Dystopia value), inferred from Tables 8 and 20. · nicht verwechseln: Dem Anteil, der Korruption wahrnimmt: Hohe Wahrnehmung führt zu einem niedrigen Beitrag.
- `WHR:freedom`: The value is a contribution in ladder points, not a freedom score; it is apparently coefficient x (country value - Dystopia value), inferred from Tables 8 and 20.
- `WHR:gdp_component`: The value is a contribution in ladder points, not income; it is apparently coefficient x (country value - Dystopia value), inferred from Tables 8 and 20. · nicht verwechseln: BIP pro Kopf in Dollar. Der Wert für 2025 stützt sich auf fortgeschriebenes BIP (Prognosen von OECD bzw. Weltbank).
- `WHR:generosity`: The value is a contribution in ladder points, not a donation rate; it is apparently coefficient x (country value - Dystopia value), inferred from Tables 8 and 20. · In Table 8 the ladder coefficient for generosity carries no significance stars.
- `WHR:health`: The value is a contribution in ladder points, not years; it is apparently coefficient x (country value - Dystopia value), inferred from Tables 8 and 20. · known_issue 80: WHR:health: one value of 0 per year (reference country of the decomposition) · nicht verwechseln: Jahren gesunder Lebenserwartung. Die Werte der letzten Jahre beruhen auf Fortschreibung.
- `WHR:life_evaluation`: The year in the database is most likely the end year of the three-year window (inferred from the 2023-2025 ranking, not stated for earlier years).
- `WHR:social_support`: The value is a contribution in ladder points, not the share of people with support; it is apparently coefficient x (country value - Dystopia value), inferred from Tables 8 and 20.
- `WVS:A001`: Gewichteter Ländermittelwert: the database value is the mean of respondent answer codes per country and survey year, weighted with S017 (original country weight), codes below 0 excluded; values near 1 leave little room to distinguish countries.
- `WVS:A002`: Gewichteter Ländermittelwert: the database value is the mean of respondent answer codes per country and survey year, weighted with S017 (original country weight), codes below 0 excluded.
- `WVS:A006`: Gewichteter Ländermittelwert: the database value is the mean of respondent answer codes per country and survey year, weighted with S017 (original country weight), codes below 0 excluded. · nicht verwechseln: Religionszugehörigkeit (PEW).
- `WVS:A008`: Gewichteter Ländermittelwert: the database value is the mean of respondent answer codes per country and survey year, weighted with S017 (original country weight), codes below 0 excluded.
- `WVS:A165`: Gewichteter Anteil: the database value is the share of answer 1 per country and survey year in percent, weighted with S017 (original country weight), codes below 0 excluded. · nicht verwechseln: Vertrauen in Institutionen (Edelman, WVS E069); WVS nur in Befragungswellen, nicht jährlich.
- `WVS:E035`: Gewichteter Ländermittelwert: the database value is the mean of respondent answer codes per country and survey year, weighted with S017 (original country weight), codes below 0 excluded.
- `WVS:E069_01`: Gewichteter Ländermittelwert: the database value is the mean of respondent answer codes per country and survey year, weighted with S017 (original country weight), codes below 0 excluded.
- `WVS:E069_02`: Gewichteter Ländermittelwert: the database value is the mean of respondent answer codes per country and survey year, weighted with S017 (original country weight), codes below 0 excluded.
- `WVS:E069_07`: Gewichteter Ländermittelwert: the database value is the mean of respondent answer codes per country and survey year, weighted with S017 (original country weight), codes below 0 excluded.
- `WVS:E069_11`: Gewichteter Ländermittelwert: the database value is the mean of respondent answer codes per country and survey year, weighted with S017 (original country weight), codes below 0 excluded.
- `WVS:E069_12`: Gewichteter Ländermittelwert: the database value is the mean of respondent answer codes per country and survey year, weighted with S017 (original country weight), codes below 0 excluded.
- `WVS:F034`: Gewichteter Anteil: the database value is the share of answer 1 per country and survey year in percent, weighted with S017 (original country weight), codes below 0 excluded; the shares of answers 2 and 3 are not stored.
- `WVS:F063`: Gewichteter Ländermittelwert: the database value is the mean of respondent answer codes per country and survey year, weighted with S017 (original country weight), codes below 0 excluded.
- `WVS:F118`: Gewichteter Ländermittelwert: the database value is the mean of respondent answer codes per country and survey year, weighted with S017 (original country weight), codes below 0 excluded.
- `WVS:F120`: Gewichteter Ländermittelwert: the database value is the mean of respondent answer codes per country and survey year, weighted with S017 (original country weight), codes below 0 excluded.
- `WVS:F121`: Gewichteter Ländermittelwert: the database value is the mean of respondent answer codes per country and survey year, weighted with S017 (original country weight), codes below 0 excluded.
- `WVS:survsagg`: Gewichteter Ländermittelwert: the database value is the mean of respondent factor scores per country and survey year, weighted with S017; negative values are real values; the direction of the poles is not stated on the page read.
- `WVS:tradagg`: Gewichteter Ländermittelwert: the database value is the mean of respondent factor scores per country and survey year, weighted with S017; negative values are real values; the direction of the poles is not stated on the page read.
- `WVS:tradrat5`: Gewichteter Ländermittelwert: the database value is the mean of respondent factor scores per country and survey year, weighted with S017; negative values are real values; the direction of the poles is not stated on the page read.

## Nicht behobene known_issues der ganzen Quelle

- CAF_WGI: 42: CI-172 CAF_WGI: DR Kongo fehlt, Kongo lückenhaft, weitere Schreibweisen verworfen
- HOFSTEDE: 14: HOFSTEDE: Regionen und Teilgruppen nicht geladen · 15: HOFSTEDE: Fassung ohne 0–100-Begrenzung, 6 Werte über 100 · 16: HOFSTEDE: Zeitbezug = Ausgabe 2015, kein Erhebungsjahr; lto ist die WVS-Fassung
- NOBEL: 132: NOBEL: Economics prize missing, organisations not counted, some countries matched by substring
- SAMAYO: 40: CI-172 SAMAYO: GBR-Fakten gelöscht (stammten von England/Wales), DR Kongo fehlt
- WVS: 118: WVS: D006 and D019 deprecated (CI-160)
