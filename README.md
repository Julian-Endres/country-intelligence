# Country Intelligence

![Database](https://img.shields.io/badge/database-v1.0-2ea44f) ![Next](https://img.shields.io/badge/next-v1.5%20·%2030%20Dec%202026-orange) ![Sources](https://img.shields.io/badge/sources-60-blue) ![Data points](https://img.shields.io/badge/data%20points-16.6M-blue) ![PostgreSQL](https://img.shields.io/badge/PostgreSQL-18-336791)

**One place to compare countries, with honest notes on every number.**

Country Intelligence brings together data on the world's countries from **60 international sources** (World Bank, WHO, the UN, research projects on democracy, conflict and trade, and many more) and makes them comparable. In total it holds about **16.6 million data points**: 5.6 million values such as life expectancy or GDP per person, and 11.1 million records on how countries relate to each other, such as trade flows, diplomatic ties, UN votes and armed conflicts.

The goal is to answer questions about countries, not just to show numbers:

> "Where is child mortality high?" · "Where does a country export its raw materials?" · "How has press freedom changed over the last decade?" · "Is Peru moving closer to China economically and to the US politically?"

The project started in Cochabamba, Bolivia, during a sabbatical in 2026. Analyses use **Germany as the reference point**, compared with a Latin American selection: **Colombia, Peru, Argentina, Bolivia and Mexico**.

*Figures: exact counts from the database on 12 Dec 2026.*

> ### 🚧 Now building: **Database 1.5** and **Search Beta** · due 30 Dec 2026
>
> | | Release | Focus | Status |
> |---|---|---|---|
> | ✅ | **v1.0** · 2 Dec 2026 | Every known data error fixed or documented | released |
> | 🔨 | **v1.5** · 30 Dec 2026 | Stricter readiness check (v7), silent errors fixed or flagged, metadata gaps closed, backup and tag `db-v1.5` | in progress |
> | 🔨 | **Search Beta** · 30 Dec 2026 | Ask in everyday language, with its own readiness check and a frozen test set | in progress |
> | 🔜 | **Gold** · January 2027 | First official analysis page, after the Peru draft | planned |
> | 🔜 | **Platform** | World map and country profiles | later |

---

## Why this is different

Every number here is public somewhere. What takes days is putting them together: each source uses its own country codes, formats and definitions, and each has traps that you usually only notice after a mistake (for example, re-exports in trade data or a change of scale in an index). Country Intelligence does that work once and **writes down what it found**.

- **Many fields side by side.** Economy and health next to democracy, conflict, UN voting, alliances, colonial history and trade partners, on one common country-year grid.
- **Checked, not just collected.** Every value is linked to its source. When a source has a known weakness, it is recorded as a "known issue" (85 so far), so an analysis can say where a number misleads.
- **Original definitions kept.** Every indicator keeps the code and definition of the organisation that publishes it, so any value can be traced back.

**An example of what checking means.** Bolivia's trade figures looked incomplete, and a plausible explanation was at hand: Bolivia reports late to the UN trade database. Before accepting it, the same check was run on Japan, a country known to report completely. Japan had missing data too, so the problem was not Bolivia but an error in loading the data. The loader was fixed, and comparing against such control countries is now part of every check.

Another case: in a widely used dataset on cultural values (Hofstede), countries had been matched by a loose rule instead of an exact list, which put Denmark's values on Germany, among others. Checked one by one, 71 of 293 values sat on the wrong country and 78 had no basis at all. Since then countries are matched only by exact lists per source, and an unknown name stops the load.

---

## What's inside

The data is organised into 10 areas of life, from measurable structure to lived experience:

| Area | Indicators | Examples of sources |
|---|---:|---|
| Population & Demographics | 84 | UN Refugee Agency (UNHCR) |
| Health & Survival | 149 | WHO, UNDP, FAO food balance sheets, Global Hunger Index |
| Education, Science & Innovation | 10 | Nobel Prize |
| Economy, Wealth & Labor | 145 | World Bank, World Inequality Database, Penn World Table, ILO, UN Comtrade |
| Infrastructure & Technology | 17 | U.S. Energy Information Administration |
| Environment, Climate & Resources | 77 | Our World in Data (CO₂), Energy Institute, Ember, FAO land use |
| Politics, Governance & Law | 124 | V-Dem, Freedom House, ACLED, Uppsala Conflict Data Program, Transparency International |
| Culture, Society & Beliefs | 99 | World Values Survey, World Happiness Report, Pew Research, UNESCO World Heritage |
| History & Collective Memory | 10 | Maddison Project, Correlates of War, colonial history (COLDAT) |
| International Relations | 42 | UN General Assembly votes, KOF Globalisation Index, alliances (ATOP), passport index |
| **Total** | **757** | |

Education, infrastructure and history are still thin and need more sources. The full list of sources: `docs/SOURCES_AVAILABLE.md`.

---

## What comes out of it

- **Analysis pages** in the style of a newspaper data story: the headline is the finding, every comparison is against the world and the region, and every page says where the data are weak. The first one, on Peru, is in draft. The first official topic will be **gold**.
- **Search in everyday language** (in progress, German and English): a question like "Wie korrupt ist Peru?" should lead to the right indicators without knowing any technical codes.
- **A platform** with a world map and country profiles is the long-term goal.

---

## How the pieces fit together

```mermaid
flowchart LR
    src["60+ international sources"] --> col["Nightly collectors<br/>trade · releases · research"]
    cod["Codex<br/>source research"] -.->|candidate briefs| rev
    col -->|raw files only| rev{"Human check<br/>licence · schema · scope"}
    rev -->|approved| load["Loaders with checks"]
    load --> db[("PostgreSQL<br/>values + metadata<br/>+ known issues")]
    db --> srch["Search in<br/>everyday language"]
    db --> pages["Analysis pages<br/>Peru · gold"]
    db --> plat["Platform<br/>map + profiles (later)"]
```

---

## Always on: automated data collection

A home server runs **three collectors every night**, so the raw data keeps growing without manual work. They only fetch and store raw files with a record of URL, size and checksum; nothing enters the database until it has been checked and approved.

| Collector | Runs | What it fetches | Status (13 Dec 2026) |
|---|---|---|---|
| **Trade** (UN Comtrade) | daily 04:30 | Bilateral trade flows, all reporting countries, up to 490 calls a day | running since 3 Dec; 2,536 calls still open (2,772 the day before), 0 errors |
| **Releases** (file sources) | daily 05:30 | New editions of sources such as World Bank WDI and WGI, country classifications, WorldRiskIndex, GHSL; education sources added on 12 Dec | 6 sources fetched by 12 Dec; on 13 Dec the three education and innovation sources (UIS, GII, HLO) were fetched for the first time |
| **Research** (OpenAlex) | daily 06:30 | Scientific output per country, year, field and partner country, up to 8,000 calls a day | first scheduled run succeeded on 13 Dec, 0 errors, 8,250 calls still open |

**A second AI does source research.** Alongside Claude, OpenAI's Codex runs on a schedule (weekdays, hourly from 06:00 to 20:00, released for production on 13 Dec 2026, first run on 14 Dec). It reads the source register and writes briefs for candidate sources that are not loaded yet; 52 briefs exist so far. Guard rails: it writes only to its own status, usage and report folders, each run times out after 4 hours, a job gets at most 3 model starts per day, and a blockage triggers a notification. Isolation was checked on 25 paths. A person decides what becomes a source.

Every morning the Mac checks each collector and raises an alarm when a run fails or stalls. The pipeline is built so that collecting and loading stay separate steps: a person decides on licence, schema and scope before anything is loaded.

---

## Status (December 2026)

- ✅ **Milestone "database v1.0" reached on 2 Dec 2026:** every known data error is either fixed or documented.
- ✅ Every active indicator has a plain-English description, almost all of them reviewed by a person.
- ✅ The search structure is in the database (11 Dec 2026).
- ✅ A home server collects new trade data and new releases of sources every day.
- ⏳ First analysis pages: Peru (draft), gold (next).

### Plan until 30 Dec 2026

Two goals, each with its own measurable check, both due on **30 Dec 2026**:

- **Database 1.5:** a stricter readiness check (version 7) passes, every error that could silently distort an analysis is fixed or documented as a known issue with a warning, the metadata gaps are closed, and the state is backed up and tagged `db-v1.5`.
- **Search beta:** the everyday-language search gets its own readiness check against a frozen test set. The aim is "nothing gets worse" and "no unchecked statement is shown", not a high hit rate.

```mermaid
gantt
    dateFormat YYYY-MM-DD
    axisFormat %d.%m.
    section Database
    v1.0 reached        :done, 2026-12-02, 1d
    v1.5 work           :active, 2026-12-14, 2026-12-30
    section Search
    Beta work           :active, 2026-12-14, 2026-12-30
    section Next
    Gold analysis page  :2027-01-04, 14d
```

Not part of this plan: new sources, rebuilding the locked loaders, the platform and the API. Those come after the turn of the year.

## Limitations

- Some sources end early or cover few countries; this is documented per indicator, not hidden.
- Historical states (East Germany, the Soviet Union) and Kosovo are not yet included as separate units.
- The project is maintained by one person, so data are as current as the last update.
- A correlation between two indicators is not a cause. Prosperity, for example, often explains both.

---

## For developers

PostgreSQL database with a Python pipeline, an AI agent that proposes metadata for human review, and a FastAPI layer. Architecture, tables, rules, code structure and setup: **[`PROJECT_CONTEXT.md`](PROJECT_CONTEXT.md)**.

Working rules for AI assistants are in `CLAUDE.md` (short, loaded automatically); decisions are dated in `docs/ENTSCHEIDUNGEN.md`, with a generated summary in `docs/KONTEXT_KURZ.md`. Only what is committed counts as valid. These working documents are in German.
