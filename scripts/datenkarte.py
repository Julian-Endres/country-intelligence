"""
ENTWURF (Claude, 05.12.2026) – erzeugt die Datenkarte aus der DB (Entscheidungen E1–E14 vom 05.12.).

Zwei Ebenen (E12):
  docs/DATENKARTE.md              Übersicht: Arbeitsablauf, Datenmodell, Pflichtfilter und Fallen,
                                  Tabellen, Domains, Themen (Pilot), Leitplanken, Rezepte, Orte.
  docs/datenkarte/<domain>.md     je Domain eine Zeile je Code plus Lesehinweise und offene known_issues.

Grundlage ist der Standard-Abzug (E10): sql/queries/standard_abzug_indikatoren.sql über
ci.gemeinsam.abzug. Nur lesend als ci_agent_readonly. Die erzeugten Dateien nie von Hand ändern.
Optional (Pilot, liegt nicht im Repo): reports/suche/pilot/ für Begriffe und Themen.

Aufruf (Repo-Ordner, Shell, venv aktiv):
    PYTHONPATH=src python3 scripts/datenkarte.py             # Dateien neu erzeugen
    PYTHONPATH=src python3 scripts/datenkarte.py --pruefen   # nur prüfen, ob die Karte zum DB-Stand passt
Exit-Code 0 = in Ordnung, 1 = veraltet oder Fehler.

Vorher nach jeder Migration (Julian, psql):  REFRESH MATERIALIZED VIEW indicator_coverage;
Der Lauf bricht ab, wenn die Sicht nicht zum Bestand in indicators passt (sonst alte Abdeckung).
"""
import argparse
import csv
import hashlib
import json
import re
import sys
from collections import Counter, defaultdict
from datetime import datetime
from pathlib import Path

from ci.gemeinsam.abzug import FOKUS, abfrage, lade_indikatoren, verbinden

REPO = Path(__file__).resolve().parents[1]
F_KARTE = REPO / "docs" / "DATENKARTE.md"
D_DOMAINS = REPO / "docs" / "datenkarte"
D_PILOT = REPO / "reports" / "suche" / "pilot"
PILOT_THEMEN = ("T_AUFSTIEG", "T_DEMO_WOHLSTAND", "T_GESUNDHEIT")  # E5
KONTROLLE = "BOL, DEU, USA, JPN, NGA"
RICHTUNG = {"higher_is_better": "↑ gut", "higher_is_worse": "↑ schlecht", "neutral": "·", "not_applicable": "–"}


# ---------------------------------------------------------------- Daten

def lade_alles():
    conn = verbinden()
    try:
        codes = lade_indikatoren(conn=conn)
        stand = abfrage("""
            SELECT (SELECT count(*) FROM indicators) AS werte_gesamt,
                   (SELECT sum(n_values) FROM indicator_coverage) AS werte_coverage,
                   (SELECT max(refreshed_at) FROM indicator_coverage)::date AS coverage_stand,
                   (SELECT count(*) FROM indicator_metadata WHERE status = 'active') AS aktiv,
                   (SELECT count(*) FROM indicator_metadata WHERE status = 'deprecated') AS deprecated,
                   (SELECT count(*) FROM indicators i JOIN indicator_metadata m USING (indicator_code)
                     WHERE m.status = 'deprecated') AS werte_deprecated,
                   (SELECT count(DISTINCT i.indicator_code) FROM indicators i
                      JOIN indicator_metadata m USING (indicator_code) WHERE m.status = 'deprecated') AS codes_deprecated_mit_werten,
                   (SELECT count(*) FROM indicators WHERE time_period !~ '^-?[0-9]+$') AS werte_ohne_jahr,
                   (SELECT string_agg(DISTINCT time_period, ', ') FROM indicators WHERE time_period !~ '^-?[0-9]+$') AS nicht_jahre,
                   (SELECT count(*) FROM sources) AS quellen,
                   (SELECT count(*) FROM known_issues) AS known_issues,
                   (SELECT count(*) FROM known_issues WHERE resolved_at IS NULL) AS known_issues_offen
        """, conn)[0]
        stand["regionen"] = abfrage("""
            SELECT region, string_agg(DISTINCT subregion, ', ' ORDER BY subregion) AS sub
              FROM countries WHERE region IS NOT NULL GROUP BY 1 ORDER BY 1""", conn)
        obs = abfrage("""
            SELECT i.obs_status::text AS obs_status, count(*) AS n
              FROM indicators i JOIN indicator_metadata m USING (indicator_code)
             WHERE m.status = 'active' GROUP BY 1 ORDER BY 2 DESC""", conn)
        tabellen = abfrage("""
            SELECT r.schema_name, r.table_name, s.short_code AS quelle, r.grain, r.join_keys, r.status, r.domain
              FROM relational_table_metadata r LEFT JOIN sources s ON s.id = r.source_id
             ORDER BY r.schema_name, r.table_name""", conn)
        for t in tabellen:
            t["zeilen"] = abfrage(f'SELECT count(*) AS n FROM "{t["schema_name"]}"."{t["table_name"]}"', conn)[0]["n"]
    finally:
        conn.close()
    pruefe_stand(codes, stand)
    return codes, stand, obs, tabellen


def pruefe_stand(codes, stand):
    """Abbruch statt still alter Zahlen (Regel 7)."""
    if stand["werte_gesamt"] != stand["werte_coverage"]:
        raise SystemExit(
            f"datenkarte: indicator_coverage ist veraltet ({stand['werte_coverage']} Werte in der Sicht, "
            f"{stand['werte_gesamt']} in indicators). Erst REFRESH MATERIALIZED VIEW indicator_coverage; (Julian).")
    if len(codes) != stand["aktiv"]:
        raise SystemExit(f"datenkarte: Abzug {len(codes)} Codes, aktiv laut Metadaten {stand['aktiv']}")


def fingerabdruck(stand, tabellen, codes):
    """Über Zählungen UND den ganzen Standard-Abzug: auch reine Metadaten-Änderungen machen die Karte veraltet."""
    teile = [json.dumps(codes, default=str, sort_keys=True), stand["werte_gesamt"], stand["aktiv"], stand["deprecated"], stand["quellen"],
             stand["known_issues"], stand["known_issues_offen"]] + [t["zeilen"] for t in tabellen]
    return hashlib.sha256(json.dumps(teile, default=str).encode()).hexdigest()[:16]


def lade_pilot():
    """Begriffe und Themen aus dem Pilot (03.12.). Fehlt der Ordner: Hinweis, kein stiller Ersatz."""
    if not D_PILOT.is_dir():
        print(f"datenkarte: Pilot-Ordner fehlt ({D_PILOT}), Spalte Begriff bleibt leer", file=sys.stderr)
        return {}, {}, {}

    def lies(name):
        with open(D_PILOT / name, encoding="utf-8", newline="") as f:
            return list(csv.DictReader(f))

    konzepte = {k["konzept_id"]: k["label_de"] for k in lies("begriffe_konzepte.csv")}
    begriff = defaultdict(list)
    for z in lies("begriffe_indikatoren.csv"):
        begriff[z["indicator_code"]].append({
            "konzept_id": z["konzept_id"],
            "konzept": konzepte.get(z["konzept_id"], z["konzept_id"]), "rolle": z["rolle"],
            "nicht_verwechseln": z.get("nicht_verwechseln_leitfaden", "")})
    themen = {t["thema_id"]: t for t in lies("themen.csv")}
    themen_codes = defaultdict(list)
    for z in lies("themen_indikatoren.csv"):
        themen_codes[z["thema_id"]].append((z["indicator_code"], z["rolle"]))
    for z in lies("themen_tabellen.csv"):
        themen_codes[z["thema_id"]].append((z["tabelle"], z["rolle"]))
    return begriff, themen, themen_codes


# ---------------------------------------------------------------- Hilfen

def n(x):
    return f"{x:,}".replace(",", ".") if isinstance(x, int) else str(x)


def slug(domain):
    return re.sub(r"[^a-z0-9]+", "_", domain.lower().replace("&", "und")).strip("_")


def zelle(t, laenge=None):
    t = "" if t is None else str(t)
    t = t.replace("|", "/").replace("\n", " ")
    if laenge and len(t) > laenge:
        t = t[: laenge - 1].rstrip() + "…"
    return t


def fokus_text(z):
    lj = z["fokus_letztes_jahr"] or {}
    fehlt = [f for f in FOKUS if f not in lj]
    if not lj:
        return "keins"
    aeltestes = min(lj.values())
    basis = f"{len(lj)}/6, ≥{aeltestes}"
    return basis + (f" (ohne {', '.join(fehlt)})" if fehlt else "")


def zeitraum(z):
    if z["erstes_jahr"] is None:
        return "static"
    return f"{z['erstes_jahr']}–{z['letztes_jahr']}"


# ---------------------------------------------------------------- Ebene 2

def schreibe_domain(domain, zeilen, begriff, kopf):
    out = [f"# Datenkarte: {domain}", "",
           f"{kopf} · Übersicht und Arbeitsablauf: `docs/DATENKARTE.md`", ""]
    quellen = Counter(z["quelle"] for z in zeilen)
    voll = sum(1 for z in zeilen if z["fokus_n"] == 6)
    out += [f"**{len(zeilen)} aktive Codes** aus {len(quellen)} Quellen "
            f"({', '.join(f'{q} {c}' for q, c in quellen.most_common())}); "
            f"{voll} mit allen 6 Fokusländern; {sum(1 for z in zeilen if z['ki_offen'])} mit nicht behobenem known_issue.", "",
            "Spalten: Richtung (↑ gut = höher ist besser, · = neutral), Fokus = Fokusländer mit Werten, ≥J = jedes davon hat "
            "Werte bis mindestens J (letzten Wert je Land nehmen, CI-95), Issues = nicht behobene known_issues am Code (meist accepted), "
            "Begriff = Rolle in der Begriffsebene (Pilot). Lesehinweise und known_issues stehen unter der Tabelle.", ""]
    nach_kat = defaultdict(list)
    for z in zeilen:
        nach_kat[z["category"] or "(ohne Category)"].append(z)
    for kat in sorted(nach_kat):
        out += [f"## {kat}", "",
                "| Code | Name | Einheit | Richtung | Länder | Zeitraum | Fokus | Issues | Begriff |",
                "|---|---|---|---|---:|---|---|---:|---|"]
        for z in sorted(nach_kat[kat], key=lambda r: (r["dimension"] or "", r["indicator_code"])):
            b = "; ".join(f"{x['konzept']} ({x['rolle']})" for x in begriff.get(z["indicator_code"], []))
            out.append(f"| `{z['indicator_code']}` | {zelle(z['name'], 70)} | {zelle(z['unit'], 28)} | "
                       f"{RICHTUNG.get(z['direction'], zelle(z['direction']))} | {z['laender']} | {zeitraum(z)} | "
                       f"{fokus_text(z)} | {z['ki_offen'] or ''} | {zelle(b, 40)} |")
        out.append("")
    # Lesehinweise: "Note:"-Zeilen, known_issues, Nicht-verwechseln aus dem Pilot
    out += ["## Lesehinweise je Code", "",
            "Aus `key_info` (Zeilen mit „Note:“), nicht behobenen known_issues und dem Begriffe-Pilot („nicht verwechseln“). "
            "Nur Codes mit Hinweis.", ""]
    ki_quelle = {}
    for z in sorted(zeilen, key=lambda r: r["indicator_code"]):
        teile = [h[5:].strip() if h.lower().startswith("note:") else h for h in z["key_info_hinweis"] or []]
        teile += [f"known_issue {k['id']}: {k['titel']}" for k in z["ki_titel"] or []]
        teile += [f"nicht verwechseln: {x['nicht_verwechseln']}" for x in begriff.get(z["indicator_code"], [])
                  if x["nicht_verwechseln"]]
        if teile:
            out.append(f"- `{z['indicator_code']}`: " + " · ".join(zelle(t, 260) for t in teile))
        if z["ki_quelle_titel"]:
            ki_quelle[z["quelle"]] = z["ki_quelle_titel"]
    if ki_quelle:
        out += ["", "## Nicht behobene known_issues der ganzen Quelle", ""]
        for q in sorted(ki_quelle):
            out.append(f"- {q}: " + " · ".join(f"{k['id']}: {zelle(k['titel'], 160)}" for k in ki_quelle[q]))
    out.append("")
    return "\n".join(out)


# ---------------------------------------------------------------- Ebene 1

ABLAUF = """## 1. Arbeitsablauf für eine Datenfrage
1. **Frage klären:** Welche Länder, welcher Zeitraum, Niveau oder Verlauf? Bezugspunkt DEU gegen ARG, BOL, COL, MEX, PER.
2. **Begriff → Code:** Thema in Abschnitt 6 oder Domain in Abschnitt 5, dann die Domain-Datei. Rolle `haupt` zuerst, die Quelle steht immer neben dem Code. Suche wortbasiert (Rezept 5), nie Teilstring („armut“ ⊂ „Blutarmut“).
3. **Abdeckung prüfen:** Spalte Fokus der Domain-Datei. Fehlt ein Land oder endet die Reihe früh: anderer Code derselben Rolle, sonst Lücke offen nennen.
4. **Lesehinweise und known_issues lesen** (unter der Tabelle der Domain-Datei). Sie sagen, was `time_period` bedeutet und was nicht vergleichbar ist.
5. **Abfrage** nach den Rezepten in Abschnitt 8, immer mit den Pflichtfiltern aus Abschnitt 3.
6. **Kontrollländer** {kontrolle} gegen die Originaldatei oder eine zweite Quelle (Rezept 3). Abweichung = Befund.
7. **Leitplanken** (Abschnitt 7) vor jeder Aussage zu Zusammenhängen. Ergebnis nach `reports/analysen/JJJJ-MM-TT_thema.md` (E14)."""

LEITPLANKEN = """## 7. Leitplanken für Analysen
- **Skalenrichtung zuerst** (`direction` in der Domain-Datei). FH: 1 = am besten; POLITY5 −10 bis +10; RSF bis 2021 alte Skala (0 = am besten).
- **Wohlstand ist der verdeckte Dritte.** Zusammenhänge erst innerhalb von Wohlstandsgruppen prüfen (Rezept 4, `NTILE(5)`).
- **Land-Jahre sind nicht unabhängig.** 30 Jahre eines Landes sind kein 30-facher Beleg; Querschnitt je Jahr oder Mittel je Land.
- **Zusammenhang ist keine Ursache.** Die DB zeigt Verläufe, kein „Warum“.
- **Gleiche Zahl, zwei Wege:** WB übernimmt FAO-, UN- und SIPRI-Zahlen (z. B. Waldfläche, Kindersterblichkeit, Militärausgaben). Nicht doppelt zählen; Rolle `variante` im Pilot.
- **Länderspezifisch bleibt länderspezifisch:** Hinweise aus einem Land nicht verallgemeinern."""

REZEPTE = """## 8. Rezepte (geprüft gegen die DB am {datum})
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
**3. Metaanalyse: ein Konzept, zwei Quellen.** Zwei CTEs, Join über Land und Jahr, `corr` auf dem Logarithmus. Am {datum}: WB-KKP gegen MADDISON {r3}.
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
```"""

ORTE = """## 9. Orte und Lücken
- **DB und Rohdaten nur auf dem Mac** (`data/raw/`, Pfade nur über `src/ci/gemeinsam/quellen.csv`). Server `koelschensa` trägt nur den Comtrade-Abholer (CI-190, CI-202).
- **Quellen** im Überblick: `docs/SOURCES_AVAILABLE.md`; Kandidaten `docs/SOURCES_CANDIDATES.md`; ungenutzte Rohdaten CI-136.
- **Standard-Abzug** je Code mit allen Feldern: `sql/queries/standard_abzug_indikatoren.sql` (Python: `ci.gemeinsam.abzug`).
- **Offen:** `obs_status`-Legende (CI-247), Keywords für Tabellen (CI-243), Begriffsebene in der DB (CI-26), Join-Wege der Tabellen ungeprüft (CI-97)."""


def schreibe_karte(codes, stand, obs, tabellen, begriff, themen, themen_codes, r3, kopf):
    datum = datetime.now().strftime("%d.%m.%Y")
    nach_domain = defaultdict(list)
    for z in codes:
        nach_domain[z["domain"]].append(z)
    nach_code = {z["indicator_code"]: z for z in codes}
    werte_aktiv = sum(z["werte"] or 0 for z in codes)
    out = ["# Datenkarte – Country Intelligence", "", kopf, "",
           "Lesen bei Datenprüfung, Analyse und Zusammenhängen. Erst diese Übersicht, dann genau eine Domain-Datei "
           "in `docs/datenkarte/`. Zahlen aus der DB zum Zeitpunkt oben; vor einer Aussage den Stand abfragen.", "",
           ABLAUF.format(kontrolle=KONTROLLE), ""]
    # 2. Datenmodell
    out += ["## 2. Datenmodell",
            f"- **`indicators`** (Long-Format): `iso_numeric` (Text, 3 Stellen, z. B. `'032'`), `indicator_code` (`QUELLE:code`), "
            f"`source_id`, `time_period` (**Text**), `value`, `obs_status`. {n(stand['werte_gesamt'])} Werte, davon "
            f"{n(werte_aktiv)} an {n(stand['aktiv'])} aktiven Codes.",
            "- **`indicator_metadata`**: Name, Einheit, `direction`, `scale_type`, `temporal_type`, `key_info`, Domain → Category → Dimension. "
            "Verknüpfung über `indicator_code`; Quelle über `source_id = sources.id`.",
            "- **`countries`**: `iso_numeric`, `iso_code_3`, `iso_code_2`, `region`, `subregion`. Ländernamen nur von hier.",
            "  Regionen für Gruppen: " + "; ".join(f"{r['region']} ({r['sub']})" if r["sub"] else r["region"]
                                                   for r in stand["regionen"]) + ". Namensgruppen wie „die Stans“ stehen nicht in der DB.",
            f"- **`sources`** ({stand['quellen']}), **`known_issues`** ({stand['known_issues']}, davon {stand['known_issues_offen']} nicht behoben, meist accepted), "
            "**`relational_table_metadata`** (Abschnitt 4), **`indicator_coverage`** (materialisierte Sicht: Länder, Jahre je Code).", ""]
    # 3. Pflichtfilter und Fallen
    obs_txt = ", ".join(f"{o['obs_status']} {n(o['n'])}" for o in obs)
    out += ["## 3. Pflichtfilter und Fallen",
            f"- **Immer `status = 'active'`** (Join auf `indicator_metadata`): {stand['codes_deprecated_mit_werten']} `deprecated` Codes "
            f"haben noch {n(stand['werte_deprecated'])} Werte in `indicators`.",
            f"- **`time_period` ist Text:** {n(stand['werte_ohne_jahr'])} Werte ohne Jahreszahl ({stand['nicht_jahre']}). "
            "Nur mit `time_period ~ '^[0-9]+$'` nach `int` wandeln. Bei manchen Codes ist es das Ausgabejahr, nicht das Erhebungsjahr (Lesehinweise).",
            f"- **`obs_status`** bei aktiven Codes: {obs_txt}. Bedeutung je Quelle verschieden (FAO-, ILO-Flags; F = Prognose), "
            "Legende fehlt (CI-247). Für saubere Reihen `obs_status = 'A'` mitprüfen; Anteil je Code im Standard-Abzug.",
            "- **Letzten Wert je Land** nehmen, nicht das global letzte Jahr (CI-95, Rezept 1).",
            "- **`v_country_coverage` nicht nutzen** (zählt Werte statt Indikatoren, CI-166). Abdeckung aus `indicator_coverage` "
            "oder der Domain-Datei.",
            "- **Länderschlüssel der Tabellen sind gemischt:** UCDP über `iso_code_3`, die meisten über `iso_numeric` (Abschnitt 4).",
            "- **Werte und Tabellenzeilen getrennt zählen** (CI-233), sonst dominiert `trade`.",
            "- **Suche wortbasiert, nie Teilstring**; „BIP pro Kopf“ trifft die KKP-Reihen nicht ohne Begriffsebene; `WHR:gdp_component` ist kein BIP.", ""]
    # 4. Tabellen
    out += ["## 4. Relationale Tabellen",
            "Join-Wege aus `relational_table_metadata`, inhaltlich ungeprüft bis CI-97. Zeilen exakt gezählt.", "",
            "| Tabelle | Quelle | Zeilen | Körnung | Join |", "|---|---|---:|---|---|"]
    for t in tabellen:
        status = "" if t["status"] == "active" else f" ({t['status']})"
        out.append(f"| `{t['schema_name']}.{t['table_name']}`{status} | {t['quelle'] or ''} | {n(t['zeilen'])} | "
                   f"{zelle(t['grain'], 60)} | {zelle(t['join_keys'], 70)} |")
    out.append("")
    # 5. Domains
    out += ["## 5. Domains", "Fokus 6/6 = Werte für DEU und alle fünf Lateinamerika-Länder.", "",
            "| Domain | Codes | Quellen (Codes) | Fokus 6/6 | mit Issues | Datei |", "|---|---:|---|---:|---:|---|"]
    for d in sorted(nach_domain):
        z = nach_domain[d]
        q = Counter(r["quelle"] for r in z)
        top = ", ".join(f"{k} {v}" for k, v in q.most_common(4)) + (f", +{len(q) - 4}" if len(q) > 4 else "")
        voll = sum(1 for r in z if r["fokus_n"] == 6)
        out.append(f"| {d} | {len(z)} | {top} | {voll} ({round(100 * voll / len(z))} %) | "
                   f"{sum(1 for r in z if r['ki_offen'])} | `docs/datenkarte/{slug(d)}.md` |")
    out.append("")
    # 6. Themen (Pilot)
    out += ["## 6. Themen (Pilot, Begriffsebene 03.12.)",
            "Hauptcodes je Thema aus `reports/suche/pilot/`. Rollen sind Vorschläge, noch nicht abgenommen.", ""]
    for tid in PILOT_THEMEN:
        if tid not in themen:
            raise SystemExit(f"datenkarte: Pilot-Thema {tid} fehlt in themen.csv")
        t = themen[tid]
        haupt = defaultdict(list)
        for code, eintraege in begriff.items():
            for e in eintraege:
                if e["rolle"] == "haupt":
                    haupt[e["konzept_id"]].append(code)
        teile = []
        for kid in [k.strip() for k in t["konzepte_in_reihenfolge"].split("|") if k.strip()]:
            label = next((e["konzept"] for es in begriff.values() for e in es if e["konzept_id"] == kid), kid)
            cs = [f"`{c}` {fokus_text(nach_code[c])}" if c in nach_code else f"`{c}` (nicht aktiv)"
                  for c in sorted(haupt.get(kid, []))]
            teile.append(f"{label}: " + (", ".join(cs) if cs else "kein Hauptcode"))
        for code, rolle in themen_codes.get(tid, []):
            if rolle == "haupt":
                teile.append(f"`{code}`")
        out.append(f"- **{t['label_de']}** (*Grenze:* {t['grenze_hinweis']})")
        out += [f"  - {x}" for x in teile]
    weitere = [t for tid, t in themen.items() if tid not in PILOT_THEMEN]
    if weitere:
        out += ["", "Weitere Themen und Lücken (Pilot, je eine Zeile):"]
        for t in weitere:
            tab = [f"`{c}` ({r})" for c, r in themen_codes.get(t["thema_id"], [])]
            art = ""
            out.append(f"- {art}**{t['label_de']}**" + (": " + ", ".join(tab[:4]) if tab else "")
                       + f". {t['grenze_hinweis']}")
    out.append("")
    out += [LEITPLANKEN, "", REZEPTE.format(datum=datum, r3=r3), "", ORTE, ""]
    return "\n".join(out)


# ---------------------------------------------------------------- Lauf

def main():
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[1])
    ap.add_argument("--pruefen", action="store_true", help="nur prüfen, ob die Karte zum DB-Stand passt")
    args = ap.parse_args()

    codes, stand, obs, tabellen = lade_alles()
    fp = fingerabdruck(stand, tabellen, codes)
    if args.pruefen:
        if not F_KARTE.exists():
            print("datenkarte: docs/DATENKARTE.md fehlt"); return 1
        alt = re.search(r"Fingerabdruck `([0-9a-f]{16})`", F_KARTE.read_text(encoding="utf-8"))
        if not alt or alt.group(1) != fp:
            print(f"datenkarte: veraltet (Datei {alt.group(1) if alt else '–'}, DB {fp}). Neu erzeugen."); return 1
        print(f"datenkarte: aktuell (Fingerabdruck {fp})"); return 0

    begriff, themen, themen_codes = lade_pilot()
    r3z = abfrage("""
        WITH wb AS (SELECT iso_numeric, time_period, value FROM indicators
                     WHERE indicator_code = 'WB:NY.GDP.PCAP.PP.CD' AND time_period ~ '^[0-9]+$'),
             md AS (SELECT iso_numeric, time_period, value FROM indicators
                     WHERE indicator_code = 'MADDISON:gdppc' AND time_period ~ '^[0-9]+$')
        SELECT count(*) AS paare, round(corr(ln(wb.value), ln(md.value))::numeric, 3) AS r
          FROM wb JOIN md USING (iso_numeric, time_period) WHERE wb.value > 0 AND md.value > 0""")[0]
    if not r3z["paare"]:
        raise SystemExit("datenkarte: Rezept 3 liefert 0 Paare – Codes geändert?")
    r3 = f"{n(r3z['paare'])} Land-Jahre, r = {str(r3z['r']).replace('.', ',')}"

    kopf = (f"**Erzeugt** {datetime.now().strftime('%d.%m.%Y %H:%M')} von `scripts/datenkarte.py` aus der DB, "
            f"nie von Hand ändern · Fingerabdruck `{fp}` · Abdeckung Stand {stand['coverage_stand']}")
    D_DOMAINS.mkdir(parents=True, exist_ok=True)
    groessen = []
    nach_domain = defaultdict(list)
    for z in codes:
        if not z["domain"]:
            raise SystemExit(f"datenkarte: {z['indicator_code']} ohne Domain")
        nach_domain[z["domain"]].append(z)
    for d, zeilen in sorted(nach_domain.items()):
        p = D_DOMAINS / f"{slug(d)}.md"
        p.write_text(schreibe_domain(d, zeilen, begriff, kopf), encoding="utf-8")
        groessen.append((p.name, p.stat().st_size, len(zeilen)))
    F_KARTE.write_text(schreibe_karte(codes, stand, obs, tabellen, begriff, themen, themen_codes, r3, kopf), encoding="utf-8")

    print(f"docs/DATENKARTE.md  {F_KARTE.stat().st_size / 1024:.1f} KB  Fingerabdruck {fp}")
    for name, b, k in groessen:
        print(f"docs/datenkarte/{name:<55} {b / 1024:5.1f} KB  {k} Codes")
    return 0


if __name__ == "__main__":
    sys.exit(main())
