# Country Intelligence Layer

A PostgreSQL database that brings country-level data from **59 registered international sources** into one system: **5.3 million indicator values** and **11.1 million rows of relational data** (trade flows, diplomatic relations, conflicts, elections), about **16.4 million data points** in total. Built to answer questions about countries, not just show numbers.

> "Where is child mortality high?" · "Where does a country export its raw materials?" · "How has press freedom changed over the last decade?"

Started in Cochabamba, Bolivia, during a sabbatical in 2026. Analyses now use Germany as the reference point, compared with a Latin American selection: Colombia, Peru, Argentina, Bolivia and Mexico.

**Milestone DB v1.0 reached on 2 Dec 2026:** every known data error in the loaded values is either fixed or documented in the table `known_issues`, and all 17 mandatory checks of the readiness check pass (`sql/checks/2026-11-15_readiness_check.sql`).

*All figures in this README: exact counts from the live database on 2 Dec 2026 (`sql/checks/2026-11-14_readme_kennzahlen.sql`).*

---

## Direction (since November 2026, updated at v1.0)

The project runs on three tracks:

| Track | What | Role |
|---|---|---|
| **1 Database** | PostgreSQL with all sources, metadata and checks | The foundation, built to last. **v1.0 reached on 2 Dec 2026** after the clean-up (errors found and fixed or documented, standards set, indicators described and reviewed) |
| **2 Platform** | Dashboard, world map, country profiles, later a search layer ("ask the data") | The main goal, built continuously without a deadline |
| **3 Short projects** | One question, 5–10 hours, one presentable result | Results and learning on real data |

**After v1.0:** getting to know the data through relationships between concepts (pilot: democracy × prosperity, with Germany and the Latin American selection as the thread). Deliberately left for after v1.0: rebuilding the locked loaders (Nobel Prize, DASID, EPR), loading RSF directly from the publisher, the rest of the Fragile States Index series and an extension of the trade data.

---

## Conceptual Framework

The data is organized by the **Societal Intelligence Framework (SIF v2)**: 10 domains that cover a society from measurable structure to lived experience. Every indicator sits in a **4-level hierarchy**: `Domain → Category → Dimension → Indicator`.

| # | Domain | Indicators |
|---|--------|-----------:|
| 01 | Population & Demographics | 84 |
| 02 | Health & Survival | 121 |
| 03 | Education, Science & Innovation | 10 |
| 04 | Economy, Wealth & Labor | 145 |
| 05 | Infrastructure & Technology | 17 |
| 06 | Environment, Climate & Resources | 77 |
| 07 | Politics, Governance & Law | 124 |
| 08 | Culture, Society & Beliefs | 99 |
| 09 | History & Collective Memory | 10 |
| 10 | International Relations & Global Integration | 38 |
| | **Total** | **725** |

Domains 03, 05 and 09 are thin and need new sources. The full category/dimension breakdown is in `docs/SIF_DOMAIN_STRUCTURE.md`.

---

## Data Sources

Each source has one home domain, even when its data feeds several. This mirrors `docs/SOURCES_AVAILABLE.md`, which lists every source with its codes, values, coverage, status and loader. The mix of standard aggregators (World Bank, WHO, UNDP) **and** specialist sources that most portfolios don't touch (ATOP alliances, UN General Assembly voting, COLDAT colonial history, MARPOR party manifestos) is deliberate.

| # | Domain | Sources |
|---|--------|---------|
| 01 | Population & Demographics | UNHCR |
| 02 | Health & Survival | WHO, UNDP, FAOSTAT Food Balance Sheets (incl. Food Groups), Global Hunger Index |
| 03 | Education, Science & Innovation | Nobel Prize |
| 04 | Economy, Wealth & Labor | World Bank (WDI + WGI), WID.world, Penn World Table 11.0, ILOSTAT, UN Comtrade* |
| 05 | Infrastructure & Technology | U.S. EIA |
| 06 | Environment, Climate & Resources | OWID CO₂, FAOSTAT Land Use, Energy Institute, Ember, Open-Meteo ERA5, GBIF* |
| 07 | Politics, Governance & Law | V-Dem, Polity5, Freedom House, ACLED, UCDP*, UNODC, SIPRI, GI-TOC, Transparency International, Fragile States Index, RSF Press Freedom, WEF Global Gender Gap, MARPOR*, Comparative Constitutions Project*, Cline Center coups* |
| 08 | Culture, Society & Beliefs | World Values Survey, Hofstede, World Happiness Report, Pew Research, Edelman Trust Barometer, CAF World Giving Index, UNESCO (World Heritage + Intangible Heritage), Glottolog, IMDb, samayo/country-json* |
| 09 | History & Collective Memory | Maddison Project, Correlates of War, EPR Ethnic Power Relations*, COLDAT* |
| 10 | International Relations & Global Integration | UNGA voting, KOF Globalisation Index, ATOP, COW IGO membership, Henley Passport Index, DASID*, DDR* |
| – | Base data | RestCountries (country master data) |

*\* also or only as relational tables.*

Sources not yet loaded, by domain: `docs/SOURCES_CANDIDATES.md`.

---

## Architecture

The database has a core in the `public` schema and six schemas with relational tables. Everything hangs on the country key `iso_numeric` in `countries`.

```mermaid
flowchart TD
    countries["countries<br/>249 countries · key iso_numeric"]
    sources["sources<br/>59 sources · origin, licence"]
    meta["indicator_metadata<br/>725 codes · definition, unit, SIF level"]
    ind["indicators<br/>5,274,806 values<br/>country × code × source × period"]
    ki["known_issues<br/>85 documented data facts"]
    rel["18 relational tables<br/>6 schemas · 11,079,699 rows"]
    rtm["relational_table_metadata<br/>describes all 18, with source"]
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

*Arrow: builds on. Dashed: describes, without a foreign key.*

### Core tables (`public`)

| Table | Rows | Content |
|-------|-----:|---------|
| `countries` | 249 | ISO codes, coordinates, region. PK `iso_numeric` (ISO 3166-1) |
| `sources` | 59 | Publisher, licence, citation, loaded version, update frequency |
| `indicator_metadata` | 725 | One row per indicator: name, unit, SIF level, definition, direction, scale, data origin, key facts (format v3) |
| `indicators` | 5,274,806 | Values in long format (country × indicator × source × period), SDMX-inspired |
| `known_issues` | 85 | Data facts that were checked and documented (76 accepted, 9 fixed, none open) |
| `relational_table_metadata` | 18 | Source, grain, join keys and loader of every relational table |
| `indicator_coverage` | view | Countries, periods and values per indicator. Refresh after every load: `REFRESH MATERIALIZED VIEW indicator_coverage;` |
| `indicator_catalog` | 4,544 | Search list of WB/WHO indicators not yet loaded (snapshot May 2026). For loaded indicators use `indicator_metadata` |

### Relational schemas

| Schema | Tables | Rows | Content |
|--------|--------|-----:|---------|
| `trade` | `trade_products`, `trade_partners` | 9,443,845 | UN Comtrade, HS-4 product flows and bilateral partners, 2000–2025 (fully reloaded Nov 2026) |
| `international` | `diplomatic_relations`, `diplomatic_representation`, `colonial_history` | 1,598,700 | DASID, DDR, COLDAT |
| `politics` | 9 tables (UCDP conflicts, `conflict_context`, MARPOR elections and parties, constitutional events, coups) | 23,428 | UCDP, MARPOR, CCP, Cline Center |
| `history` | `ethnic_groups` | 10,763 | EPR ethnic power relations 1946–2023 |
| `biodiversity` | `species_occurrences` | 2,490 | GBIF (experimental) |
| `culture` | `country_facts`, `national_dishes` | 473 | Curated reference data |

### Indicator code convention

```
SOURCE:ORIGINAL_CODE
Examples: WB:NY.GDP.PCAP.CD · VDEM:v2x_polyarchy · UNDP:hdi · UNVOTE:agree_usa
```

Original source codes are always preserved, never invented.

---

## Metadata and the Secretary Agent

Each indicator is meant to carry a reviewed description, not just a name. An AI agent (the **"secretary"**, built on the Claude Agent SDK) reads source documentation and codebooks and **proposes** metadata with evidence for each claim. It never writes to the database.

```mermaid
flowchart LR
    loader["Loaders<br/>src/ci/loader"]
    db[("country_intelligence<br/>values, metadata,<br/>relational tables")]
    sec["Secretary agent<br/>read-only role<br/>ci_agent_readonly"]
    check["Automatic check<br/>rules, evidence"]
    review["review.py<br/>human approves<br/>yes / no / known issue"]
    apply["apply.py<br/>backup, one transaction,<br/>before/after control"]
    api["API (FastAPI)<br/>reads for the platform"]

    loader --> db
    db --> sec
    sec -.->|proposals| check
    check --> review
    review --> apply
    apply --> db
    db --> api
```

*Only two paths write to the database: the loaders and `apply.py`, started by a human after review.*

**Status (2 Dec 2026):** 702 of 704 active indicators are fully described and reviewed (725 codes in total, 21 of them no longer active). 42 sources are complete; the two open codes belong to the World Bank and SIPRI. Details: `src/ci/agent/README.md`.

---

## Known Limitations

Open work is tracked in a private backlog; checked data facts are documented in the table `known_issues`. v1.0 means every known error is fixed **or documented**, not that every source is complete. The most important limitations:

- Every value in `indicators` has a `source_id` (enforced with `NOT NULL` since 15 Nov 2026). Values from loaders with fuzzy country matching were quarantined or withdrawn on 24 Nov 2026; the reworked loaders use the central country mapping, the others stay locked until they are rebuilt after v1.0.
- Some series are documented rather than fixed, for example the World Bank governance indicators (state of May 2026), RSF press freedom (2013–2021 in the old scale), the Nobel Prize counts and the country codes in DASID. Each case is a row in `known_issues`.
- Historical states (e.g. GDR, USSR, Kosovo) are dropped for v1.0 and documented; they are to be loaded later as units of their own.
- Several loaders still expect raw files in old locations (`docs/RAW_INVENTUR_2026-11.md`). New and reworked loaders follow `docs/PIPELINE_STANDARD.md`.

---

## Tech Stack

- **PostgreSQL 18** (Homebrew, macOS on Apple Silicon)
- **Python 3.14**: data pipeline, agent, API
- **FastAPI**: REST API · **Streamlit**: indicator explorer (early stage)
- **Claude Agent SDK**: secretary agent
- **psycopg2 · pandas · requests · pygbif · openpyxl · pycountry**
- **DBeaver**, **VS Code**
- **Backup:** weekly `pg_dump` and raw data to Google Drive via `launchd` (`scripts/backup_drive.sh`)

---

## Project Structure

```
country-intelligence/
├── src/ci/                # Python package "ci"
│   ├── loader/            # Data loaders (wb/wdi.py: all active World Bank codes)
│   ├── agent/             # Secretary agent: secretary.py, review.py, apply.py, status.py
│   ├── api/               # FastAPI app and routes
│   └── gemeinsam/         # Shared code: DB connection (db.py), paths and raw-data lookup (pfade.py, quellen.csv)
│       └── laender/       # Country module: mapping, per-source lists, countries master file (README.md there)
├── tests/                 # Tests for the country module, paths and loaders
├── scripts/
│   ├── launchd/           # Schedule for the weekly backup
│   ├── backup_drive.sh    # Backup: pg_dump to ../country-intelligence-backups/ and Google Drive
│   ├── db_lesen.sh        # Read-only DB access for Claude Code (ci_agent_readonly)
│   ├── check_sources.py   # Checks the source lists against the database
│   ├── gen_sources_available.py  # Generates docs/SOURCES_AVAILABLE.md
│   ├── rohdaten_index.py  # Generates data/raw/INDEX.md and data/nach_thema/
│   └── rohdaten_umzug.py  # One-off: raw-data move of 29 Nov 2026 by list
├── sql/
│   ├── schema.sql         # Current schema (pg_dump --schema-only)
│   ├── checks/            # Recurring checks (readiness, source inventory, key figures)
│   ├── queries/           # Dated one-off checks (evidence)
│   └── migrations/        # Dated schema changes, each with before/after checks
├── docs/                  # SIF structure, source lists, pipeline standard, raw data inventory
├── data/                  # Not in git
│   ├── raw/<source>/<version>/   # Raw files, flat by source (index: data/raw/INDEX.md); _ungenutzt/ for unused
│   ├── reference/         # Evidence files for the secretary agent
│   ├── nach_thema/        # Topic view: links to data/raw/<source> (generated)
│   └── state/             # Loader state (Comtrade)
├── runs/                  # One folder per secretary-agent run (not in git)
├── reports/               # Evidence: key figures, checks, migrations/, readiness/ (not in git)
├── logs/                  # Run logs only (.log, not in git)
├── PROJECT_CONTEXT.md
└── README.md
```

---

## Setup

```bash
# 1. Clone & install
git clone https://github.com/Julian-Endres/country-intelligence
cd country-intelligence
python3 -m venv venv && source venv/bin/activate
pip install -r requirements.txt
pip install -e ".[dev]"   # installs the "ci" package (python3 -m ci.…)

# 2. Database (schema as of the last dump)
createdb country_intelligence
psql -d country_intelligence -X -v ON_ERROR_STOP=1 -f sql/schema.sql

# 3. Configure
cp .env.example .env  # DB credentials + API keys

# 4. Load base data (countries from the fixed master file; dry run first)
python3 -m ci.gemeinsam.laender.countries --schreiben
```

Backups live next to the repo in `../country-intelligence-backups/` (not in git). A full rebuild of the data from the repo alone is not yet possible: raw files are not in git, but the World Bank data now loads from the repo via `src/ci/loader/wb/wdi.py`. The working database is restored from backup.

---

## Status

- ✅ **DB v1.0 reached (2 Dec 2026):** readiness check with all 17 mandatory checks passing, 85 known issues documented, none open
- ✅ 59 sources, 725 indicators across all 10 SIF domains, ~16.4M data points (16,354,505 rows)
- ✅ Comtrade fully reloaded (Nov 2026): 2000–2023 with 165–180 reporting countries per year
- ✅ Metadata format v3 and review workflow; 702 of 704 active indicators described and reviewed
- ✅ All 18 relational tables described in `relational_table_metadata` and linked to their source
- ✅ Central country mapping; reworked loaders follow the pipeline standard
- ✅ Weekly automatic backup
- ✅ Three domains documented in depth (Population, Economy, Politics), Bolivia vs. South America
- ⏳ After v1.0: rebuild locked loaders, new loading routes for documented gaps, getting to know the data through relationships
- ⏳ Platform: API routes to blueprint level, dashboard, world map
