"""
Mehrere Sekretär-Pakete nacheinander, zum Laufenlassen nebenbei.

Wählt Indikatoren einer Quelle, die noch nicht freigegeben sind (metadata_reviewed_at leer) und in
keinem offenen Lauf stecken, teilt sie in Pakete mit fester Code-Liste und startet je Paket einen
Sekretär-Lauf mit Auto-Prüfung. Die Datenbank ändert sich dabei nicht: Prüfen und Übertragen
machst du danach wie immer je Lauf mit review.py und apply.py (status.py zeigt die offenen Läufe).

Aufruf aus der Repo-Wurzel (venv aktiv):
  python3 -m ci.agent.batch WB --paket 40 --anzahl 3
  python3 -m ci.agent.batch WB --domain "Health & Survival" --paket 40 --anzahl 2
  python3 -m ci.agent.batch WB --vorschau          # nur anzeigen, was dran wäre

Mac wach halten, während es läuft:
  caffeinate -i python3 -m ci.agent.batch WB --paket 40 --anzahl 3

Stoppt nach dem ersten Lauf, der nicht sauber endet (Budget, Turns, Fehler, Nutzungslimit).
"""

import argparse
import asyncio
import json
import sys
from datetime import datetime

from ci.agent.lib import decisions, runs, tools
from ci.agent import secretary

OPEN = {"neu", "geprüft", "freigegeben"}
# Bewusst ausgenommen (Entscheidung offen, siehe Backlog)
SKIP = {"WB:SI.POV.DDAY"}

HINTS = {
    "WB": "Definitionen zuerst in der lokalen Datei wb_wdi_all_indicator_defs.json suchen (search_text nach "
          "dem Code, dann read_text); nur wenn ein Code dort fehlt, einzeln über "
          "https://api.worldbank.org/v2/indicator/<CODE>?format=json mit download_file holen.",
    "VDEM": "Die Definitionen stehen im lokalen Codebook vdem_codebook_v16.txt (Referenzordner): je Code mit "
            "search_text nach '(<code ohne VDEM:>)' suchen, dann den Abschnitt mit read_text lesen und mit Datei "
            "und Zeile belegen. Nichts herunterladen; das Codebook reicht.",
    "WID": "Definitionen stehen lokal im Referenzordner: wid_metadata_DE.csv (Auszug aus WID_metadata_DE.csv, "
           "Semikolon-getrennt, eine Zeile je Variable; Felder shortname, simpledes, technicaldes, shorttype, longtype, "
           "shortpop, longpop, shortage, longage, unit, source, method) und wid_readme.md (Aufbau der Variablen-Codes: "
           "Typ-Buchstabe + Konzept + Alter + Bevölkerungseinheit). Der Indikator-Code ist WID:<variable>:<perzentil>; "
           "je Variable mit search_text nach ';<variable>;' suchen, dann read_text, mit Datei und Zeile belegen. "
           "unit, source, method und extrapolation können länderspezifisch sein (Währung, Datengrundlage und Jahre gelten für DE): "
           "daraus keine key_info und keine allgemeinen Aussagen ableiten, Einheit allgemein formulieren (Landeswährung). "
           "Länder-Stichprobe gegen wid_data_<LAND>.csv (DE, US, BO, NG, JP; Spalten country;variable;percentile;year;value;age;pop), "
           "search_text nach ';<variable>;<perzentil>;<jahr>;'. Nichts herunterladen.",
    "ILO": "Der Leitfaden steht im Lauf runs/2026-11-15_1403_sekretaer_ilo_leitfaden (leitfaden.md, leitfaden_belege.md, befunde.md): "
           "zuerst lesen, dort stehen Definitionen und Befunde. Die Rohdateien der Lieferung 14.11.2026 liegen in data/raw/ilo/2026-11-14/ (eine CSV je Indikator), "
           "der API-Katalog und das obs_status-Woerterbuch im Referenzordner. ilostat.ilo.org liefert HTTP 403: nicht erneut versuchen, "
           "Methodik nur aus dem Leitfaden und dem Katalog belegen, sonst als nicht geprueft kennzeichnen. In der DB steht nur die Gesamtscheibe je Land und Jahr. "
           "Beachte: ILO:HOW_TEMP_SEX_ECO_NB ist Durchschnitt Wochenstunden je Beschaeftigtem (nicht millions of hours), Einheit hours. "
           "obs_status A in der DB heisst vermutlich kein Flag, das nicht als Adjusted in key_info schreiben. 2026 und 2027 bei HOW_2TOT sind unbelegt (Projektion?). "
           "EAR_EHRA ist in Landeswaehrung. Laenderstichprobe gegen die CSVs (BOL, DEU, USA, JPN, NGA). scale_max nur setzen, wenn die DB-Werte es hergeben (sql_query max).",
    "POLITY5": "Der Leitfaden steht im Lauf runs/2026-11-15_1713_sekretaer_polity5 (leitfaden.md, leitfaden_belege.md): "
               "zuerst lesen. Definitionen und Skalen im Handbuch polity5_manual_v2018.txt (Referenzordner): je Variable mit search_text "
               "nach dem Abschnittsnamen (z. B. '2.4 POLITY2', 'DURABLE', 'XCONST', 'POLCOMP') suchen, read_text, mit Datei und Zeile belegen. "
               "Die DB wurde am 15.11.2026 neu geladen (load_polity5.py, 166 Einheiten, 92.439 Werte). Bewusst NICHT geladen und in known_issues "
               "dokumentiert (vorher known_issues lesen, nicht als neuen Befund melden): Sondercodes -66/-77/-88 (Luecken in democ, autoc, xconst, "
               "polcomp sind Absicht), Vorgaengerstaaten und historische Einheiten (z. B. DDR, BRD 1945-1990, UdSSR, Jugoslawien), Datenstand 2018 "
               "mit USA bis 2020. Unter DEU stehen auch Preussen und das Reich (Polity-Einheit GMY), unter RUS das Zarenreich. "
               "scale_min/scale_max aus dem Handbuch nehmen und per sql_query (min/max je Code) gegen die DB pruefen; durable hat kein festes Maximum. "
               "autoc laeuft umgekehrt zu democ und polity2. Laender-Stichprobe gegen polity5_p5v2018_auszug.csv (Referenzordner, Semikolon, Spalten "
               "scode;ccode;country;year;flag;democ;autoc;polity;polity2;durable;xconst;polcomp; Zeilennummer = Zeile der Original-xls): "
               "search_text nach 'BOL;145;Bolivia;2018;', 'GMY;255;Germany;2018;', 'USA;2;United States;2018;', 'JPN;740;Japan;2018;', "
               "'NIG;475;Nigeria;2018;' und mit dem DB-Wert vergleichen (DB-Laendercodes DEU, NGA; Polity-Kuerzel GMY, NIG). "
               "Bekannt: USA durable 2016-2020 in der Quelle leer. Die Original-xls nicht lesen (Binaerformat). Nichts herunterladen.",
    "HOFSTEDE": "Zuerst den Leitfaden lesen: read_text mit dem Pfad runs/2026-11-15_1954_sekretaer_hofstede_leitfaden/leitfaden.md "
                "(danach leitfaden_belege.md im selben Ordner). Die Definitionen fuer producer_definition woertlich von der Website holen: WebFetch "
                "https://geerthofstede.com/culture-geert-hofstede-gert-jan-hofstede/6d-model-of-national-culture/ (je Dimension der erste "
                "Definitionssatz, URL als Beleg; was nicht woertlich lesbar ist: producer_definition NULL). Die DB wurde am 15.11.2026 neu geladen (load_hofstede.py): 461 Werte, 101 Laender, time_period '2015' "
                "(Jahr der Ausgabe, keine Messung). Bewusst so und in known_issues dokumentiert (vorher lesen, nicht erneut melden): Regionen "
                "und Teilgruppen (Africa East/West, Arab countries, Belgium French ...) nicht geladen; Fassung ohne 0-100-Begrenzung mit 6 Werten "
                "ueber 100 (Hoechstwert uai Griechenland 112); kein Erhebungsjahr. HOFSTEDE:lto stammt aus der Spalte ltowvs (LTO auf Basis "
                "des World Values Survey): das in name/description sagen. scale_min 0, scale_max nur mit Beleg und gegen sql_query max pruefen "
                "(die Skala ist nach oben offen). Dimensionen sind relative Positionen von Laendern zueinander, keine Messung einzelner Personen. "
                "Laender-Stichprobe gegen hofstede_6dimensions_2015-08-16.csv (Referenzordner, Semikolon, Spalten ctr;country;pdi;idv;mas;uai;ltowvs;ivr, "
                "#NULL! = kein Wert): search_text nach 'GER;Germany;', 'USA;U.S.A.;', 'JPN;Japan;', 'BRA;Brazil;', 'NIG;Nigeria;' und mit dem "
                "DB-Wert vergleichen (DB: DEU 276, USA 840, JPN 392, BRA 076, NGA 566). Bolivien hat keinen Hofstede-Wert (frueher faelschlich "
                "die Werte von Bosnien). Die Kuerzel der Datei sind keine ISO-Codes. Nichts herunterladen (WebFetch der 6D-Seite ist erlaubt).",
    "EDELMAN": "Zuerst den Leitfaden lesen: read_text mit dem Pfad runs/2026-11-19_1227_sekretaer_edelman_leitfaden/leitfaden.md "
               "(danach leitfaden_belege.md und befunde.md im selben Ordner). Loader: src/ci/loader/edelman.py (read_text). "
               "Wortlaut fuer producer_definition: Zeile 1 der Rohdateien data/raw/edelman/unbekannt/data-edelman-trust-institute(N).csv "
               "(Frage, 9-Punkte-Skala, 'top 4 box, trust'); Belegdatei und Zeile angeben. Der Wert ist der Anteil der Befragten mit Vertrauen "
               "in Prozent; time_period ist das Ausgabejahr (Feldzeit meist im Herbst davor, nur fuer 2025 belegt). Die Gruppen (Alter, "
               "Geschlecht, Einkommen niedrig/mittel/hoch) sind laut Leitfaden nur teilweise definiert: nichts erfinden, Offenes in key_info als Note. "
               "edelman.com antwortet per WebFetch oft mit 403, deshalb nicht dort suchen.",
    "KOF": "Zuerst den Leitfaden lesen: read_text mit dem Pfad runs/2026-11-19_1247_sekretaer_kof_leitfaden/leitfaden.md "
           "(danach leitfaden_belege.md und befunde.md). Loader: src/ci/loader/kof.py (Datei "
           "kof_data_export_2026-05-28_22_06_58.xlsx, Spalten ch.kof.globidx.v2020.<code>.<iso3>, also die kombinierten Indizes ohne _df/_dj). "
           "Pruef im Loader, ob die Spaltennamen 'v2020' die Ausgabe bezeichnen, und sag es in key_info, wenn es offen bleibt. Definitionen aus "
           "data/reference/kof_gygli2019_revisited.txt bzw. kofgi_method.txt und kofgi_2025_variables.txt (falls nur als PDF vorhanden: "
           "pdf_to_text). Skala 1-100, Normierung ueber alle Laender und Jahre.",
    "OWID_CO2": "Zuerst den Leitfaden lesen: read_text mit dem Pfad runs/2026-11-19_1253_sekretaer_owid_co2_leitfaden/leitfaden.md "
                "(danach leitfaden_belege.md und befunde.md). Loader: src/ci/loader/owid/co2.py (laedt die Live-CSV von GitHub, "
                "Spaltenzuordnung in VARIABLES). producer_definition woertlich aus dem OWID-Codebuch "
                "https://raw.githubusercontent.com/owid/co2-data/master/owid-co2-codebook.csv (download_file, Spalte description; "
                "falls der Lauf das Codebuch schon im Referenzordner abgelegt hat, dieses nehmen). Territoriale Emissionen; co2 ohne Landnutzung. "
                "Die geladene Fassung ist nicht dokumentiert (loaded_version leer), das ist bekannt.",
    "GITOC": "Zuerst per sql_query prüfen, welche Jahre (time_period) in der DB stehen, und die passende Index-Ausgabe "
             "verwenden. Bericht 2023 (Kapitel Methodology, Definitionen der Indikatoren): "
             "https://globalinitiative.net/wp-content/uploads/2023/09/Global-organized-crime-index-2023-web-compressed-compressed.pdf "
             "mit download_file laden, pdf_to_text, dann gezielt suchen. Die Originaldaten liegen als CSV im Referenzordner: gitoc_2025_dataset.csv, "
             "gitoc_2023_dataset.csv, gitoc_2021_dataset.csv (aus global_oc_index.xlsx exportiert, eine Zeile je Land). "
             "Länder-Stichprobe gegen diese Dateien (search_text nach dem Ländernamen, read_text), mit Datei und Zeile belegen.",
}


WB_ALL_DEFS = "wb_wdi_all_indicator_defs.json"


def prepare_wb_defs(codes: list[str], thema: str) -> tuple[str | None, list[str]]:
    """Zieht die Definitionen der Paket-Codes aus der großen WDI-Datei in eine kleine Textdatei
    (ohne KI). Spart dem Agenten das Durchblättern von 1,5 MB JSON. Gibt (Dateiname, fehlende Codes)."""
    src = tools.REF_DIR / WB_ALL_DEFS
    if not src.exists():
        return None, codes
    data = json.loads(src.read_text(encoding="utf-8"))
    entries = data[1] if isinstance(data, list) and len(data) > 1 and isinstance(data[1], list) else []
    by_id = {e.get("id"): e for e in entries if isinstance(e, dict)}
    clean = lambda v: " ".join(str(v or "").split())          # Zeilenumbrüche raus, damit Zitate passen
    lines, missing = [f"Auszug aus {WB_ALL_DEFS} (Weltbank-API, alle WDI-Indikatoren) für {thema}", ""], []
    for code in codes:
        e = by_id.get(code.split(":", 1)[1])
        if not e:
            missing.append(code)
            continue
        src_name = e.get("source", {}).get("value", "") if isinstance(e.get("source"), dict) else ""
        topics = ", ".join(t.get("value", "") for t in e.get("topics") or [] if isinstance(t, dict))
        lines += [f"=== {code} ===", f"name: {clean(e.get('name'))}", f"unit: {clean(e.get('unit'))}",
                  f"source: {clean(src_name)}", f"topics: {clean(topics)}",
                  f"sourceNote: {clean(e.get('sourceNote'))}",
                  f"sourceOrganization: {clean(e.get('sourceOrganization'))}", ""]
    name = f"wb_defs_{thema}.txt"
    (tools.REF_DIR / name).write_text("\n".join(lines), encoding="utf-8")
    return name, missing


def codes_in_open_runs() -> set[str]:
    taken = set()
    if not runs.RUNS_ROOT.exists():
        return taken
    for d in runs.RUNS_ROOT.iterdir():
        st = runs.read_status(d) if d.is_dir() else None
        if not st or st.get("status") not in OPEN:
            continue
        for sql in d.glob("*.sql"):
            taken |= {p["code"] for p in decisions.parse_proposals(sql) if p["code"]}
    return taken


def candidates(source: str, domain: str | None) -> list[tuple[str, str]]:
    sql = ("SELECT indicator_code, COALESCE(domain, '') FROM indicator_metadata "
           "WHERE indicator_code LIKE %s AND metadata_reviewed_at IS NULL")
    params = [f"{source}:%"]
    if domain:
        sql += " AND domain = %s"
        params.append(domain)
    sql += " ORDER BY domain NULLS LAST, indicator_code"
    conn = tools.connect()
    try:
        with conn.cursor() as cur:
            cur.execute(sql, params)
            return cur.fetchall()
    finally:
        conn.rollback()
        conn.close()


BELEG_REGEL = (" Belegdateien ausserhalb des Referenzordners (z. B. Loader unter src/ci/loader/, Rohdaten unter data/raw/) "
               "im Beleg mit dem Pfad ab Repo-Wurzel angeben, nicht nur mit dem Dateinamen, sonst findet die Auto-Pruefung sie nicht.")


# Quellen, die sich einen Leitfaden teilen (ein Loader, eine Bezugsdatei) (23.11.2026)
LEITFADEN_ALIAS = {"EI": "owid_energy", "EMBER": "owid_energy", "EIA": "owid_energy",
                   "FAO_LAND": "faostat", "FAO_FOOD": "faostat", "FAO_FOOD_GRP": "faostat"}   # FAOSTAT: ein Leitfaden, 3 Präfixe (01.12.2026)


# Zusätze je Quelle, die zum Leitfaden-Hinweis dazukommen (02.12.2026)
HINTS_EXTRA = {
    "FAO_FOOD": "Die Codes sind seit 19.11. beschrieben, die alte Beschreibung ist veraltet: Die Daten wurden am 01.12.2026 aus der "
                "Ausgabe 23.11.2026 neu geladen (Loader src/ci/loader/fao_food.py, filtert über den Item Code, nicht über den Namen). "
                "Alle Werte tragen obs_status E (FAO-Schätzung, nicht A), Zeitraum 2010-2024, 185 Länder; Seychellen und Nicaragua 2023 "
                "sind Altwerte, fünf Länder fehlen (known_issues, vorher lesen, nicht als neuen Befund melden). "
                "Beschreibung, key_info und reference auf diesen Stand bringen. Für die Länder-Stichprobe die kleine Tabelle "
                "data/reference/fao_kontrolle_fbs_2026-11-23.csv lesen, nicht die ZIP-Datei (über 50 MB).",
    "FAO_FOOD_GRP": "Die Codes sind seit 19.11. beschrieben, die alte Beschreibung ist veraltet: Die Daten wurden am 01.12.2026 aus der "
                    "Ausgabe 23.11.2026 neu geladen (Loader src/ci/loader/fao_food.py, filtert über den Item Code, nicht über den Namen). "
                    "Alle Werte tragen obs_status E (FAO-Schätzung, nicht A), Zeitraum 2010-2024, 185 Länder; Seychellen und Nicaragua 2023 "
                    "sind Altwerte (known_issues, vorher lesen). Die Gruppen überschneiden sich (Cereals enthält Rice, Wheat, Maize; "
                    "Meat enthält Beef, Pork, Poultry, Mutton und Goat), nicht addierbar. Fisch: Item Code 2960, bei der FAO jetzt "
                    "Aquatic Animals, vorher Fish, Seafood. Beschreibung, key_info und reference auf diesen Stand bringen. Für die "
                    "Länder-Stichprobe data/reference/fao_kontrolle_fbs_2026-11-23.csv lesen, nicht die ZIP-Datei (über 50 MB).",
    "FAO_LAND": "Offen sind nur die Waldcodes primary_forest, nat_regen_forest und planted_forest: Im ersten Lauf (01.12.) fehlte der "
                "Definitionstext, die Beschreibung war aus dem Namen abgeleitet und wurde nicht übernommen. Suche die FRA-Definitionen "
                "(Global Forest Resources Assessment 2020, Terms and Definitions, FRA Working Paper 188, fao.org) per Websuche oder "
                "download_file und belege wörtlich mit URL und Zitat. Findest du sie nicht, schreibe das ehrlich als nicht gefunden "
                "und rate die Beschreibung nicht aus dem Namen. FAO_LAND ist am 01.12.2026 neu geladen (Datei 2026-10-01, Flags A/I/X, "
                "siehe known_issues). Für die Länder-Stichprobe data/reference/fao_kontrolle_landuse_2026-10-01.csv lesen, nicht die ZIP-Datei.",
    "IGO": "Achtung, der Befund im Leitfaden vom 25.11. (n_observer immer 0, n_memberships = n_full, nur ccode1 gezählt) ist BEHOBEN: "
           "Der Loader src/ci/loader/igo.py wurde neu gefasst (CI-186) und lädt seit dem 02.12.2026 aus der Länder-Jahr-Datei "
           "data/raw/igo/v3/state_year_formatv3.csv (Codebook 3.0b, data/reference/IGO-Codebook_v3_short-copy.txt S. 6-7), nicht mehr aus der Dyaden-Datei. "
           "n_full = Code 1, n_observer = Codes 2 und 3 (assoziiert und Beobachter), n_memberships = Summe; -9 zählt nicht (Untergrenze). "
           "Historische Staaten sind verworfen (Liste src/ci/gemeinsam/laender/listen/IGO.csv), Deutschland ohne Werte 1955-1989. "
           "Die drei known_issues 'IGO: ...' vorher lesen und nicht als neuen Befund melden. Zahlen bei uns nur per Abfrage in diesem Lauf. "
           "Für die Länder-Stichprobe die Länder-Jahr-Datei lesen (22 MB), nicht die Dyaden-Datei (1,3 GB).",
}


def leitfaden_hint(source: str) -> str:
    """Ohne eigenen HINTS-Eintrag: auf den neuesten Leitfaden-Lauf der Quelle verweisen (19.11.2026)."""
    root = runs.RUNS_ROOT
    name = LEITFADEN_ALIAS.get(source, source.lower())
    # nur regulär beendete Läufe (abgebrochene können einen halben leitfaden.md haben), keine verworfenen (23.11.2026)
    cands = sorted(d for d in root.glob(f"*_sekretaer_{name}_leitfaden")
                   if (d / "leitfaden.md").exists() and (d / "protokoll.md").exists()
                   and "Status: success" in (d / "protokoll.md").read_text(encoding="utf-8")
                   and (runs.read_status(d) or {}).get("status") != "verworfen")
    if not cands:
        print(f"Hinweis: kein HINTS-Eintrag und kein Leitfaden-Lauf fuer {source} gefunden, Auftrag ohne Quellenhinweis.")
        return ""
    rel = cands[-1].relative_to(runs.REPO_ROOT)
    print(f"Leitfaden fuer {source}: {rel}")
    return (f"Zuerst den Leitfaden lesen: read_text mit dem Pfad {rel}/leitfaden.md, danach leitfaden_belege.md und "
            f"befunde.md im selben Ordner. Dort stehen Loader, Rohdateien, Belege und bekannte Befunde; den Loader unter "
            f"src/ci/loader/ selbst lesen. Was in befunde.md schon steht, nicht erneut untersuchen.")


def task_for(source: str, codes: list[str], nr: int, defs_file: str | None = None,
             missing: list[str] | None = None) -> str:
    if defs_file:
        hint = (f"Die Definitionen dieses Pakets stehen gesammelt in {defs_file} (Referenzordner, ein Block pro "
                f"Code). Lies diese Datei mit read_text vollständig und belege mit ihr (Datei und Zeile). "
                f"Die große Datei {WB_ALL_DEFS} nicht durchsuchen.")
        if missing:
            hint += (f" Nicht darin enthalten sind: {', '.join(missing)}; dafür einzeln "
                     f"https://api.worldbank.org/v2/indicator/<CODE>?format=json mit download_file holen.")
    else:
        hint = (HINTS.get(source) or leitfaden_hint(source)) + " " + HINTS_EXTRA.get(source, "")
    hint += BELEG_REGEL
    return (f"{source} Metadaten v3, Paket {nr}: Beschreibe genau diese {len(codes)} Indikatoren "
            f"(keine anderen): {', '.join(codes)}. {hint} "
            "Schreibe metadata.sql (alle 14 Felder, self_check vor dem Abschluss) und befunde.md mit "
            "Länder-Stichprobe für 2 der Indikatoren. Kein Leitfaden.")


def main() -> None:
    ap = argparse.ArgumentParser(description="Mehrere Sekretär-Pakete nacheinander")
    ap.add_argument("quelle", help="Präfix der Indikator-Codes, z. B. WB")
    ap.add_argument("--domain", help="nur diese Domain")
    ap.add_argument("--paket", type=int, default=40, help="Indikatoren pro Lauf (Standard 40)")
    ap.add_argument("--anzahl", type=int, default=1, help="Wie viele Pakete nacheinander (Standard 1)")
    ap.add_argument("--budget", type=float, default=4.0, help="Höchstbudget je Lauf in USD")
    ap.add_argument("--max-turns", type=int, default=150)
    ap.add_argument("--vorschau", action="store_true", help="nur anzeigen, nichts starten")
    ap.add_argument("--model", default="sonnet", help="Modell, Standard sonnet (Entscheidung 14.11., #126); z. B. opus")
    a = ap.parse_args()

    src = a.quelle.upper()
    taken = codes_in_open_runs()
    rows = [(c, d) for c, d in candidates(src, a.domain) if c not in taken and c not in SKIP]
    packets = [rows[i:i + a.paket] for i in range(0, len(rows), a.paket)][:a.anzahl]

    print(f"{src}: {len(rows)} Indikatoren offen (ohne {len(taken)} in offenen Läufen, ohne {sorted(SKIP)})")
    for i, p in enumerate(packets, 1):
        doms = sorted({d or '(ohne)' for _, d in p})
        print(f"  Paket {i}: {len(p)} Indikatoren, {p[0][0]} … {p[-1][0]}  [{', '.join(doms)}]")
    if a.vorschau or not packets:
        return

    start = datetime.now()
    done = []
    for i, p in enumerate(packets, 1):
        codes = [c for c, _ in p]
        thema = f"{src.lower()}_batch_{start:%H%M}_{i}"
        print(f"\n{'#' * 60}\nPaket {i}/{len(packets)} startet ({len(codes)} Indikatoren)\n{'#' * 60}")
        defs_file, missing = prepare_wb_defs(codes, thema) if src == "WB" else (None, [])
        if defs_file and len(missing) > len(codes) / 2:
            print(f"Achtung: {len(missing)} von {len(codes)} Codes nicht in {WB_ALL_DEFS} gefunden, "
                  "Vorbereitung wird nicht genutzt (bisheriger Weg).")
            defs_file, missing = None, []
        if defs_file:
            print(f"Definitionen vorbereitet: {defs_file} ({len(codes) - len(missing)} von {len(codes)})")
        res = asyncio.run(secretary.main(task_for(src, codes, i, defs_file, missing), thema, a.budget,
                                         a.max_turns, a.model))
        done.append(res)
        if res.get("subtype") != "success":
            print(f"\nPaket {i} endete mit „{res.get('subtype')}“. Ich höre hier auf, damit nichts doppelt läuft.")
            break

    print(f"\n{'=' * 60}\nFertig nach {(datetime.now() - start).seconds // 60} min.")
    for r in done:
        p = r.get("pruefung") or [{}]
        c = p[0] if p else {}
        cost = f"{r['kosten']:.2f} USD" if r.get("kosten") is not None else "?"
        print(f"  {r['run_dir'].name}: {r.get('subtype')}, {cost}, "
              f"✅ {c.get('OK', 0)}  ⚠️  {c.get('ANSEHEN', 0)}  ❌ {c.get('FEHLER', 0)}")
    print("Weiter mit:  python3 -m ci.agent.status   (dann review.py und apply.py je Lauf)")
    if any(r.get("subtype") != "success" for r in done):
        sys.exit("Mindestens ein Lauf endete nicht regulär (siehe oben, status.py zeigt ABGEBROCHEN). Exit-Code 1.")


if __name__ == "__main__":
    if len(sys.argv) < 2:
        sys.exit(__doc__)
    main()
