# Project Context — Country Intelligence Layer

**Last updated:** 2026-12-02 (DB v1.0) · Structure and status. **All exact figures sit in one block, "Key figures", and come from `sql/checks/2026-11-14_readme_kennzahlen.sql`.** To refresh them, run that query; the rest of this file is kept free of counts so it does not go stale.

---

## Vision

A multi-dimensional database that brings country-level data from international sources into one PostgreSQL system. Long-term goal: an interactive, map-centric platform that gives a comprehensive, intuitive view of any country — economy, geography, culture, institutions, environment, history, and lived experience.

The project is not a dashboard that shows numbers. It is a system that answers questions.

> "Where is child mortality high?" · "Which regions are the poorest?" · "Where does a country export its raw materials?" · "How has press freedom changed over the last decade?"

The project started in Bolivia, during a sabbatical. Analyses now use Germany as the reference point, compared with a Latin American selection: Colombia, Peru, Argentina, Bolivia and Mexico.

**Portfolio positioning:** end-to-end data pipeline thinking, database architecture, data quality work with evidence, international analytical perspective. Target sector: NGOs, international organizations.

---

## Direction (10 Nov 2026, DB v1.0 reached 2 Dec 2026)

| Track | What | Role | Rhythm |
|---|---|---|---|
| **1 Database** | PostgreSQL with all sources, metadata, checks | Foundation for everything, built to last | permanent; **v1.0 reached 2 Dec 2026** |
| **2 Platform** | Dashboard, world map, country profiles; API routes underneath; later a search layer ("ask the data") | Main goal, visible layer | continuous, no sprint deadline |
| **3 Short projects** | One question, 5–10 hours, one presentable result | Results, portfolio, learning on real data | each closed on its own |

**Clean-up until v1.0 (Nov 2026):** create structure, uncover errors, set standards (backlog, database audit, secretary agent, source lists, pipeline standard). The agents do the routine work.

**Dependencies:** short projects need clean data (priority-1 errors first). The platform builds on the same data and takes finished short-project results as building blocks.

**Milestone "DB v1.0" (deadline 1 Dec 2026, reached 2 Dec 2026):** every known error is fixed or documented in `known_issues`, measured by the readiness check (`sql/checks/2026-11-15_readiness_check.sql`, six checkpoints: load errors, country mapping, structure, metadata, documented limits, backup). New findings join v1.0 only if they are data errors in values already loaded. The taxonomy (domain → category → dimension) is not part of v1.0. **The database is authoritative; Notion follows.** On 2 Dec 2026 all 17 mandatory checks of the readiness check (version 6) passed and the backlog held no open item for the milestone. A green check does not mean the data are complete: several gaps are documented in `known_issues` instead of fixed.

**After v1.0:** getting to know the data through relationships between concepts (pilot: democracy × prosperity, with Germany and the Latin American selection as the thread), combined with preparation for an SQL certification. Small topics run alongside as a buffer. Deliberately left for after v1.0: rebuilding the locked loaders (Nobel Prize, DASID, EPR), loading RSF directly from the publisher, the rest of the Fragile States Index series and an extension of the trade data.

This replaces the July plan ("Sprint 2: visualization layer" and the v1.0 definition of done). Domain write-ups for the Notion encyclopedia are no longer a goal of their own; knowledge now grows in source guides (written by the secretary) and short projects.

---

## Where Things Live (one place per truth)

| What | Where |
|---|---|
| Data and metadata | The database |
| Open work | Notion backlog (private). **This file keeps no list of open items.** |
| Checked and accepted data facts | Table `known_issues` |
| Decisions, dated | `docs/ENTSCHEIDUNGEN.md` (German) |
| Working rules | `CLAUDE.md` (short, loaded by Claude Code at every start), details in `docs/ARBEITSREGELN.md` (German) |
| Commands, checked against the code | `docs/BEFEHLE.md` (German) |
| Loader rules | `docs/PIPELINE_STANDARD.md` |
| Sources loaded / not loaded | `docs/SOURCES_AVAILABLE.md` / `docs/SOURCES_CANDIDATES.md` |
| Raw files and which loader reads them | `docs/RAW_INVENTUR_2026-11.md` |
| Secretary agent | `src/ci/agent/README.md` |
| Readiness check results | `reports/readiness/` (not in git) |
| Archive of earlier chat notes | `kontext/` (local only, not in git) |

---

## Key figures

**As of 2 Dec 2026 (DB v1.0)**, exact counts from the live database (`sql/checks/2026-11-14_readme_kennzahlen.sql`, output `reports/2026-12-02_kennzahlen.txt`; readiness check `reports/readiness/stand_20261202_2056.txt`). PostgreSQL 18.6.

| Figure | Value |
|---|---:|
| Values in `indicators` | 5,274,806 |
| Values without `source_id` | 0 |
| Rows in relational tables (18 tables, 6 schemas) | 11,079,699 |
| of which `trade` | 9,443,845 |
| **Rows in total** (values + relational) | **16,354,505** |
| Countries (`countries`) | 249 |
| Sources (`sources`) / with values in `indicators` | 59 / 48 |
| Indicator codes / active / with data | 725 / 704 / 720 |
| Codes with description / fully reviewed | 704 / 702 |
| `known_issues` (accepted / fixed / open) | 85 (76 / 9 / 0) |
| Relational tables described in `relational_table_metadata` | 18 of 18 |

Rows per schema: `trade` 9,443,845, `international` 1,598,700, `politics` 23,428, `history` 10,763, `biodiversity` 2,490, `culture` 473.

Fully reviewed sources (42): ACLED, ATOP, CAF_WGI, EDELMAN, EI, EIA, EMBER, FAO_FOOD, FAO_FOOD_GRP, FAO_LAND, FH, FSI, GHI, GITOC, GLOTTOLOG, HENLEY, HOFSTEDE, IGO, ILO, IMDB, KOF, MADDISON, NOBEL, OPENMETEO, OWID_CO2, PEW_REL, POLITY5, PWT, RSF, TI, UCDP, UNDP, UNESCO_ICH, UNESCO_WHC, UNHCR, UNODC, UNVOTE, VDEM, WEF_GGGI, WHO, WHR, WID; partly (codes reviewed / all codes, including codes no longer active): COW 2/4, SAMAYO 4/5, WB 251/253, WVS 19/21. Active codes not yet reviewed: 2 (one World Bank, one SIPRI).

Indicators per domain: Culture, Society & Beliefs 99; Economy, Wealth & Labor 145; Education, Science & Innovation 10; Environment, Climate & Resources 77; Health & Survival 121; History & Collective Memory 10; Infrastructure & Technology 17; International Relations & Global Integration 38; Politics, Governance & Law 124; Population & Demographics 84.

---

## Conceptual Framework: SIF v2

**v2 restructure (June 2026):** split out *Education, Science & Innovation* and *Infrastructure & Technology* as their own domains, dissolved *Communication & Media* (press freedom → Politics, digital access → Infrastructure), merged *Culture & Identity* + *Social Fabric & Daily Life* into *Culture, Society & Beliefs*.

| # | Domain | Note |
|---|--------|------|
| 01 | Population & Demographics | Encyclopedia write-up (July 2026) |
| 02 | Health & Survival | |
| 03 | Education, Science & Innovation | Thin; candidates UNESCO UIS, OECD PISA, WIPO |
| 04 | Economy, Wealth & Labor | Encyclopedia write-up (5/7 categories + composite scores) |
| 05 | Infrastructure & Technology | Thin; candidates ITU, IRENA, ITF |
| 06 | Environment, Climate & Resources | |
| 07 | Politics, Governance & Law | Encyclopedia write-up (4/4 categories) |
| 08 | Culture, Society & Beliefs | |
| 09 | History & Collective Memory | Thin; strong niche sources (Maddison, COLDAT, COW) |
| 10 | International Relations & Global Integration | Unique sources (UNGA voting, ATOP, KOF) |

Indicators per domain: see "Key figures".

### Data hierarchy (4 levels)

```
Domain        → e.g. Politics, Governance & Law
  Category    → e.g. Security & Conflict
    Dimension → e.g. Armed Conflict
      Indicator → e.g. UCDP:battle_deaths
```

Always "Dimension", never "sub-category". The `category` field in `indicator_metadata` is the SIF level, not the source's own category. Full breakdown: `docs/SIF_DOMAIN_STRUCTURE.md` (last updated July 2026).

---

## Architecture

### Environment

- **Machine:** MacBook (Apple Silicon, macOS) since 25 Oct 2026; before that Windows 11 + WSL2
- **Database:** PostgreSQL 18.6 (Homebrew), database `country_intelligence`
- **Python:** 3.14, `venv/` in the project root
- **Tools:** DBeaver, VS Code, `psql`
- **Credentials:** only in `.env` (not in git)
- **Backup:** `scripts/backup_drive.sh`, run by `launchd` every Sunday at 20:00 (`scripts/launchd/de.julian.ci-backup.plist`): `pg_dump` to Google Drive; raw data are backed up separately
- **Claude Code** is the working tool from late Nov 2026 (rules in `CLAUDE.md`); before that, Claude worked through claude.ai with a connection to the Mac
- **Home server:** a Proxmox host with an Ubuntu development VM exists. It joins the project only after the move to Claude Code; until then the Mac and its database are the working place

### Dependencies

```mermaid
flowchart TD
    countries["countries<br/>key iso_numeric"]
    sources["sources"]
    meta["indicator_metadata"]
    ind["indicators"]
    ki["known_issues"]
    rel["relational tables<br/>6 schemas"]
    rtm["relational_table_metadata"]
    cov["indicator_coverage<br/>materialized view"]

    countries --> ind
    meta --> ind
    sources --> meta
    sources --> ind
    sources --> ki
    meta --> ki
    countries --> rel
    rtm -.-> rel
    ind --> cov
```

*Arrow: builds on. Dashed: describes, without a foreign key. An error in `countries` or `sources` affects everything below it. The relational tables hang on `countries`; their source is recorded in `relational_table_metadata.source_id` (since 30 Nov 2026).*

### Core tables (`public`)

| Table | Content |
|-------|---------|
| `countries` | ISO codes, coordinates, region. PK `iso_numeric` |
| `sources` | Publisher, licence, citation, documentation URL, loaded version and date, update frequency, access method |
| `indicator_metadata` | See "Metadata format v3" below |
| `indicators` | Long format: `iso_numeric`, `indicator_code`, `source_id` (**NOT NULL since 15 Nov 2026**), `time_period`, value, `obs_status` |
| `known_issues` | Checked data facts, tied to a source or code (decision `accepted`, `wont_fix`, `fixed` or `to_fix`; none `to_fix` at v1.0) |
| `relational_table_metadata` | Source, grain, join keys, loader, review date of the relational tables (all 18 since 30 Nov 2026) |
| `indicator_coverage` | Materialized view: countries, periods, values per code. **Refresh after every load** |
| `v_all_metadata`, `v_country_coverage` | Helper views |
| `indicator_catalog` | Search list of WB/WHO indicators **not yet loaded** (snapshot May 2026). Not for names, units or descriptions of loaded indicators |

The relational tables hang on `countries`; their source is recorded in `relational_table_metadata`, not as a foreign key in the tables themselves.

### Relational schemas

| Schema | Tables | Sources |
|--------|--------|---------|
| `trade` | `trade_products`, `trade_partners` | UN Comtrade, HS-4, 2000–2025, reloaded Nov 2026 with loader v2 |
| `international` | `diplomatic_relations`, `diplomatic_representation`, `colonial_history` | DASID, DDR, COLDAT |
| `politics` | `conflicts_state`, `conflicts_state_actors`, `conflicts_nonstate`, `conflicts_onesided`, `conflict_context`, `marpor_elections`, `political_parties`, `constitutional_events`, `coups` | UCDP, MARPOR, CCP, Cline Center |
| `history` | `ethnic_groups` | EPR |
| `biodiversity` | `species_occurrences` | GBIF (experimental) |
| `culture` | `country_facts`, `national_dishes` | Curated reference data |

Rule: a schema is named after the topic of its data. Open question: COLDAT sits in `international` although it belongs to the History domain.

### Metadata format v3 (`indicator_metadata`)

Introduced 9–10 Nov 2026 via `sql/migrations/`. The column comments in the database hold the rules; the secretary agent reads them.

| Group | Columns |
|---|---|
| Identity | `indicator_code`, `name`, `source_id`, `domain`, `category`, `dimension`, `loader_script`, `status`, `added_at` |
| Meaning | `description` (exactly one sentence, max. 200 characters, high value = "more of it"), `key_info` (1–5 points), `producer_definition`, `value_labels`, `unit` (only real units) |
| Interpretation | `direction`, `scale_type`, `scale_min`, `scale_max`, `data_origin`, `temporal_type`, `is_lead_indicator`, `keywords`, `reference` |
| Review | `metadata_reviewed_at` (set only by `apply.py`) |

Progress (described / fully reviewed codes, per source): see "Key figures". Since 24 Nov 2026 the secretary also writes a short **box** (Was · Wer · Umfang · Art der Werte · Nutzung · Vorsicht) for each dataset page in Notion.

### Indicator code convention

```
SOURCE:ORIGINAL_CODE
Examples: WB:NY.GDP.PCAP.CD · VDEM:v2x_polyarchy · UNDP:hdi · UNVOTE:agree_usa · UCDP:battle_deaths
```

`SOURCE` is the `short_code` of the dataset, i.e. its **originator** (since 24 Nov 2026). If a dataset is obtained through an aggregator (OWID, QoG), that route is recorded in `loader_script` and `reference`, not in the prefix. **Never invent codes**: the part after the colon is always the original source code.

### Design principles

These are the rules. Older loaders do not all follow them yet; they are brought in line when they are touched.


- `time_period` as TEXT: `"2023"`, `"2023-01"`, `"static"` (rule for `static` fixed 14 Nov 2026)
- `source_id` in the UNIQUE key allows parallel storage from several sources. NULL in a unique key breaks the rule, so every value needs a source.
- `obs_status`: A=actual, E=estimated, P=provisional, F=forecast
- Loaders are re-runnable and use `ON CONFLICT DO UPDATE`; `DO NOTHING` silently keeps stale values
- Errors are reported loudly, never swallowed; an empty result is a finding, not a success
- Every schema change is a dated file in `sql/migrations/` with counts before and after
- Metadata is created together with the data, never afterwards
- New formats and columns are piloted on a few real cases before they become standard
- **Country mapping only by exact match or an explicit list per source** (with valid-from/to years); no fuzzy or substring matching; an unknown name or code stops the run (P9)
- **The dry run with an old-versus-new comparison is the acceptance test** of a reworked loader: all old values equal, every difference is a finding
- Historical states (e.g. GDR, USSR) are dropped for v1.0 and documented; they are to be loaded later as units of their own

---

## Who Writes, Who Reads

```mermaid
flowchart LR
    loader["Loaders<br/>src/ci/loader"]
    db[("country_intelligence")]
    sec["Secretary agent<br/>role ci_agent_readonly"]
    check["Automatic check<br/>check.py"]
    review["review.py<br/>Julian: j / n / k"]
    apply["apply.py<br/>only writing script"]
    api["API (FastAPI)"]

    loader --> db
    db --> sec
    sec -.->|proposals| check
    check --> review
    review --> apply
    apply --> db
    db --> api
```

Only two paths write to the database: **the loaders** and **`apply.py`**, which Julian starts after `review.py`. The secretary and the API only read.

### Secretary agent (`src/ci/agent/`)

Runs on the Claude Agent SDK with Sonnet as the default model. Reads the database as `ci_agent_readonly`, downloads and reads codebooks, and writes proposals with evidence into a run folder (`runs/`, not in git).

| Step | Who | Command | Result |
|---|---|---|---|
| 1 Run | Agent | `secretary.py "task" --thema x` or `batch.py` | Proposals, self-check |
| 2 Automatic check | Script, no AI | automatic (`check.py <run>`) | ✅ / ⚠️ / ❌ per proposal |
| 3 Review | Julian | `review.py <run>` | yes / no / known issue, saved in `review.json` |
| 4 Transfer | Julian | `apply.py <run>` | Backup, one transaction, exactly one row per UPDATE, before/after control, undo SQL |

Further tools: `status.py` (overview and next command per run), `beschreibung.py` (rewrite only the descriptions of a run). Besides metadata, the secretary writes **source guides** (12 sections) and the **box** for each dataset page in Notion. Several runs can be chained in a series script (`scripts/serie_<date>.sh`, template in `src/ci/agent/README.md`), never two in parallel. Commands: `docs/BEFEHLE.md`.

---

## Pipeline

- Loaders live in `src/ci/loader/`, flat by source. The table `countries` is built from the fixed master file `src/ci/gemeinsam/laender/stamm/countries.csv` (`python3 -m ci.gemeinsam.laender.countries`).
- New and reworked loaders follow `docs/PIPELINE_STANDARD.md`: duties P1–P19, a migration pattern, and the ILO loader as the first worked case.
- The shared module `src/ci/gemeinsam/` holds the **central country mapping** (`laender/zuordnung.py`, one list per source, rules in `laender/README.md`, tests in `tests/laender/`). GHI, Polity5 and Hofstede use it since 29 Nov 2026. Loaders that matched country names fuzzily, by substring or through a package were **locked** on 24 Nov 2026 (CI-172) and stop with a message until they are moved to the module. Seven reworked loaders (Freedom House, Henley, TI, WHR, GITOC, FSI, KOF) have been run live (value counts changed between 28 Nov and 2 Dec 2026). The loaders still locked are rebuilt after v1.0.
- **Two kinds of loaders:** reworked loaders do a dry run by default and write only with `--schreiben`; older loaders without options write immediately. Details in `docs/BEFEHLE.md`.
- Raw data live flat by source in `data/raw/<source>/<version>/` (since 29 Nov 2026; index `data/raw/INDEX.md`, generated from `src/ci/gemeinsam/quellen.csv`). Loaders ask for the path by source key (`pfade.rohdatei`). Unused files: `data/raw/_ungenutzt/`; evidence for the secretary: `data/reference/`. Old → new paths: `src/ci/gemeinsam/rohdaten_umzug.csv`. Backups: `../country-intelligence-backups/`.

**Reproducibility:** a from-scratch rebuild is not yet possible from the repo alone, because raw files are not in git. The full schema including the relational tables is in `sql/schema.sql`, and the World Bank data loads from the repo via `src/ci/loader/wb/wdi.py`. The working database is restored from the weekly backup.

---

## API Layer (FastAPI)

```
GET /api/country/{iso}                          → Country overview + top KPIs
GET /api/country/{iso}/demography               → Domain overview (category cards)
GET /api/country/{iso}/demography/{category}    → Category detail + time series
GET /api/country/{iso}/demography/pyramid       → Age pyramid
GET /api/country/{iso}/timeseries/{indicator}   → Generic time series
GET /api/country/{iso}/governance               → Flat, filters on old domain names
GET /api/country/{iso}/economy                  → Flat, filters on old domain names
```

Navigation concept: Country overview (map + top KPIs) → Domain overview (category cards) → Category detail (all indicators + time series). Demography is built on this blueprint. Governance and Economy still filter on pre-v2 domain names and need to be updated before the platform uses them.
