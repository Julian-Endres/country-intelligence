# Datenkarte: International Relations & Global Integration

**Erzeugt** 05.12.2026 13:52 von `scripts/datenkarte.py` aus der DB, nie von Hand ändern · Fingerabdruck `04b8a3bf5c7490f4` · Abdeckung Stand 2026-12-02 · Übersicht und Arbeitsablauf: `docs/DATENKARTE.md`

**38 aktive Codes** aus 5 Quellen (UNVOTE 16, KOF 9, ATOP 6, HENLEY 4, IGO 3); 34 mit allen 6 Fokusländern; 0 mit nicht behobenem known_issue.

Spalten: Richtung (↑ gut = höher ist besser, · = neutral), Fokus = Fokusländer mit Werten, ≥J = jedes davon hat Werte bis mindestens J (letzten Wert je Land nehmen, CI-95), Issues = nicht behobene known_issues am Code (meist accepted), Begriff = Rolle in der Begriffsebene (Pilot). Lesehinweise und known_issues stehen unter der Tabelle.

## Diplomatic Alignment

| Code | Name | Einheit | Richtung | Länder | Zeitraum | Fokus | Issues | Begriff |
|---|---|---|---|---:|---|---|---:|---|
| `UNVOTE:abstain_share` | UN GA: Share of Abstentions (%) | percent of recorded votes | · | 193 | 1946–2025 | 6/6, ≥2025 |  |  |
| `UNVOTE:agree_brics` | UN GA: Voting agreement with BRICS (%) | percent of joint votes | · | 193 | 1946–2025 | 6/6, ≥2025 |  |  |
| `UNVOTE:agree_chn` | UN GA: Voting agreement with China (%) | percent of joint votes | · | 193 | 1946–2025 | 6/6, ≥2025 |  |  |
| `UNVOTE:agree_eu` | UN GA: Voting agreement with EU core (%) | percent of joint votes | · | 193 | 1946–2025 | 6/6, ≥2025 |  |  |
| `UNVOTE:agree_rus` | UN GA: Voting agreement with Russia (%) | percent of joint votes | · | 193 | 1992–2025 | 6/6, ≥2025 |  |  |
| `UNVOTE:agree_usa` | UN GA: Voting agreement with USA (%) | percent of joint votes | · | 193 | 1946–2025 | 6/6, ≥2025 |  |  |
| `UNVOTE:minority_share` | UN GA: Share of votes on losing side (%) | percent of Yes and No votes | · | 193 | 1946–2025 | 6/6, ≥2025 |  |  |
| `UNVOTE:n_votes` | UN GA: Recorded votes (incl. non-voting) | recorded votes | · | 193 | 1946–2025 | 6/6, ≥2025 |  |  |
| `UNVOTE:no_share` | UN GA: Share of No votes (%) | percent of recorded votes | · | 193 | 1946–2025 | 6/6, ≥2025 |  |  |
| `UNVOTE:nonvote_share` | UN GA: Share of Non-voting (%) | percent of recorded votes | · | 193 | 1946–2025 | 6/6, ≥2025 |  |  |
| `UNVOTE:yes_decolonize` | UN GA: Yes-rate on Decolonization resolutions (%) | percent of Yes, No and Abst… | · | 193 | 1983–2025 | 6/6, ≥2024 |  |  |
| `UNVOTE:yes_disarmament` | UN GA: Yes-rate on Disarmament resolutions (%) | percent of Yes, No and Abst… | · | 193 | 1983–2025 | 6/6, ≥2024 |  |  |
| `UNVOTE:yes_environment` | UN GA: Yes-rate on Environment resolutions (%) | percent of Yes, No and Abst… | · | 190 | 2018–2025 | 6/6, ≥2025 |  |  |
| `UNVOTE:yes_human_rights` | UN GA: Yes-rate on Human Rights resolutions (%) | percent of Yes, No and Abst… | · | 193 | 1983–2025 | 6/6, ≥2024 |  |  |
| `UNVOTE:yes_palestine` | UN GA: Yes-rate on Palestine resolutions (%) | percent of Yes, No and Abst… | · | 193 | 1983–2025 | 6/6, ≥2024 |  |  |
| `UNVOTE:yes_share` | UN GA: Share of Yes votes (%) | percent of recorded votes | · | 193 | 1946–2025 | 6/6, ≥2025 |  |  |

## Globalisation

| Code | Name | Einheit | Richtung | Länder | Zeitraum | Fokus | Issues | Begriff |
|---|---|---|---|---:|---|---|---:|---|
| `KOF:cugi` | KOF Cultural Globalisation Index |  | · | 190 | 1970–2023 | 6/6, ≥2023 |  |  |
| `KOF:ecgi` | KOF Economic Globalisation Index |  | · | 193 | 1970–2023 | 6/6, ≥2023 |  |  |
| `KOF:figi` | KOF Financial Globalisation Index |  | · | 194 | 1970–2023 | 6/6, ≥2023 |  |  |
| `KOF:gi` | KOF Globalisation Index (overall) |  | · | 196 | 1970–2023 | 6/6, ≥2023 |  |  |
| `KOF:ingi` | KOF Informational Globalisation Index |  | · | 200 | 1970–2023 | 6/6, ≥2023 |  |  |
| `KOF:ipgi` | KOF Interpersonal Globalisation Index |  | · | 202 | 1970–2023 | 6/6, ≥2023 |  |  |
| `KOF:pogi` | KOF Political Globalisation Index |  | · | 202 | 1970–2023 | 6/6, ≥2023 |  |  |
| `KOF:sogi` | KOF Social Globalisation Index |  | · | 202 | 1970–2023 | 6/6, ≥2023 |  |  |
| `KOF:trgi` | KOF Trade Globalisation Index |  | · | 192 | 1970–2023 | 6/6, ≥2023 |  |  |
| `HENLEY:evisa` | Passport: Destinations with e-visa | number of destinations | · | 198 | static | keins |  |  |
| `HENLEY:visa_free_total` | Passport: Destinations without a required visa (incl. e-visa and visa… | number of destinations | · | 198 | static | keins |  |  |
| `HENLEY:visa_on_arrival` | Passport: Destinations with visa on arrival | number of destinations | · | 198 | static | keins |  |  |
| `HENLEY:visa_required` | Passport: Destinations requiring advance visa | number of destinations | · | 198 | static | keins |  |  |

## Multilateral Integration

| Code | Name | Einheit | Richtung | Länder | Zeitraum | Fokus | Issues | Begriff |
|---|---|---|---|---:|---|---|---:|---|
| `IGO:n_full` | Number of full IGO memberships | IGO memberships | · | 194 | 1816–2014 | 6/6, ≥2014 |  |  |
| `IGO:n_memberships` | Number of IGO memberships (total) | IGO memberships | · | 194 | 1816–2014 | 6/6, ≥2014 |  |  |
| `IGO:n_observer` | Number of observer/associate memberships | IGO memberships | · | 194 | 1816–2014 | 6/6, ≥2014 |  |  |

## Security Alliances

| Code | Name | Einheit | Richtung | Länder | Zeitraum | Fokus | Issues | Begriff |
|---|---|---|---|---:|---|---|---:|---|
| `ATOP:has_consul` | CONSUL |  | · | 187 | 1815–2018 | 6/6, ≥2018 |  |  |
| `ATOP:has_defense` | DEFENSE |  | · | 187 | 1815–2018 | 6/6, ≥2018 |  |  |
| `ATOP:has_neutral` | NEUTRAL |  | · | 187 | 1815–2018 | 6/6, ≥2018 |  |  |
| `ATOP:has_nonagg` | NONAGG |  | · | 187 | 1815–2018 | 6/6, ≥2018 |  |  |
| `ATOP:has_offense` | OFFENSE |  | · | 187 | 1815–2018 | 6/6, ≥2018 |  |  |
| `ATOP:n_alliances` | NUMBER | alliances | · | 187 | 1815–2018 | 6/6, ≥2018 |  |  |

## Lesehinweise je Code

Aus `key_info` (Zeilen mit „Note:“), nicht behobenen known_issues und dem Begriffe-Pilot („nicht verwechseln“). Nur Codes mit Hinweis.

- `ATOP:has_neutral`: The code describes a treaty clause, not neutrality as a general status of a country.
- `ATOP:n_alliances`: Nonaggression pacts count as alliances, so the number mixes military pacts with weaker commitments; it says nothing about the strength of the commitments.
- `HENLEY:evisa`: The ETA category is not counted here but is counted as visa-free in HENLEY:visa_free_total. The data come from a community dataset on passportindex.org data, not from Henley & Partners.
- `HENLEY:visa_free_total`: The value equals the number of destinations minus HENLEY:visa_required, so it carries no independent information. The e-visa part is applied for in advance, so "no prior visa" in the name is misleading.
- `HENLEY:visa_on_arrival`: The count is included in HENLEY:visa_free_total. The data come from a community dataset on passportindex.org data, not from Henley & Partners.
- `HENLEY:visa_required`: The source value "no admission" is not counted here but as accessible in HENLEY:visa_free_total. The data come from a community dataset on passportindex.org data, not from Henley & Partners.
- `IGO:n_full`: Historical states (e.g. West and East Germany) are not loaded, so Germany has no values for 1955-1989.
- `IGO:n_memberships`: Historical states are not loaded, and before 1965 part of the data is imputed in the source.
- `IGO:n_observer`: Full members are not included; add IGO:n_full for the total (see IGO:n_memberships).
- `UNVOTE:abstain_share`: An abstention is a vote cast; it is distinct from not taking part (see the non-voting share).
- `UNVOTE:agree_brics`: Russia counts only from the code RUS, so before the Russian Federation the mean rests on three countries.
- `UNVOTE:agree_eu`: The group is fixed over time; Germany has no values in the DB before 1990 (raw file uses a different country code), so earlier means rest on France and Italy.
- `UNVOTE:agree_rus`: The Soviet Union has its own code (SUN) and is not used, so the series starts only with the Russian Federation.
- `UNVOTE:minority_share`: In the raw file 2026_02_06_ga_voting.csv (checked 29.11.2026) no resolution has fewer Yes than No votes, so the value equals the No share among Yes and No votes.
- `UNVOTE:n_votes`: Counts only recorded roll-call votes; the number varies strongly by year, so small values make the share indicators unstable.
- `UNVOTE:no_share`: Only recorded (roll-call) votes are covered; the No share says how often a government rejects, not how contested a topic is overall.
- `UNVOTE:yes_decolonize`: Subject terms are empty in the raw file for earlier years; the series starts in 1983.
- `UNVOTE:yes_disarmament`: Subject terms are empty in the raw file for earlier years; the series starts in 1983.
- `UNVOTE:yes_environment`: Values exist only for 2018-2020, 2023 and 2025; all other years have fewer than 3 matching resolutions (57 of 5,694 resolutions in the raw file match the theme).
- `UNVOTE:yes_human_rights`: Subject terms are empty in the raw file for earlier years; the series starts in 1983.
- `UNVOTE:yes_palestine`: Subject terms are empty in the raw file for earlier years; the series starts in 1983.
- `UNVOTE:yes_share`: Only recorded (roll-call) votes are included; most Assembly resolutions are adopted without a vote and are not covered.

## Nicht behobene known_issues der ganzen Quelle

- IGO: 122: IGO: membership counts were wrong until the reload of 2026-12 (CI-186) · 123: IGO: historical states are not loaded; Germany has no values 1955–1989 · 124: IGO: counts are lower bounds where membership is missing (-9); before 1965 partly imputed
