# Datenkarte – Country Intelligence

**Erzeugt** 11.12.2026 12:39 von `scripts/datenkarte.py` aus der DB, nie von Hand ändern · Fingerabdruck `28ddf98267191e40` · Abdeckung Stand 2026-12-11

Lesen bei Datenprüfung, Analyse und Zusammenhängen. Erst diese Übersicht, dann genau eine Domain-Datei in `docs/datenkarte/`. Zahlen aus der DB zum Zeitpunkt oben; vor einer Aussage den Stand abfragen.

## 1. Arbeitsablauf für eine Datenfrage
1. **Frage klären:** Welche Länder, welcher Zeitraum, Niveau oder Verlauf? Bezugspunkt DEU gegen ARG, BOL, COL, MEX, PER.
2. **Begriff → Code:** Thema in Abschnitt 6 oder Domain in Abschnitt 5, dann die Domain-Datei. Rolle `haupt` zuerst, die Quelle steht immer neben dem Code. Suche wortbasiert (Rezept 5), nie Teilstring („armut“ ⊂ „Blutarmut“).
3. **Abdeckung prüfen:** Spalte Fokus der Domain-Datei. Fehlt ein Land oder endet die Reihe früh: anderer Code derselben Rolle, sonst Lücke offen nennen.
4. **Lesehinweise und known_issues lesen** (unter der Tabelle der Domain-Datei). Sie sagen, was `time_period` bedeutet und was nicht vergleichbar ist.
5. **Abfrage** nach den Rezepten in Abschnitt 8, immer mit den Pflichtfiltern aus Abschnitt 3.
6. **Kontrollländer** BOL, DEU, USA, JPN, NGA gegen die Originaldatei oder eine zweite Quelle (Rezept 3). Abweichung = Befund.
7. **Leitplanken** (Abschnitt 7) vor jeder Aussage zu Zusammenhängen. Ergebnis nach `reports/analysen/JJJJ-MM-TT_thema.md` (E14).

## 2. Datenmodell
- **`indicators`** (Long-Format): `iso_numeric` (Text, 3 Stellen, z. B. `'032'`), `indicator_code` (`QUELLE:code`), `source_id`, `time_period` (**Text**), `value`, `obs_status`. 5.520.768 Werte, davon 5.475.850 an 732 aktiven Codes.
- **`indicator_metadata`**: Name, Einheit, `direction`, `scale_type`, `temporal_type`, `key_info`, Domain → Category → Dimension. Verknüpfung über `indicator_code`; Quelle über `source_id = sources.id`.
- **`countries`**: `iso_numeric`, `iso_code_3`, `iso_code_2`, `region`, `subregion`. Ländernamen nur von hier.
  Regionen für Gruppen: Africa (Eastern Africa, Middle Africa, Northern Africa, Southern Africa, Western Africa); Americas (Caribbean, Central America, North America, South America); Antarctic; Asia (Central Asia, Eastern Asia, South-Eastern Asia, Southern Asia, Western Asia); Europe (Central Europe, Eastern Europe, Northern Europe, Southeast Europe, Southern Europe, Western Europe); Oceania (Australia and New Zealand, Melanesia, Micronesia, Polynesia). Namensgruppen wie „die Stans“ stehen nicht in der DB.
- **`sources`** (59), **`known_issues`** (85, davon 77 nicht behoben, meist accepted), **`relational_table_metadata`** (Abschnitt 4), **`indicator_coverage`** (materialisierte Sicht: Länder, Jahre je Code).

## 3. Pflichtfilter und Fallen
- **Immer `status = 'active'`** (Join auf `indicator_metadata`): 16 `deprecated` Codes haben noch 44.918 Werte in `indicators`.
- **`time_period` ist Text:** 3.275 Werte ohne Jahreszahl (static). Nur mit `time_period ~ '^[0-9]+$'` nach `int` wandeln. Bei manchen Codes ist es das Ausgabejahr, nicht das Erhebungsjahr (Lesehinweise).
- **`obs_status`** bei aktiven Codes: A 5.305.808, I 87.350, E 76.526, X 4.891, B 903, F 366, U 6. Bedeutung je Quelle verschieden (FAO-, ILO-Flags; F = Prognose), Legende fehlt (CI-247). Für saubere Reihen `obs_status = 'A'` mitprüfen; Anteil je Code im Standard-Abzug.
- **Letzten Wert je Land** nehmen, nicht das global letzte Jahr (CI-95, Rezept 1).
- **`v_country_coverage` nicht nutzen** (zählt Werte statt Indikatoren, CI-166). Abdeckung aus `indicator_coverage` oder der Domain-Datei.
- **Länderschlüssel der Tabellen sind gemischt:** UCDP über `iso_code_3`, die meisten über `iso_numeric` (Abschnitt 4).
- **Werte und Tabellenzeilen getrennt zählen** (CI-233), sonst dominiert `trade`.
- **Suche wortbasiert, nie Teilstring**; „BIP pro Kopf“ trifft die KKP-Reihen nicht ohne Begriffsebene; `WHR:gdp_component` ist kein BIP.

## 4. Relationale Tabellen
Join-Wege aus `relational_table_metadata`, inhaltlich ungeprüft bis CI-97. Zeilen exakt gezählt.

| Tabelle | Quelle | Zeilen | Körnung | Join |
|---|---|---:|---|---|
| `biodiversity.species_occurrences` (experimental) | GBIF | 2.490 | Country-year-species (iso_numeric, year, scientific_name) | iso_numeric, year |
| `culture.country_facts` | SAMAYO | 239 | Country (iso_numeric) | iso_numeric |
| `culture.national_dishes` | SAMAYO | 234 | Country (iso_numeric) | iso_numeric |
| `history.ethnic_groups` | EPR | 10.763 | Ethnic group per country and period (gw_id, group_id, year_… | iso_numeric; years as range year_from to year_to |
| `international.colonial_history` | COLDAT | 161 | Colony-colonizer pair (colony_iso, colonizer) | colony_iso = countries.iso_numeric; no year column, period in col_sta… |
| `international.diplomatic_relations` | DASID | 1.165.894 | Directed country pair-year (source_iso, target_iso, year) | source_iso, target_iso = countries.iso_numeric, year |
| `international.diplomatic_representation` | DDR | 432.645 | Directed country pair-year (sending_iso, destination_iso, y… | sending_iso, destination_iso = countries.iso_numeric, year |
| `politics.conflict_context` | UCDP | 2.132 | Country-year (country_iso, year) | country_iso = countries.iso_code_3, year |
| `politics.conflicts_nonstate` | UCDP | 1.821 | Conflict-year (conflict_id, year); one location per row, th… | country_iso = countries.iso_code_3, year |
| `politics.conflicts_onesided` | UCDP | 1.408 | Actor-year of one-sided violence (conflict_id, year) | country_iso = countries.iso_code_3, year |
| `politics.conflicts_state` | UCDP | 2.799 | Conflict-year (conflict_id, year); one location per row, th… | country_iso = countries.iso_code_3, year |
| `politics.conflicts_state_actors` | UCDP | 3.528 | Actor per conflict-year (conflict_id, year, actor_name, act… | conflict_id, year = conflicts_state (no country column) |
| `politics.constitutional_events` | CCP | 4.124 | Constitutional event per country-year (iso_numeric, year, e… | iso_numeric, year |
| `politics.coups` | CLINE | 919 | Coup event per country-year and type (iso_numeric, year, co… | iso_numeric, year |
| `politics.marpor_elections` | MARPOR | 5.285 | Party per election (party_id, election_date) | iso_numeric, election_year; party_id = political_parties |
| `politics.political_parties` | MARPOR | 1.412 | Party (party_id) | iso_numeric; party_id = marpor_elections |
| `trade.trade_partners` | COMTRADE | 1.279.868 | Reporter-year-flow-partner (iso_numeric, year, flow_code, p… | iso_numeric, year; partner_iso = countries.iso_code_3 (not every part… |
| `trade.trade_products` | COMTRADE | 8.163.977 | Reporter-year-flow-product (iso_numeric, year, flow_code, h… | iso_numeric, year |

## 5. Domains
Fokus 6/6 = Werte für DEU und alle fünf Lateinamerika-Länder.

| Domain | Codes | Quellen (Codes) | Fokus 6/6 | mit Issues | Datei |
|---|---:|---|---:|---:|---|
| Culture, Society & Beliefs | 97 | EDELMAN 36, WVS 19, PEW_REL 8, WHR 7, +9 | 47 (48 %) | 1 | `docs/datenkarte/culture_society_und_beliefs.md` |
| Economy, Wealth & Labor | 144 | WB 79, WID 31, PWT 20, ILO 9, +3 | 126 (88 %) | 10 | `docs/datenkarte/economy_wealth_und_labor.md` |
| Education, Science & Innovation | 10 | UNDP 5, NOBEL 4, WEF_GGGI 1 | 3 (30 %) | 0 | `docs/datenkarte/education_science_und_innovation.md` |
| Environment, Climate & Resources | 64 | WB 21, FAO_LAND 13, OWID_CO2 10, WID 7, +5 | 55 (86 %) | 2 | `docs/datenkarte/environment_climate_und_resources.md` |
| Health & Survival | 149 | WB 56, WHO 49, FAO_FOOD_GRP 26, UNDP 12, +4 | 129 (87 %) | 6 | `docs/datenkarte/health_und_survival.md` |
| History & Collective Memory | 5 | MADDISON 2, COW 2, SAMAYO 1 | 4 (80 %) | 1 | `docs/datenkarte/history_und_collective_memory.md` |
| Infrastructure & Technology | 17 | WB 16, EIA 1 | 14 (82 %) | 1 | `docs/datenkarte/infrastructure_und_technology.md` |
| International Relations & Global Integration | 38 | UNVOTE 16, KOF 9, ATOP 6, HENLEY 4, +1 | 34 (89 %) | 0 | `docs/datenkarte/international_relations_und_global_integration.md` |
| Politics, Governance & Law | 124 | VDEM 59, GITOC 17, FSI 13, WB 9, +9 | 119 (96 %) | 8 | `docs/datenkarte/politics_governance_und_law.md` |
| Population & Demographics | 84 | WB 77, UNHCR 6, PWT 1 | 82 (98 %) | 0 | `docs/datenkarte/population_und_demographics.md` |

## 6. Themen (Pilot, Begriffsebene 03.12.)
Hauptcodes je Thema aus `reports/suche/pilot/`. Rollen sind Vorschläge, noch nicht abgenommen.

- **Wirtschaftlicher Aufstieg eines Landes** (*Grenze:* Die DB zeigt Verläufe, keine Ursachen: Das „Warum“ lässt sich daraus nicht belegen.)
  - BIP pro Kopf: `WB:NY.GDP.PCAP.PP.CD` 6/6, ≥2025
  - Lebenserwartung: `WB:SP.DYN.LE00.IN` 6/6, ≥2024
  - Kindersterblichkeit: `WHO:MDG_0000000007` 6/6, ≥2024
  - Bildung: `UNDP:eys` 6/6, ≥2023, `UNDP:mys` 6/6, ≥2023
  - Demokratie: `VDEM:v2x_polyarchy` 6/6, ≥2025
  - Ungleichheit: kein Hauptcode
- **Demokratie und Wohlstand** (*Grenze:* Zusammenhang ist keine Ursache, Wohlstand ist der verdeckte Dritte.)
  - Demokratie: `VDEM:v2x_polyarchy` 6/6, ≥2025
  - BIP pro Kopf: `WB:NY.GDP.PCAP.PP.CD` 6/6, ≥2025
  - Korruption: `TI:CPI` 6/6, ≥2025
  - `MADDISON:gdppc`
- **Gesundheit eines Landes im Vergleich** (*Grenze:* 28 WHO-Codes sind noch keinem Konzept zugeordnet.)
  - Lebenserwartung: `WB:SP.DYN.LE00.IN` 6/6, ≥2024
  - Kindersterblichkeit: `WHO:MDG_0000000007` 6/6, ≥2024

Weitere Themen und Lücken (Pilot, je eine Zeile):
- **Essgewohnheiten und Ernährung**: `FAO_FOOD_GRP:meat` (haupt), `FAO_FOOD_GRP:cereals` (haupt), `FAO_FOOD_GRP:rice` (haupt), `FAO_FOOD_GRP:wheat` (haupt). Reihen nur 2010–2024 (15 Jahre, 176–184 Länder je Jahr). Längere Vergleiche sind mit der geladenen FAO-Ausgabe nicht möglich.
- **Kriminalität und Sicherheit**: `UNODC:homicide_rate` (haupt), `UNODC:homicide_count` (haupt), `UNODC:prison_rate` (haupt), `UNODC:prison_occupancy` (variante). Trend nur für Morde und Haft (UNODC 1990–2024). GITOC-Bewertungen nur 2021–2025, Kriminalität ohne Tötung (Diebstahl, Betrug) fehlt.
- **Handel zwischen China und Afrika**: `WB:BX.KLT.DINV.CD.WD` (verwandt), `WB:DT.ODA.ODAT.GN.ZS` (verwandt), `trade.trade_partners` (haupt). Nur Warenhandel (2000–2025). Kredite und Direktinvestitionen nach Herkunftsland fehlen, ausländische Direktinvestitionen gibt es nur nach Empfängerland.
- **Seltene Erden**: `WB:NY.GDP.MINR.RT.ZS` (verwandt), `trade.trade_products` (haupt). Nur Handel mit den HS-Codes 2805 und 2846 (Zuordnung nicht aus der DB geprüft). Förderung, Reserven und Folgen für die Umgebung fehlen.
- **Gold und illegaler Bergbau**: `GITOC:criminal_markets` (verwandt), `GITOC:financial_crimes` (verwandt), `GITOC:aml` (verwandt), `WB:NY.GDP.MINR.RT.ZS` (verwandt). Produkt und Partner lassen sich nicht verbinden: `trade_products` hat keinen Partner, `trade_partners` kein Produkt. „Wohin geht das Gold“ ist nicht beantwortbar. Illegalität gibt es nur als GITOC-Bewertung 2021–2025.
- **Aufstrebende Industrien (Handelsmaß)**: `WB:NV.IND.TOTL.ZS` (verwandt), `trade.trade_products` (haupt). Nur Handel je HS4-Produkt, also ein Handelsmaß und kein Branchenmaß. Auswertung ist noch nicht ausprobiert.
- **Zentralasien und die Stans**: `VDEM:v2x_regime` (haupt), `POLITY5:polity2` (haupt), `VDEM:v2x_polyarchy` (haupt), `history.ethnic_groups` (haupt). Geschichte als Erzähltext fehlt. Kolonialdaten (`colonial_history`) haben 0 Zeilen für diese Länder. Vorhanden sind Regimedaten, ethnische Gruppen, Putsche und Verfassungsereignisse.
- **Cannabis-Konsum (Lücke)**: `GITOC:cannabis` (nicht_gleich), `WHO:drug_deaths` (verwandt). Konsumdaten fehlen in der DB. `GITOC:cannabis` bewertet die Größe des illegalen Marktes (2021–2025), nicht den Konsum.
- **Häfen und Hafenhandel (Lücke)**: `trade.trade_partners` (nicht_gleich). Keine Hafen- oder Schiffsdaten. Handel gibt es nur je Land und Partner.
- **Staatspleiten und Schuldenkrisen**. Zahlungsausfälle selbst stehen nicht in der DB; Schulden, Inflation und Leistungsbilanz zeigen nur das Umfeld.
- **Rohstoffreichtum und Armut (Ressourcenfluch)**. Zusammenhang ist keine Ursache; Rohstoffrenten messen Einnahmen, nicht Reserven.
- **Drogenökonomie und Kartelle**. GITOC misst Marktgröße und Einfluss als Experteneinschätzung, keine Mengen oder Umsätze.
- **Abbau der Demokratie**. Indizes beruhen auf Experteneinschätzungen (V-Dem, FH, RSF) und reagieren mit Verzögerung.
- **Fluchtursachen**. Die DB zählt Geflüchtete nach Herkunft, nicht ihre Gründe; Ursachen sind nur Zusammenhänge.
- **Alternde Gesellschaft**. Keine Bevölkerungsprognosen in der DB, nur Verläufe bis heute.
- **Stabile und zerfallende Staaten**. Fragilität ist ein zusammengesetzter Index (FSI); Teilindikatoren zeigen, woran es liegt.
- **Einfluss der Großmächte**. Abstimmungsnähe in der UN ist ein Hinweis auf Nähe, kein Beleg für Abhängigkeit; Handel nach Partner nur relational.
- **Lebensqualität im Vergleich**. Lebensqualität ist kein einzelner Wert; die Auswahl der Maße ist eine Setzung.
- **Gesellschaftlicher Zusammenhalt**. Umfragewerte (WVS, CAF) mit wenigen Wellen und unterschiedlicher Länderabdeckung.
- **Verteilung und Gerechtigkeit**. Gerechtigkeit ist eine Wertung; die DB zeigt nur Verteilung.

## 7. Leitplanken für Analysen
- **Skalenrichtung zuerst** (`direction` in der Domain-Datei). FH: 1 = am besten; POLITY5 −10 bis +10; RSF bis 2021 alte Skala (0 = am besten).
- **Wohlstand ist der verdeckte Dritte.** Zusammenhänge erst innerhalb von Wohlstandsgruppen prüfen (Rezept 4, `NTILE(5)`).
- **Land-Jahre sind nicht unabhängig.** 30 Jahre eines Landes sind kein 30-facher Beleg; Querschnitt je Jahr oder Mittel je Land.
- **Zusammenhang ist keine Ursache.** Die DB zeigt Verläufe, kein „Warum“.
- **Gleiche Zahl, zwei Wege:** WB übernimmt FAO-, UN- und SIPRI-Zahlen (z. B. Waldfläche, Kindersterblichkeit, Militärausgaben). Nicht doppelt zählen; Rolle `variante` im Pilot.
- **Länderspezifisch bleibt länderspezifisch:** Hinweise aus einem Land nicht verallgemeinern.

## 8. Rezepte (geprüft gegen die DB am 11.12.2026)
Alle nur lesend (`scripts/db_lesen.sh -f datei.sql` oder psql). Codes austauschen, Muster behalten.

**1. Letzter Wert je Land** (CI-95: nie das global letzte Jahr). `DISTINCT ON` behält je Land die erste Zeile der Sortierung.
```sql
SELECT DISTINCT ON (c.iso_code_3) c.iso_code_3, i.time_period, i.value, i.obs_status
  FROM indicators i
  JOIN countries c ON c.iso_numeric = i.iso_numeric
 WHERE i.indicator_code = 'WB:NY.GDP.PCAP.PP.CD'
   AND c.iso_code_3 IN ('DEU', 'ARG', 'BOL', 'COL', 'MEX', 'PER')
   AND i.time_period ~ '^[0-9]+$'
 ORDER BY c.iso_code_3, i.time_period::int DESC;
```
**2. Verlauf nebeneinander** (Long-Format zu Spalten). `FILTER` wählt je Spalte ein Land, `GROUP BY` ein Jahr je Zeile.
```sql
SELECT i.time_period::int AS jahr,
       round(max(i.value) FILTER (WHERE c.iso_code_3 = 'DEU')::numeric, 1) AS deu,
       round(max(i.value) FILTER (WHERE c.iso_code_3 = 'BOL')::numeric, 1) AS bol
  FROM indicators i
  JOIN countries c ON c.iso_numeric = i.iso_numeric
 WHERE i.indicator_code = 'WB:SP.DYN.LE00.IN'
   AND i.time_period ~ '^[0-9]+$' AND i.time_period::int >= 2015
 GROUP BY 1 ORDER BY 1;
```
**3. Metaanalyse: ein Konzept, zwei Quellen.** Zwei CTEs, Join über Land und Jahr, `corr` auf dem Logarithmus. Am 11.12.2026: WB-KKP gegen MADDISON 5.276 Land-Jahre, r = 0,965.
```sql
WITH wb AS (SELECT iso_numeric, time_period, value FROM indicators
             WHERE indicator_code = 'WB:NY.GDP.PCAP.PP.CD' AND time_period ~ '^[0-9]+$'),
     md AS (SELECT iso_numeric, time_period, value FROM indicators
             WHERE indicator_code = 'MADDISON:gdppc' AND time_period ~ '^[0-9]+$')
SELECT count(*) AS paare, round(corr(ln(wb.value), ln(md.value))::numeric, 3) AS korrelation_log
  FROM wb JOIN md USING (iso_numeric, time_period)
 WHERE wb.value > 0 AND md.value > 0;
```
**4. Zusammenhang in Wohlstandsgruppen.** `NTILE(5)` ist eine Fensterfunktion: teilt die Länder nach BIP in fünf gleich große Gruppen.
```sql
WITH demo AS (SELECT iso_numeric, value AS polyarchy FROM indicators
               WHERE indicator_code = 'VDEM:v2x_polyarchy' AND time_period = '2022'),
     wohl AS (SELECT iso_numeric, value AS bip_kkp FROM indicators
               WHERE indicator_code = 'WB:NY.GDP.PCAP.PP.CD' AND time_period = '2022'),
     gruppen AS (SELECT d.polyarchy, w.bip_kkp, NTILE(5) OVER (ORDER BY w.bip_kkp) AS fuenftel
                   FROM demo d JOIN wohl w USING (iso_numeric))
SELECT fuenftel, count(*) AS laender, round(avg(polyarchy)::numeric, 2) AS polyarchy_mittel
  FROM gruppen GROUP BY 1 ORDER BY 1;
```
**5. Codes zu einem Wort finden** (wortbasiert: `[[:<:]]` und `[[:>:]]` sind Wortgrenzen, kein Teilstring).
```sql
SELECT m.indicator_code, s.short_code AS quelle, m.name, m.direction
  FROM indicator_metadata m JOIN sources s ON s.id = m.source_id
 WHERE m.status = 'active'
   AND (m.name ~* '[[:<:]]poverty[[:>:]]'
        OR EXISTS (SELECT 1 FROM unnest(m.keywords) k WHERE k ~* '^armut$|[[:<:]]poverty[[:>:]]'))
 ORDER BY quelle, m.indicator_code;
```

## 9. Orte und Lücken
- **DB und Rohdaten nur auf dem Mac** (`data/raw/`, Pfade nur über `src/ci/gemeinsam/quellen.csv`). Server `koelschensa` trägt nur den Comtrade-Abholer (CI-190, CI-202).
- **Quellen** im Überblick: `docs/SOURCES_AVAILABLE.md`; Kandidaten `docs/SOURCES_CANDIDATES.md`; ungenutzte Rohdaten CI-136.
- **Standard-Abzug** je Code mit allen Feldern: `sql/queries/standard_abzug_indikatoren.sql` (Python: `ci.gemeinsam.abzug`).
- **Offen:** `obs_status`-Legende (CI-247), Keywords für Tabellen (CI-243), Begriffsebene in der DB (CI-26), Join-Wege der Tabellen ungeprüft (CI-97).
