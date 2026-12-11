# Datenkarte: Politics, Governance & Law

**Erzeugt** 11.12.2026 12:39 von `scripts/datenkarte.py` aus der DB, nie von Hand ändern · Fingerabdruck `28ddf98267191e40` · Abdeckung Stand 2026-12-11 · Übersicht und Arbeitsablauf: `docs/DATENKARTE.md`

**124 aktive Codes** aus 13 Quellen (VDEM 59, GITOC 17, FSI 13, WB 9, POLITY5 6, ACLED 5, UNODC 4, FH 3, UCDP 3, WEF_GGGI 2, TI 1, RSF 1, SIPRI 1); 119 mit allen 6 Fokusländern; 8 mit nicht behobenem known_issue.

Spalten: Richtung (↑ gut = höher ist besser, · = neutral), Fokus = Fokusländer mit Werten, ≥J = jedes davon hat Werte bis mindestens J (letzten Wert je Land nehmen, CI-95), Issues = nicht behobene known_issues am Code (meist accepted), Begriff = Rolle in der Begriffsebene (Pilot). Lesehinweise und known_issues stehen unter der Tabelle.

## Democracy & Elections

| Code | Name | Einheit | Richtung | Länder | Zeitraum | Fokus | Issues | Begriff |
|---|---|---|---|---:|---|---|---:|---|
| `FH:CL` | Civil Liberties |  | ↑ schlecht | 194 | 1972–2024 | 6/6, ≥2024 |  | Demokratie (verwandt); Freiheitsrechte… |
| `FH:PR` | Political Rights |  | ↑ schlecht | 194 | 1972–2024 | 6/6, ≥2024 |  | Demokratie (variante) |
| `FH:STATUS` | Freedom Status |  | ↑ schlecht | 194 | 1972–2024 | 6/6, ≥2024 |  | Demokratie (variante) |
| `POLITY5:autoc` | Institutionalized Autocracy Score |  | ↑ schlecht | 165 | 1789–2020 | 6/6, ≥2018 |  | Demokratie (teil) |
| `POLITY5:democ` | Institutionalized Democracy Score |  | ↑ gut | 165 | 1789–2020 | 6/6, ≥2018 |  | Demokratie (variante) |
| `POLITY5:durable` | Regime Durability | years | · | 166 | 1776–2018 | 6/6, ≥2018 |  | Demokratie (verwandt) |
| `POLITY5:polcomp` | Political Competition |  | · | 165 | 1789–2020 | 6/6, ≥2018 |  | Demokratie (teil) |
| `POLITY5:polity2` | Polity2 Combined Democracy Score |  | ↑ gut | 166 | 1776–2020 | 6/6, ≥2018 |  | Demokratie (variante) |
| `POLITY5:xconst` | Executive Constraints (Decision Rules) |  | · | 165 | 1789–2020 | 6/6, ≥2018 |  | Demokratie (teil); Rechtsstaat (verwand… |
| `VDEM:v2x_delibdem` | Deliberative democracy index |  | · | 175 | 1900–2025 | 6/6, ≥2025 |  | Demokratie (variante) |
| `VDEM:v2x_delibdem_stock` | Deliberative Democracy Stock |  | · | 174 | 1901–2025 | 6/6, ≥2025 |  | Demokratie (nicht_gleich) |
| `VDEM:v2x_egaldem` | Egalitarian democracy index |  | · | 175 | 1900–2025 | 6/6, ≥2025 |  | Demokratie (variante) |
| `VDEM:v2x_egaldem_stock` | Egalitarian Democracy Stock |  | · | 174 | 1901–2025 | 6/6, ≥2025 |  | Demokratie (nicht_gleich) |
| `VDEM:v2x_libdem` | Liberal democracy index |  | ↑ gut | 175 | 1900–2025 | 6/6, ≥2025 |  | Demokratie (variante) |
| `VDEM:v2x_libdem_stock` | Liberal Democracy Stock |  | ↑ gut | 168 | 1900–2025 | 5/6, ≥2025 (ohne PER) |  | Demokratie (nicht_gleich) |
| `VDEM:v2x_partipdem` | Participatory democracy index |  | · | 175 | 1900–2025 | 6/6, ≥2025 |  | Demokratie (variante) |
| `VDEM:v2x_partipdem_stock` | Participatory Democracy Stock |  | · | 172 | 1900–2025 | 5/6, ≥2025 (ohne PER) |  | Demokratie (nicht_gleich) |
| `VDEM:v2x_polyarchy` | Electoral democracy index |  | ↑ gut | 175 | 1900–2025 | 6/6, ≥2025 |  | Demokratie (haupt) |
| `VDEM:v2x_polyarchy_stock` | Electoral Democracy Stock |  | ↑ gut | 171 | 1900–2025 | 5/6, ≥2025 (ohne PER) |  | Demokratie (nicht_gleich) |
| `VDEM:v2x_regime` | Regimes of the world – the RoW measure |  | ↑ gut | 175 | 1900–2025 | 6/6, ≥2025 |  | Demokratie (variante) |
| `VDEM:v2x_regime_amb` | Regimes of the world - the RoW measure with categories for ambiguous… |  | · | 175 | 1900–2025 | 6/6, ≥2025 |  | Demokratie (variante) |
| `VDEM:v2x_EDcomp_thick` | Electoral component index |  | · | 175 | 1900–2025 | 6/6, ≥2025 |  | Demokratie (teil) |
| `VDEM:v2x_elecoff` | Elected officials index |  | · | 175 | 1900–2025 | 6/6, ≥2025 |  | Demokratie (teil) |
| `VDEM:v2x_elecreg` | Electoral regime index |  | · | 175 | 1900–2025 | 6/6, ≥2025 |  | Demokratie (teil) |
| `VDEM:v2x_electoral_integrity` | Electoral Integrity Index |  | ↑ gut | 175 | 1900–2025 | 6/6, ≥2025 |  | Freie und faire Wahlen (haupt) |
| `VDEM:v2x_suffr` | Share of population with suffrage | share of adult citizens | ↑ gut | 175 | 1900–2025 | 6/6, ≥2025 |  | Demokratie (teil) |
| `WB:SG.GEN.PARL.ZS` | Proportion of seats held by women in national parliaments (%) | percent of seats | · | 193 | 1997–2025 | 6/6, ≥2025 |  | Gleichstellung der Geschlechter (teil) |
| `VDEM:v2cacamps` | Political polarization |  | · | 175 | 1900–2025 | 6/6, ≥2025 |  | Politische Polarisierung (haupt) |
| `VDEM:v2psbars` | Barriers to parties |  | ↑ gut | 175 | 1900–2025 | 6/6, ≥2025 |  | Demokratie (teil) |
| `VDEM:v2psparban` | Party ban |  | ↑ gut | 175 | 1900–2025 | 6/6, ≥2025 |  | Demokratie (teil) |
| `VDEM:v2psparban_ord` | Party ban (ordinal version) |  | ↑ gut | 175 | 1900–2025 | 6/6, ≥2025 |  | Demokratie (teil) |
| `VDEM:v2xps_party` | Party institutionalization index |  | · | 175 | 1900–2025 | 6/6, ≥2025 |  | Demokratie (teil) |
| `VDEM:v2x_divparctrl` | Divided party control index |  | · | 175 | 1900–2025 | 6/6, ≥2025 |  | Demokratie (verwandt) |
| `VDEM:v2x_ex_confidence` | Confidence dimension index |  | · | 175 | 1900–2025 | 6/6, ≥2025 |  | Demokratie (verwandt) |
| `VDEM:v2x_ex_direlect` | Direct election dimension index |  | · | 175 | 1900–2025 | 6/6, ≥2025 |  | Demokratie (verwandt) |
| `VDEM:v2x_ex_hereditary` | Hereditary dimension index |  | · | 175 | 1900–2025 | 6/6, ≥2025 |  | Demokratie (verwandt) |
| `VDEM:v2x_ex_military` | Military dimension index |  | · | 175 | 1900–2025 | 6/6, ≥2025 |  | Demokratie (verwandt); Militär (verwand… |
| `VDEM:v2x_ex_party` | Ruling party dimension index |  | · | 175 | 1900–2025 | 6/6, ≥2025 |  | Demokratie (verwandt) |
| `VDEM:v2x_feduni` | Division of power index |  | · | 175 | 1900–2025 | 6/6, ≥2025 |  | Demokratie (verwandt) |

## Rule of Law & Rights

| Code | Name | Einheit | Richtung | Länder | Zeitraum | Fokus | Issues | Begriff |
|---|---|---|---|---:|---|---|---:|---|
| `VDEM:v2x_civlib` | Civil liberties index |  | ↑ gut | 175 | 1900–2025 | 6/6, ≥2025 |  | Freiheitsrechte (variante) |
| `VDEM:v2x_clphy` | Physical violence index |  | ↑ gut | 175 | 1900–2025 | 6/6, ≥2025 |  | Freiheitsrechte (teil) |
| `VDEM:v2x_clpol` | Political civil liberties index |  | ↑ gut | 175 | 1900–2025 | 6/6, ≥2025 |  | Freiheitsrechte (teil) |
| `VDEM:v2x_clpriv` | Private civil liberties index |  | ↑ gut | 175 | 1900–2025 | 6/6, ≥2025 |  | Freiheitsrechte (teil) |
| `VDEM:v2x_freexp` | Freedom of expression index |  | ↑ gut | 175 | 1900–2025 | 6/6, ≥2025 |  | Freiheitsrechte (teil); Pressefreiheit… |
| `VDEM:v2x_freexp_altinf` | Freedom of Expression and Alternative Sources of Information index |  | ↑ gut | 175 | 1900–2025 | 6/6, ≥2025 |  | Freiheitsrechte (variante); Pressefreih… |
| `TI:CPI` | Corruption Perceptions Index |  | ↑ gut | 182 | 2012–2025 | 6/6, ≥2025 |  | Korruption (haupt) |
| `VDEM:v2x_corr` | Political corruption index |  | ↑ schlecht | 175 | 1900–2025 | 6/6, ≥2025 |  | Korruption (variante) |
| `VDEM:v2x_execorr` | Executive corruption index |  | ↑ schlecht | 175 | 1900–2025 | 6/6, ≥2025 |  | Korruption (variante) |
| `VDEM:v2x_neopat` | Neopatrimonial Rule Index |  | ↑ schlecht | 175 | 1900–2025 | 6/6, ≥2025 |  | Korruption (verwandt) |
| `VDEM:v2x_pubcorr` | Public sector corruption index |  | ↑ schlecht | 175 | 1900–2025 | 6/6, ≥2025 |  | Korruption (variante) |
| `WB:CC.EST` | Control of Corruption: Estimate |  | ↑ gut | 193 | 1996–2023 | 6/6, ≥2023 | 1 | Korruption (variante) |
| `VDEM:v2x_egal` | Egalitarian component index |  | · | 175 | 1900–2025 | 6/6, ≥2025 |  | Demokratie (teil) |
| `VDEM:v2x_gencl` | Women civil liberties index |  | ↑ gut | 175 | 1900–2025 | 6/6, ≥2025 |  | Gleichstellung der Geschlechter (teil);… |
| `VDEM:v2x_gencs` | Women civil society participation index |  | ↑ gut | 175 | 1900–2025 | 6/6, ≥2025 |  | Gleichstellung der Geschlechter (teil) |
| `VDEM:v2x_gender` | Women political empowerment index |  | ↑ gut | 175 | 1900–2025 | 6/6, ≥2025 |  | Gleichstellung der Geschlechter (varian… |
| `VDEM:v2x_genpp` | Women political participation index |  | ↑ gut | 175 | 1900–2025 | 6/6, ≥2025 |  | Gleichstellung der Geschlechter (teil) |
| `WEF_GGGI:gggi_ggi` | Overall Global Gender Gap Index |  | ↑ gut | 159 | static | keins |  | Gleichstellung der Geschlechter (haupt) |
| `WEF_GGGI:gggi_pes` | Global Gender Gap Political Empowerment Subindex |  | ↑ gut | 159 | static | keins |  | Gleichstellung der Geschlechter (teil) |
| `VDEM:v2x_api` | Additive polyarchy index |  | · | 175 | 1900–2025 | 6/6, ≥2025 |  | Demokratie (variante) |
| `VDEM:v2x_cspart` | Civil society participation index |  | · | 175 | 1900–2025 | 6/6, ≥2025 |  | Demokratie (teil) |
| `VDEM:v2x_frassoc_thick` | Freedom of association thick index |  | ↑ gut | 175 | 1900–2025 | 6/6, ≥2025 |  | Demokratie (teil); Freiheitsrechte (tei… |
| `VDEM:v2x_mpi` | Multiplicative polyarchy index |  | ↑ gut | 175 | 1900–2025 | 6/6, ≥2025 |  | Demokratie (variante) |
| `VDEM:v2x_partip` | Participatory component index |  | · | 175 | 1900–2025 | 6/6, ≥2025 |  | Demokratie (teil) |
| `RSF:press_freedom` | Press Freedom Index |  | ↑ schlecht | 177 | 2013–2021 | 6/6, ≥2021 | 1 | Freiheitsrechte (verwandt); Pressefreih… |
| `VDEM:v2x_accountability` | Accountability index |  | ↑ gut | 175 | 1900–2025 | 6/6, ≥2025 |  | Rechtsstaat (variante) |
| `VDEM:v2x_diagacc` | Diagonal accountability index |  | ↑ gut | 175 | 1900–2025 | 6/6, ≥2025 |  | Rechtsstaat (teil) |
| `VDEM:v2x_horacc` | Horizontal accountability index |  | ↑ gut | 175 | 1900–2025 | 6/6, ≥2025 |  | Rechtsstaat (teil) |
| `VDEM:v2x_hosabort` | Presidential election aborted |  | · | 175 | 1900–2025 | 6/6, ≥2025 |  | Demokratie (teil) |
| `VDEM:v2x_hosinter` | Chief executive no longer elected |  | · | 175 | 1900–2025 | 6/6, ≥2025 | 1 | Demokratie (teil) |
| `VDEM:v2x_jucon` | Judicial constraints on the executive index |  | ↑ gut | 175 | 1900–2025 | 6/6, ≥2025 |  | Rechtsstaat (variante) |
| `VDEM:v2x_legabort` | Legislative or constituent assembly election aborted |  | · | 175 | 1900–2025 | 6/6, ≥2025 |  | Demokratie (teil) |
| `VDEM:v2x_liberal` | Liberal component index |  | ↑ gut | 175 | 1900–2025 | 6/6, ≥2025 |  | Demokratie (teil) |
| `VDEM:v2x_rule` | Rule of law index |  | ↑ gut | 175 | 1900–2025 | 6/6, ≥2025 |  | Rechtsstaat (variante) |
| `VDEM:v2x_veracc` | Vertical accountability index |  | ↑ gut | 175 | 1900–2025 | 6/6, ≥2025 |  | Rechtsstaat (teil) |
| `WB:RL.EST` | Rule of Law: Estimate |  | ↑ gut | 193 | 1996–2023 | 6/6, ≥2023 | 1 | Rechtsstaat (haupt) |

## Security & Conflict

| Code | Name | Einheit | Richtung | Länder | Zeitraum | Fokus | Issues | Begriff |
|---|---|---|---|---:|---|---|---:|---|
| `UCDP:ged_deaths_civilians` | Civilian Deaths from Organized Violence (GED) | civilian deaths | ↑ schlecht | 126 | 1989–2025 | 6/6, ≥2023 |  | Krieg und bewaffnete Konflikte (teil) |
| `UCDP:ged_deaths_total` | Organized Violence Deaths (Total, GED) | deaths | ↑ schlecht | 126 | 1989–2025 | 6/6, ≥2023 |  | Kriminalität (nicht_gleich); Krieg und… |
| `UCDP:ged_events` | Organized Violence Events (Count, GED) | events | ↑ schlecht | 126 | 1989–2025 | 6/6, ≥2023 |  | Krieg und bewaffnete Konflikte (variant… |
| `UNODC:homicide_count` | Intentional homicide victims | victims | · | 199 | 1990–2024 | 6/6, ≥2021 |  | Kriminalität (variante) |
| `UNODC:homicide_rate` | Intentional homicide victims, rate per 100,000 population | victims per 100,000 populat… | ↑ schlecht | 199 | 1990–2024 | 6/6, ≥2021 |  | Kriminalität (haupt); Krieg und bewaffn… |
| `UNODC:prison_occupancy` | Prisoners detained as a share of official prison capacity | % of official prison capaci… | ↑ schlecht | 202 | 2004–2026 | 6/6, ≥2024 |  | Gefängnisse und Haft (haupt) |
| `UNODC:prison_rate` | Prison population rate | prisoners per 100,000 popul… | · | 219 | 1993–2026 | 6/6, ≥2024 |  | Gefängnisse und Haft (haupt) |
| `GITOC:aml` | Anti-money laundering |  | ↑ gut | 193 | 2021–2025 | 6/6, ≥2025 |  | Kriminalität (verwandt) |
| `GITOC:arms_trafficking` | Arms trafficking |  | ↑ schlecht | 193 | 2021–2025 | 6/6, ≥2025 |  | Kriminalität (teil) |
| `GITOC:cannabis` | Cannabis trade |  | ↑ schlecht | 193 | 2021–2025 | 6/6, ≥2025 |  | Cannabis (haupt) |
| `GITOC:cocaine` | Cocaine trade |  | ↑ schlecht | 193 | 2021–2025 | 6/6, ≥2025 |  | Kokain (haupt) |
| `GITOC:criminal_actors` | Criminal actors |  | ↑ schlecht | 193 | 2021–2025 | 6/6, ≥2025 |  | Kriminalität (teil) |
| `GITOC:criminal_markets` | Criminal markets |  | ↑ schlecht | 193 | 2021–2025 | 6/6, ≥2025 |  | Kriminalität (teil) |
| `GITOC:criminality` | Criminality |  | ↑ schlecht | 193 | 2021–2025 | 6/6, ≥2025 |  | Kriminalität (haupt) |
| `GITOC:financial_crimes` | Financial crimes |  | ↑ schlecht | 193 | 2023–2025 | 6/6, ≥2025 |  | Kriminalität (teil) |
| `GITOC:governance` | Political leadership and governance |  | ↑ gut | 193 | 2021–2025 | 6/6, ≥2025 |  | Kriminalität (verwandt); Regierungsqual… |
| `GITOC:heroin` | Heroin trade |  | ↑ schlecht | 193 | 2021–2025 | 6/6, ≥2025 |  | Heroin (haupt) |
| `GITOC:human_smuggling` | Human smuggling |  | ↑ schlecht | 193 | 2021–2025 | 6/6, ≥2025 |  | Kriminalität (teil) |
| `GITOC:human_trafficking` | Human trafficking |  | ↑ schlecht | 193 | 2021–2025 | 6/6, ≥2025 |  | Kriminalität (teil) |
| `GITOC:law_enforcement` | Law enforcement |  | ↑ gut | 193 | 2021–2025 | 6/6, ≥2025 |  | Kriminalität (verwandt) |
| `GITOC:mafia` | Mafia-style groups |  | ↑ schlecht | 193 | 2021–2025 | 6/6, ≥2025 |  | Kriminalität (teil) |
| `GITOC:resilience` | Resilience |  | ↑ gut | 193 | 2021–2025 | 6/6, ≥2025 |  | Kriminalität (verwandt) |
| `GITOC:state_actors` | State-embedded actors |  | ↑ schlecht | 193 | 2021–2025 | 6/6, ≥2025 |  | Kriminalität (teil) |
| `GITOC:synthetic_drugs` | Synthetic drug trade |  | ↑ schlecht | 193 | 2021–2025 | 6/6, ≥2025 |  | Synthetische Drogen (haupt) |
| `ACLED:civilian_fatalities` | Reported Civilian Fatalities (Total) | reported fatalities | ↑ schlecht | 243 | 1997–2026 | 6/6, ≥2025 |  | Krieg und bewaffnete Konflikte (teil) |
| `ACLED:civilian_targeting_events` | Events Targeting Civilians (Count) | events | ↑ schlecht | 243 | 1997–2026 | 6/6, ≥2025 |  | Krieg und bewaffnete Konflikte (teil) |
| `ACLED:demonstration_events` | Demonstration Events (Count) | events | · | 243 | 1997–2026 | 6/6, ≥2026 |  | Krieg und bewaffnete Konflikte (nicht_g… |
| `ACLED:fatalities` | Reported Fatalities (Total) | reported fatalities | ↑ schlecht | 243 | 1997–2026 | 6/6, ≥2026 |  | Kriminalität (nicht_gleich); Krieg und… |
| `ACLED:political_violence_events` | Political Violence Events (Count) | events | ↑ schlecht | 243 | 1997–2026 | 6/6, ≥2026 |  | Krieg und bewaffnete Konflikte (variant… |

## State Capacity & Institutions

| Code | Name | Einheit | Richtung | Länder | Zeitraum | Fokus | Issues | Begriff |
|---|---|---|---|---:|---|---|---:|---|
| `WB:GE.EST` | Government Effectiveness: Estimate |  | ↑ gut | 193 | 1996–2023 | 6/6, ≥2023 | 1 | Regierungsqualität (haupt) |
| `WB:PV.EST` | Political Stability and Absence of Violence/Terrorism: Estimate |  | ↑ gut | 193 | 1996–2023 | 6/6, ≥2023 | 1 | Regierungsqualität (variante); Fragile… |
| `WB:RQ.EST` | Regulatory Quality: Estimate |  | ↑ gut | 193 | 1996–2023 | 6/6, ≥2023 | 1 | Regierungsqualität (variante) |
| `WB:VA.EST` | Voice and Accountability: Estimate |  | ↑ gut | 193 | 1996–2023 | 6/6, ≥2023 | 1 | Demokratie (verwandt); Regierungsqualit… |
| `SIPRI:milex_gdp` | Military expenditure (% of GDP) | % | · | 166 | 1949–2025 | 6/6, ≥2025 |  | Militär (haupt) |
| `WB:MS.MIL.XPND.CD` | Military expenditure (current USD) | current US dollars | · | 166 | 1960–2025 | 6/6, ≥2025 |  | Militär (variante) |
| `WB:MS.MIL.XPND.GD.ZS` | Military expenditure (% of GDP) | percent of GDP | · | 165 | 1960–2025 | 6/6, ≥2025 |  | Militär (variante); Staatsausgaben (tei… |
| `FSI:c1_security` | Security Apparatus |  | ↑ schlecht | 179 | 2022–2022 | 6/6, ≥2022 |  | Fragile Staaten (teil) |
| `FSI:c2_elites` | Factionalized Elites |  | ↑ schlecht | 179 | 2022–2022 | 6/6, ≥2022 |  | Fragile Staaten (teil) |
| `FSI:c3_grievance` | Group Grievance |  | ↑ schlecht | 179 | 2022–2022 | 6/6, ≥2022 |  | Fragile Staaten (teil) |
| `FSI:e1_economy` | Economic Decline |  | ↑ schlecht | 179 | 2022–2022 | 6/6, ≥2022 |  | Fragile Staaten (teil) |
| `FSI:e2_inequality` | Uneven Economic Development |  | ↑ schlecht | 179 | 2022–2022 | 6/6, ≥2022 |  | Ungleichheit (nicht_gleich) |
| `FSI:e3_brain_drain` | Human Flight and Brain Drain |  | ↑ schlecht | 179 | 2022–2022 | 6/6, ≥2022 |  | Migration und Flüchtlinge (verwandt) |
| `FSI:p1_legitimacy` | State Legitimacy |  | ↑ schlecht | 179 | 2022–2022 | 6/6, ≥2022 |  | Fragile Staaten (teil) |
| `FSI:p2_services` | Public Services |  | ↑ schlecht | 179 | 2022–2022 | 6/6, ≥2022 |  | Regierungsqualität (verwandt); Fragile… |
| `FSI:p3_rights` | Human Rights and Rule of Law |  | ↑ schlecht | 179 | 2022–2022 | 6/6, ≥2022 |  | Rechtsstaat (verwandt); Fragile Staaten… |
| `FSI:s1_demographics` | Demographic Pressures |  | ↑ schlecht | 179 | 2022–2022 | 6/6, ≥2022 |  | Fragile Staaten (teil) |
| `FSI:s2_refugees` | Refugees and Internally Displaced Persons |  | ↑ schlecht | 179 | 2022–2022 | 6/6, ≥2022 |  | Migration und Flüchtlinge (verwandt) |
| `FSI:total` | Fragile States Index Total Score |  | ↑ schlecht | 179 | 2022–2022 | 6/6, ≥2022 |  | Fragile Staaten (haupt) |
| `FSI:x1_external` | External Intervention |  | ↑ schlecht | 179 | 2022–2022 | 6/6, ≥2022 |  | Fragile Staaten (teil) |

## Lesehinweise je Code

Aus `key_info` (Zeilen mit „Note:“), nicht behobenen known_issues und dem Begriffe-Pilot („nicht verwechseln“). Nur Codes mit Hinweis.

- `ACLED:demonstration_events`: Counts events, not participants; 2026 is a partial year (file version as of 3 July 2026). · nicht verwechseln: Proteste und Unruhen, kein bewaffneter Konflikt. · nicht verwechseln: Politischer Gewalt (`political_violence_events`).
- `ACLED:fatalities`: nicht verwechseln: Politische Gewalt und Konflikt, keine Kriminalität.
- `ACLED:political_violence_events`: The file version is as of 3 July 2026, so 2026 is a partial year. · nicht verwechseln: Bewaffnete politische Gewalt (Kämpfe, Angriffe), keine Demonstrationen.
- `FH:CL`: Only countries are loaded; territories such as Hong Kong or Puerto Rico are not included.
- `FH:PR`: Only countries are loaded; territories such as Hong Kong or Puerto Rico are not included. · nicht verwechseln: den Punktwerten 0–40 (nicht in unserer DB) und mit FH:CL.
- `FH:STATUS`: The distances between 1, 2 and 3 are codes for groups, not equal steps of a measurement.
- `FSI:e1_economy`: The source file labels this column "E1: Economy"; the methodology brochure calls it "Economic Decline".
- `FSI:e2_inequality`: The source file labels this column "E2: Economic Inequality"; the methodology brochure calls it "Uneven Economic Development". · nicht verwechseln: Wirtschaftliche Ungleichheit im Fragile States Index ist eine Expertenbewertung mehrerer Gruppen-Benachteiligungen, kein Verteilungsmaß wie der Gini.
- `FSI:e3_brain_drain`: nicht verwechseln: S2 (Flüchtlinge und Vertriebene).
- `FSI:p3_rights`: The source file labels this column "P3: Human Rights"; the methodology brochure calls it "Human Rights and Rule of Law".
- `FSI:s2_refugees`: nicht verwechseln: E3 (Abwanderung Gebildeter).
- `FSI:total`: In the 2022 file the Total equals the sum of the twelve indicator scores (checked for Germany: 23.6). · nicht verwechseln: Höher heißt fragiler.
- `GITOC:aml`: Definitions are taken from the 2023 report; the database also holds the 2021 and 2025 editions.
- `GITOC:cannabis`: nicht verwechseln: Konsum („wer kifft am meisten“): nicht in der DB.
- `GITOC:cocaine`: nicht verwechseln: Konsum: Die DB hat keine Konsumdaten, der Konsum ging nur in die Einschätzung der Marktgröße ein. Expertenurteil.
- `GITOC:criminality`: nicht verwechseln: Allgemeiner Kriminalität oder Gewalt; Expertenurteil, kein gezählter Wert. Seit 2023 neue Teilindikatoren, Vergleich mit 2021 vorsichtig.
- `GITOC:heroin`: nicht verwechseln: Konsum: nicht in der DB.
- `GITOC:synthetic_drugs`: nicht verwechseln: Konsum: nicht in der DB.
- `POLITY5:autoc`: Runs opposite to democ and polity2: a higher value means more autocratic.
- `POLITY5:democ`: Civil liberties are not coded in this index.
- `POLITY5:durable`: Has no fixed maximum; it grows with the length of regime stability.
- `POLITY5:polity2`: The same value can hide different combinations of democ and autoc scores, especially in the middle of the scale.
- `RSF:press_freedom`: The data come via Our World in Data (file supplied by RSF by email), cover 2013-2021 only, and OWID does not describe any processing. · known_issue 133: RSF: series ends in 2021 and uses the old scale (lower = more press freedom)
- `TI:CPI`: nicht verwechseln: Bürgerbefragungen zu erlebter Korruption (z. B. Global Corruption Barometer, nur als Hinweis; nicht in diesem Lauf belegt) und dem Rang (Rank), der nicht in der DB steht. **Achtung:** In der DB hängen die Nigeria-Werte (NGA) an den Niger-We…
- `UCDP:ged_deaths_civilians`: Persons of unknown status are not included; country-years without events are absent, not 0.
- `UCDP:ged_deaths_total`: Country-years without any event are absent from the data (no row), not recorded as 0. · nicht verwechseln: Tote organisierter Gewalt (Krieg, Konflikt), keine Kriminalität. · nicht verwechseln: Kriminalität (`UNODC:homicide_rate`).
- `UCDP:ged_events`: Events differ in size and some are aggregated, so many events do not necessarily mean many deaths; country-years without events are absent, not 0.
- `UNODC:homicide_count`: Absolute numbers depend strongly on population size; for comparing countries use the rate (UNODC:homicide_rate).
- `UNODC:homicide_rate`: nicht verwechseln: Der absoluten Zahl (`homicide_count`) und Konflikttoten (ACLED, UCDP); die Vergleichbarkeit hängt an Justiz und Erfassung. · nicht verwechseln: Mordopfer im Alltag (Kriminalität), keine Kriegs- oder Konflikttoten.
- `UNODC:prison_rate`: Years differ between countries (not every country has every year), so compare countries only for the same or nearby years.
- `VDEM:v2x_accountability`: This indicator holds the unbounded version, not the 0-1 *_osp version.
- `VDEM:v2x_api`: Because it is an average, a weakness in one component can be offset by strength in others.
- `VDEM:v2x_delibdem_stock`: nicht verwechseln: Aufsummierte Erfahrung (Bestand), nicht der Stand im Jahr.
- `VDEM:v2x_diagacc`: This indicator holds the unbounded version, not the 0-1 *_osp version.
- `VDEM:v2x_egaldem_stock`: nicht verwechseln: Aufsummierte Erfahrung (Bestand), nicht der Stand im Jahr.
- `VDEM:v2x_hosinter`: known_issue 6: Fragwürdig ob nützlich
- `VDEM:v2x_libdem`: Because the formula multiplies both components, a country cannot score high without also scoring high on electoral democracy. · nicht verwechseln: mit `v2x_liberal`: Diese Komponente misst nur das liberale Prinzip, ohne Wahlen.
- `VDEM:v2x_libdem_stock`: nicht verwechseln: Aufsummierte Erfahrung mit liberaler Demokratie (Bestand), nicht der Stand im Jahr.
- `VDEM:v2x_partip`: Mixes expert ratings (civil society) with factual codings (direct votes, subnational elections).
- `VDEM:v2x_partipdem_stock`: nicht verwechseln: Aufsummierte Erfahrung (Bestand), nicht der Stand im Jahr.
- `VDEM:v2x_polyarchy`: Weak scores in one sub-component are only partly compensated by others, so small changes near the bottom can matter more. · nicht verwechseln: mit dem Electoral Regime Index oder mit den bloßen Komponenten (z. B. `v2xel_frefair`, Clean Elections).
- `VDEM:v2x_polyarchy_stock`: nicht verwechseln: Aufsummierte Demokratieerfahrung über Jahrzehnte (Bestand), nicht der Stand im Jahr.
- `VDEM:v2x_regime`: The point classification carries no uncertainty; the separate variable v2x_regime_amb adds categories for ambiguous cases. · nicht verwechseln: mit den stetigen Indizes: Kleine Messänderungen nahe einer Schwelle können die Kategorie kippen.
- `VDEM:v2x_rule`: Several inputs (e.g. judicial corruption, executive bribery) also feed the political corruption index, so both indices are not independent.
- `WB:CC.EST`: Higher values mean better control of corruption; scores are relative to other countries, and small differences may lie within the margin of error. · known_issue 58: WGI estimate not updatable via the World Bank API (state May 2026)
- `WB:GE.EST`: Higher values mean more effective government; scores are relative to other countries, and small differences may lie within the margin of error. · known_issue 59: WGI estimate not updatable via the World Bank API (state May 2026)
- `WB:MS.MIL.XPND.CD`: Current-dollar values mix inflation and exchange-rate changes with real changes; for comparisons over time or between countries the share of GDP is often more useful.
- `WB:PV.EST`: The source measures the likelihood of instability; higher scores mean more stability and less violence, and small differences may lie within the margin of error. · known_issue 60: WGI estimate not updatable via the World Bank API (state May 2026)
- `WB:RL.EST`: Small differences between countries or years may lie within the confidence interval. · known_issue 61: WGI estimate not updatable via the World Bank API (state May 2026)
- `WB:RQ.EST`: Small differences between countries or years may lie within the confidence interval. · known_issue 62: WGI estimate not updatable via the World Bank API (state May 2026)
- `WB:SG.GEN.PARL.ZS`: Upper chambers such as senates are not included.
- `WB:VA.EST`: Small differences between countries or years may lie within the confidence interval. · known_issue 63: WGI estimate not updatable via the World Bank API (state May 2026)
- `WEF_GGGI:gggi_ggi`: nicht verwechseln: UNDP `gii` (misst Benachteiligung, Skala umgekehrt).
- `WEF_GGGI:gggi_pes`: In the project database this subindex was previously labelled as Economic Participation; the QoG codebook assigns gggi_pes to Political Empowerment.

## Nicht behobene known_issues der ganzen Quelle

- ACLED: 127: ACLED: zero rows missing from 2022 on
- FH: 35: CI-172 FH: historische Einheiten nicht geladen
- POLITY5: 11: POLITY5: Vorgängerstaaten und historische Einheiten nicht geladen · 12: POLITY5: Sondercodes -66/-77/-88 nicht als Werte geladen · 13: POLITY5: Datenstand 2018, nur USA bis 2020; Projekt ohne reguläre Updates
- VDEM: 1: V-Dem erst ab 1900 geladen · 7: V-Dem: Deutschland 1945–1948 ohne Werte, 1949–1990 = BRD · 8: V-Dem: nur Punktschätzer geladen (keine _codelow/_codehigh/_sd/_osp/_ord) · 9: V-Dem: 8 Einheiten ohne Ländercode verworfen (DDR, Kosovo, Gaza, Somaliland, Südjemen, Sansibar …)
