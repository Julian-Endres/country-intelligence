"""
Quellenverzeichnis: eine Zeile je Quelle aus `sources`, nur lesend (ENTWURF 30.11.2026).

Aufruf aus der Repo-Wurzel (venv aktiv):
  python3 -m ci.agent.verzeichnis            schreibt reports/quellen/JJJJ-MM-TT_quellenverzeichnis.xlsx, .csv und .md
  python3 -m ci.agent.verzeichnis --stdout   nur die Kurztabelle ausgeben, nichts schreiben

Herkunft je Spalte (ein Ort je Wahrheit, nichts wird von Hand gepflegt):
  Zahlen (Codes, Länder, Werte, Jahre)  DB von heute, als ci_agent_readonly
  Relationale Tabellen                  relational_table_metadata
  Thema                                 src/ci/gemeinsam/quellen.csv (Spalte themen; nicht alle Quellen geführt)
  Was, Wer, Art der Werte, Nutzung,     kasten.md des neuesten nicht verworfenen Laufs mit passendem Präfix
  Vorsicht, Kasten-Lauf
  Leitfaden-Link, Seitenformat          sources.notion_url; solange leer: reports/quellen/notion_seiten.csv (Kontrollrunde 30.11.)
  Freigabe                              docs/ENTSCHEIDUNGEN.md (Zeilen „Leitfäden … freigegeben“)
  Gruppe A / B1 / B2 / C                abgeleitet wie in reports/notion_kontrollrunde_2026-11-30.md
  Hinweis                               Loader gesperrt, Kasten-Zahl ≠ DB, offene known_issues
"""

import csv
import datetime as dt
import json
import re
import sys
from collections import Counter, defaultdict
from pathlib import Path

from ci.agent.lib import kasten as K
from ci.agent.lib import runs, tools
from ci.gemeinsam.pfade import REPO_ROOT

QUELLEN_CSV = REPO_ROOT / "src/ci/gemeinsam/quellen.csv"
NOTION_CSV = REPO_ROOT / "reports/quellen/notion_seiten.csv"
ENTSCHEIDUNGEN = REPO_ROOT / "docs/ENTSCHEIDUNGEN.md"
LOADER_DIR = REPO_ROOT / "src/ci/loader"
ZIEL = REPO_ROOT / "reports/quellen"

# Quellen ohne eigenen Lauf, deren Codes ein anderer Leitfaden beschreibt (Entscheidung 29.11.: FAO_FOOD_GRP 19.11. unter FAO_FOOD)
LAUF_ALIAS = {"FAO_FOOD_GRP": "FAO_FOOD"}

SPALTEN = ["short_code", "name", "gruppe", "leitfaden", "seite", "thema", "codes", "laender", "werte",
           "jahre_von", "jahre_bis", "tabellen", "was", "wer", "art_der_werte", "nutzung", "vorsicht",
           "kasten_lauf", "kasten_stand", "leitfaden_lauf", "lauf_status", "freigabe", "loader",
           "known_issues_offen", "hinweis"]


def db_stand() -> tuple[list, dict, dict, dict]:
    conn = tools.connect()
    try:
        with conn.cursor() as cur:
            cur.execute("SELECT id, short_code, name, notion_url FROM sources ORDER BY short_code")
            quellen = cur.fetchall()
            cur.execute("""SELECT split_part(indicator_code, ':', 1), COUNT(DISTINCT indicator_code),
                                  COUNT(DISTINCT iso_numeric), COUNT(*),
                                  MIN(time_period) FILTER (WHERE time_period ~ '^[0-9]{4}'),
                                  MAX(time_period) FILTER (WHERE time_period ~ '^[0-9]{4}'),
                                  BOOL_OR(time_period !~ '^[0-9]{4}')
                           FROM indicators GROUP BY 1""")
            zahlen = {r[0]: r[1:] for r in cur.fetchall()}
            cur.execute("SELECT source_id, table_name, loader_script FROM relational_table_metadata")
            tabellen = defaultdict(list)
            for sid, t, ls in cur.fetchall():
                tabellen[sid].append((t, ls))
            cur.execute("SELECT source_id, split_part(indicator_code, ':', 1) FROM known_issues WHERE resolved_at IS NULL")
            ki = Counter()
            for sid, praefix in cur.fetchall():
                ki[("sid", sid) if sid else ("p", praefix)] += 1
            cur.execute("SELECT split_part(indicator_code, ':', 1), loader_script FROM indicator_metadata "
                        "WHERE loader_script IS NOT NULL AND loader_script <> ''")
            loader = defaultdict(Counter)
            for p, ls in cur.fetchall():
                loader[p][ls] += 1
    finally:
        conn.rollback()
        conn.close()
    return quellen, zahlen, dict(tabellen), {"ki": ki, "loader": loader}


def lese_csv(pfad: Path, schluessel: str) -> dict:
    if not pfad.exists():
        print(f"WARNUNG: {pfad.relative_to(REPO_ROOT)} fehlt, Spalten bleiben leer", file=sys.stderr)
        return {}
    with pfad.open(encoding="utf-8") as f:
        return {r[schluessel]: r for r in csv.DictReader(f)}


def freigaben() -> dict:
    """„**15.11. Leitfäden WB, WID, UNDP, GITOC, ILO freigegeben.**“ → {"WB": "15.11.", …}"""
    erg = {}
    for m in re.finditer(r"\*\*(\d\d\.\d\d)\. Leitfäden ([A-Z0-9_ ,]+?(?: und [A-Z0-9_]+)?) freigegeben",
                         ENTSCHEIDUNGEN.read_text(encoding="utf-8")):
        for p in re.split(r",\s*|\s+und\s+", m.group(2)):
            erg.setdefault(p.strip(), m.group(1) + ".")
    return erg


def lauf_infos() -> dict:
    """Je Präfix: neuester nicht verworfener Kasten-Lauf und Leitfaden-Lauf (mit leitfaden.md)."""
    erg = defaultdict(dict)
    for d in sorted(runs.RUNS_ROOT.iterdir()):
        st = runs.read_status(d) if d.is_dir() else None
        if not st or st.get("status") == "verworfen" or not (d / "leitfaden.md").exists():
            continue
        praefix = None
        if (d / "kasten.md").exists():
            eintr, _ = K.parse((d / "kasten.md").read_text(encoding="utf-8"))
            wer = next((t for _, f, t in eintr if f == "Wer"), "")
            m = re.search(r"`([A-Z0-9_]+)`", wer)
            if m:
                praefix = m.group(1)
                erg[praefix]["kasten"] = (d, {f: t for _, f, t in eintr}, st.get("status"))
        if praefix is None:   # Leitfaden ohne Kasten (19.11.): Präfix aus dem Thema
            praefix = re.sub(r"^sekretaer_|_leitfaden$", "", st.get("thema", "")).upper()
        if "kasten" not in d.name:
            erg[praefix]["leitfaden"] = (d, st.get("status"))
    return erg


def gesperrt(loader_pfad: str) -> bool:
    p = LOADER_DIR / loader_pfad.replace("src/ci/loader/", "")
    dateien = sorted(p.parent.glob(p.name)) if "*" in p.name else [p]
    return any(f.exists() and re.search(r"^raise SystemExit", f.read_text(encoding="utf-8"), re.M) for f in dateien)


def zeilen() -> list[dict]:
    quellen, zahlen, tabellen, extra = db_stand()
    qcsv = {r["short_code"]: r for r in lese_csv(QUELLEN_CSV, "kuerzel").values()}
    notion = lese_csv(NOTION_CSV, "short_code")
    frei, laeufe = freigaben(), lauf_infos()
    out = []
    for sid, sc, name, url_db in quellen:
        z = zahlen.get(sc)
        tab = tabellen.get(sid, [])
        q, n = qcsv.get(sc, {}), notion.get(sc, {})
        lf = laeufe.get(sc) or laeufe.get(LAUF_ALIAS.get(sc, ""), {})
        url = url_db or n.get("notion_url", "")
        seite = n.get("format", "") if url else "keine"
        kd, kf, kst = lf.get("kasten", (None, {}, ""))
        ld, lst = lf.get("leitfaden", (None, ""))
        hinweise = []
        loader = (q.get("loader") or "").split()[0] if q.get("loader") else ""
        if not loader and extra["loader"].get(sc):
            loader = extra["loader"][sc].most_common(1)[0][0]
        if not loader:
            loader = next((ls for _, ls in tab if ls), "")
        if not loader and (LOADER_DIR / f"{sc.lower()}.py").exists():
            loader = f"{sc.lower()}.py"
        if loader and gesperrt(loader):
            hinweise.append("Loader gesperrt")
        kasten_stand = ""
        if kf.get("Umfang"):
            m = K.BEI_UNS.search(kf["Umfang"])
            s = K.STAND.search(kf["Umfang"])
            kasten_stand = s.group(0) if s else ""
            if m and z and tuple(K._int(x) for x in m.groups()) != (z[0], z[1], z[2]):
                hinweise.append("⚠️ Kasten-Zahlen ≠ DB")
        ki = extra["ki"][("sid", sid)] + extra["ki"][("p", sc)]
        kasten_tag = kd.name[:10] if kd else ""
        if seite == "neu" and not (kd and kasten_tag > n.get("stand", "") and kst != "erledigt"):
            gruppe = "A"
        elif seite == "neu":
            gruppe = "B1"
        elif kd or ld:
            gruppe = "B2"
        else:
            gruppe = "C"
        if not z and not tab:
            hinweise.append("keine Daten")
        out.append({
            "short_code": sc, "name": name, "gruppe": gruppe, "leitfaden": url, "seite": seite,
            "thema": q.get("themen", ""),
            "codes": z[0] if z else 0, "laender": z[1] if z else 0, "werte": z[2] if z else 0,
            "jahre_von": (z[3] or "") if z else "", "jahre_bis": ((z[4] or "") + (" + static" if z[5] else "")) if z else "",
            "tabellen": ", ".join(t for t, _ in tab),
            "was": kf.get("Was", ""), "wer": kf.get("Wer", ""), "art_der_werte": kf.get("Art der Werte", ""),
            "nutzung": kf.get("Nutzung", ""), "vorsicht": kf.get("Vorsicht", ""),
            "kasten_lauf": kd.name if kd else "", "kasten_stand": kasten_stand,
            "leitfaden_lauf": ld.name if ld else "", "lauf_status": kst or lst,
            "freigabe": frei.get(sc, "nicht belegt"), "loader": loader, "known_issues_offen": ki,
            "hinweis": "; ".join(hinweise + ([n["hinweis"]] if n.get("hinweis") else [])),
        })
    return out


def kurztabelle(rows: list[dict], heute: str) -> str:
    kopf = (f"# Quellenverzeichnis (erzeugt {heute}, `python3 -m ci.agent.verzeichnis`)\n\n"
            "Nicht von Hand ändern, neu erzeugen. Gruppen: A vollständig in Notion · B1 neuer Kasten fehlt "
            "in Notion · B2 Leitfaden/Kasten nur in `runs/` · C nichts.\n\n"
            f"Gruppen: {dict(sorted(Counter(r['gruppe'] for r in rows).items()))} · Quellen: {len(rows)}\n\n"
            "| Quelle | Gruppe | Leitfaden | Werte | Länder | Jahre | Art der Werte | Freigabe | Hinweis |\n"
            "|---|---|---|---|---|---|---|---|---|\n")
    zeilen_md = []
    for r in rows:
        link = f"[Seite ({r['seite']})]({r['leitfaden']})" if r["leitfaden"] else "–"
        if r["jahre_von"]:
            jahre = f"{r['jahre_von']}–{r['jahre_bis']}"
        else:
            jahre = "static" if r["jahre_bis"] else (r["tabellen"] or "–")
        art = (r["art_der_werte"][:90] + "…") if len(r["art_der_werte"]) > 90 else r["art_der_werte"]
        werte = f"{r['werte']:,}".replace(",", ".")
        zeilen_md.append(f"| `{r['short_code']}` {r['name']} | {r['gruppe']} | {link} | {werte} | "
                         f"{r['laender']} | {jahre} | {art or '–'} | {r['freigabe']} | {r['hinweis']} |")
    return kopf + "\n".join(zeilen_md) + "\n"


KOMPAKT = [("short_code", "Quelle", 13), ("name", "Name", 38), ("gruppe", "Gruppe", 8), ("leitfaden", "Leitfaden", 11),
           ("thema", "Thema", 9), ("werte", "Werte", 11), ("laender", "Länder", 8), ("codes", "Codes", 7),
           ("jahre_von", "von", 7), ("jahre_bis", "bis", 9), ("tabellen", "Tabellen", 22),
           ("art_der_werte", "Art der Werte", 60), ("freigabe", "Freigabe", 11), ("hinweis", "Hinweis", 40)]
EXTENDED_ZUSATZ = [("was", "Was", 60), ("wer", "Wer", 45), ("nutzung", "Nutzung", 45), ("vorsicht", "Vorsicht", 70),
                   ("seite", "Seitenformat", 11), ("kasten_lauf", "Kasten-Lauf", 36), ("kasten_stand", "Kasten-Stand", 18),
                   ("leitfaden_lauf", "Leitfaden-Lauf", 36), ("lauf_status", "Lauf-Status", 11), ("loader", "Loader", 24),
                   ("known_issues_offen", "known_issues offen", 10)]
GRUPPE_FARBE = {"A": "C6EFCE", "B1": "FFEB9C", "B2": "FCE4D6", "C": "E7E6E6"}
LEGENDE = [
    ("Was ist das?", "Gesamtverzeichnis aller Quellen aus der Tabelle sources, eine Zeile je Quelle. Kompakt zum Suchen, "
                     "Extended mit dem ganzen Kasten. Ein Klick auf „öffnen“ führt zur Datensatz-Seite (Leitfaden) in Notion."),
    ("Nicht von Hand ändern", "Die Datei wird neu erzeugt: python3 -m ci.agent.verzeichnis (Repo-Wurzel, venv aktiv). "
                              "Änderungen gehören an den Ursprung (DB, kasten.md, sources.notion_url)."),
    ("Gruppe A", "Leitfaden und Kasten im neuen Format in Notion, nichts Neueres in runs/."),
    ("Gruppe B1", "Notion-Seite im neuen Format, aber ein neuerer Kasten liegt nur in runs/."),
    ("Gruppe B2", "Leitfaden/Kasten in runs/, Notion nur alte Seite (03.06.) oder keine."),
    ("Gruppe C", "Weder Leitfaden noch Kasten."),
    ("Zahlen", "Codes, Länder, Werte, Jahre: DB am Tag der Erzeugung (indicators); relationale Quellen stehen unter Tabellen."),
    ("Kasten-Texte", "Was, Wer, Art der Werte, Nutzung, Vorsicht: kasten.md des neuesten nicht verworfenen Laufs. "
                     "Leere Felder zeigen eine Lücke, sie werden nicht von Hand gefüllt."),
    ("Freigabe", "Aus docs/ENTSCHEIDUNGEN.md („Leitfäden … freigegeben“); „nicht belegt“ heißt: dort nicht eingetragen."),
    ("Hinweis", "Loader gesperrt (raise SystemExit) · ⚠️ Kasten-Zahlen ≠ DB · keine Daten · Notiz aus notion_seiten.csv."),
    ("Thema", "Themen 01–10 aus src/ci/gemeinsam/quellen.csv; leer, wenn die Quelle dort fehlt (noch nicht alle 59)."),
]


def excel(rows: list[dict], pfad: Path, heute: str) -> None:
    from openpyxl import Workbook
    from openpyxl.styles import Alignment, Font, PatternFill
    from openpyxl.utils import get_column_letter

    wb = Workbook()
    kopf_font, kopf_fill = Font(bold=True, color="FFFFFF"), PatternFill("solid", fgColor="44546A")
    link_font = Font(color="0563C1", underline="single")

    def blatt(ws, spalten):
        ws.append([titel for _, titel, _ in spalten])
        for i, (_, _, breite) in enumerate(spalten, 1):
            c = ws.cell(row=1, column=i)
            c.font, c.fill = kopf_font, kopf_fill
            c.alignment = Alignment(vertical="center", wrap_text=True)
            ws.column_dimensions[get_column_letter(i)].width = breite
        for r in rows:
            werte = []
            for key, _, _ in spalten:
                v = r.get(key, "")
                if key in ("jahre_von", "jahre_bis") and str(v).isdigit():
                    v = int(v)
                werte.append("öffnen" if key == "leitfaden" and v else v)
            ws.append(werte)
            n = ws.max_row
            for i, (key, _, _) in enumerate(spalten, 1):
                c = ws.cell(row=n, column=i)
                c.alignment = Alignment(vertical="top", wrap_text=key in (
                    "name", "art_der_werte", "hinweis", "was", "wer", "nutzung", "vorsicht", "tabellen"))
                if key == "leitfaden" and r["leitfaden"]:
                    c.hyperlink, c.font = r["leitfaden"], link_font
                if key in ("werte", "laender", "codes", "known_issues_offen"):
                    c.number_format = "#,##0"
                if key == "gruppe":
                    c.fill = PatternFill("solid", fgColor=GRUPPE_FARBE.get(r["gruppe"], "FFFFFF"))
        ws.freeze_panes = "B2"
        ws.auto_filter.ref = ws.dimensions

    ws = wb.active
    ws.title = "Kompakt"
    blatt(ws, KOMPAKT)
    blatt(wb.create_sheet("Extended"), KOMPAKT + EXTENDED_ZUSATZ)
    lg = wb.create_sheet("Legende")
    lg.append(["Quellenverzeichnis", f"erzeugt {heute} · {len(rows)} Quellen · Gruppen "
               + ", ".join(f"{g} {n}" for g, n in sorted(Counter(r['gruppe'] for r in rows).items()))])
    lg["A1"].font = Font(bold=True)
    for k, v in LEGENDE:
        lg.append([k, v])
    lg.column_dimensions["A"].width, lg.column_dimensions["B"].width = 22, 110
    for zeile in lg.iter_rows():
        for c in zeile:
            c.alignment = Alignment(vertical="top", wrap_text=True)
    wb.save(pfad)


def main() -> None:
    rows = zeilen()
    if not rows:
        sys.exit("Keine Quellen aus sources gelesen – Befund, kein Erfolg.")
    heute = dt.date.today().isoformat()
    md = kurztabelle(rows, heute)
    if "--stdout" in sys.argv[1:]:
        print(md)
        return
    ZIEL.mkdir(parents=True, exist_ok=True)
    csv_pfad, md_pfad = ZIEL / f"{heute}_quellenverzeichnis.csv", ZIEL / f"{heute}_quellenverzeichnis.md"
    with csv_pfad.open("w", encoding="utf-8", newline="") as f:
        w = csv.DictWriter(f, fieldnames=SPALTEN)
        w.writeheader()
        w.writerows(rows)
    md_pfad.write_text(md, encoding="utf-8")
    xlsx_pfad = ZIEL / f"{heute}_quellenverzeichnis.xlsx"
    excel(rows, xlsx_pfad, heute)
    print(f"{len(rows)} Quellen → {csv_pfad.relative_to(REPO_ROOT)}, {md_pfad.relative_to(REPO_ROOT)}, "
          f"{xlsx_pfad.relative_to(REPO_ROOT)}")
    print("Gruppen:", dict(sorted(Counter(r["gruppe"] for r in rows).items())))


if __name__ == "__main__":
    main()
