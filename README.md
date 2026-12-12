# Country Intelligence

**One place to compare countries, with honest notes on every number.**

Country Intelligence brings together data on the world's countries from **60 international sources** (World Bank, WHO, the UN, research projects on democracy, conflict and trade, and many more) and makes them comparable. In total it holds about **16.6 million data points**: 5.6 million values such as life expectancy or GDP per person, and 11.1 million records on how countries relate to each other, such as trade flows, diplomatic ties, UN votes and armed conflicts.

The goal is to answer questions about countries, not just to show numbers:

> "Where is child mortality high?" · "Where does a country export its raw materials?" · "How has press freedom changed over the last decade?" · "Is Peru moving closer to China economically and to the US politically?"

The project started in Cochabamba, Bolivia, during a sabbatical in 2026. Analyses use **Germany as the reference point**, compared with a Latin American selection: **Colombia, Peru, Argentina, Bolivia and Mexico**.

*Figures: exact counts from the database on 12 Dec 2026.*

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

## Status (December 2026)

- ✅ **Milestone "database v1.0" reached on 2 Dec 2026:** every known data error is either fixed or documented.
- ✅ Every active indicator has a plain-English description, almost all of them reviewed by a person.
- ✅ The search structure is in the database (11 Dec 2026).
- ✅ A home server collects new trade data and new releases of sources every day.
- ⏳ First analysis pages: Peru (draft), gold (next).

## Limitations

- Some sources end early or cover few countries; this is documented per indicator, not hidden.
- Historical states (East Germany, the Soviet Union) and Kosovo are not yet included as separate units.
- The project is maintained by one person, so data are as current as the last update.
- A correlation between two indicators is not a cause. Prosperity, for example, often explains both.

---

## For developers

PostgreSQL database with a Python pipeline, an AI agent that proposes metadata for human review, and a FastAPI layer. Architecture, tables, rules, code structure and setup: **[`PROJECT_CONTEXT.md`](PROJECT_CONTEXT.md)**.
