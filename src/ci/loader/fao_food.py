"""
fao_food.py — FAOSTAT Food Balances (Datensatz FBS), Werte nach indicators für FAO_FOOD und FAO_FOOD_GRP
=========================================================================================================
ENTWURF (Claude, 01.12.2026). Ersetzt fao_food.py und fao_food_grp.py vom Mai 2026 (Git-Historie):
eine Rohdatei, ein Ladeweg (Entscheidung 29.11., E5). Die beiden Präfixe bleiben getrennte Quellen
(Entscheidung 24.11.: FAO_FOOD = Gesamtversorgung, FAO_FOOD_GRP = Lebensmittelgruppen).

Datei:   data/raw/fao_food/<version>/fao_food.zip (Version in quellen.csv),
         darin FoodBalanceSheets_E_All_Data_(Normalized).csv, UTF-8, rund 630 MB entpackt.
         Download: https://fenixservices.fao.org/faostat/static/bulkdownloads/FoodBalanceSheets_E_All_Data_(Normalized).zip
Ziel:    FAO_FOOD:*     3 Codes, Item "Grand Total", Elemente kcal, Protein und Fett je Kopf und Tag
         FAO_FOOD_GRP:* 26 Codes, Element "Food supply quantity (kg/capita/yr)" je Lebensmittelgruppe

Aufruf (Shell, Repo-Wurzel, venv aktiv)
---------------------------------------
  python3 -m ci.loader.fao_food                      Trockenlauf, schreibt NICHTS
  python3 -m ci.loader.fao_food --liste DATEI.csv    Trockenlauf + jede Abweichung neu gegen alt als CSV
  python3 -m ci.loader.fao_food --schreiben          schreibt beide Quellen (eine Transaktion)

Warum neu (Abgleich 30.11.2026, reports/fao/): Werte stimmten mit der Datei überein, der Ladeweg hatte
aber dasselbe Muster wie der alte FAO_LAND-Loader: DO NOTHING (keine Revisionen), Aggregate still über
countries gefiltert, latin-1 statt UTF-8, obs_status überall 'A' (die Datei liefert für alle Werte Flag E).
Gefiltert wird über den Item Code der FAO, nicht über den Namen (Fisch heißt seit der Ausgabe vom 23.11.2026
„Aquatic Animals“, Code 2960). Eier und Milch stehen als Gruppe und als Einzelposten in der Datei; geladen wird
nur die Gruppe (Code 2949 und 2948), die Einzelposten haben andere Codes.

Neu: Länder-Modul mit art="m49" und Liste FAOSTAT.csv. obs_status = FAO-Flag wie geliefert (P18).
DO UPDATE nur bei Änderung (P12, P13). Nichts wird gelöscht (P14). Metadaten legt der Loader nicht an (P15).
"""

import argparse
import csv
import datetime as dt
import hashlib
import logging
import os
import sys
import zipfile
from collections import Counter
from pathlib import Path

import pandas as pd
import psycopg2
from dotenv import load_dotenv
from psycopg2.extras import execute_values

from ci.gemeinsam.laender.zuordnung import LaenderFehler, Zuordnung
from ci.gemeinsam.pfade import quellen, rohdatei

load_dotenv()
logging.basicConfig(level=logging.INFO, format="%(asctime)s %(levelname)s %(message)s")
log = logging.getLogger("fao_food")

RAW_FILE = rohdatei("fao_food", "fao_food.zip")
CSV_IN_ZIP = "FoodBalanceSheets_E_All_Data_(Normalized).csv"
LISTE = "FAOSTAT"
FLAGS = {"A", "E", "I", "X"}
SPALTEN = ["Area Code (M49)", "Area", "Item Code", "Item", "Element", "Unit", "Year", "Value", "Flag"]
TOTAL_ITEM_CODE = 2901
KONTROLLE = {"068": "BOL", "276": "DEU", "840": "USA", "392": "JPN", "566": "NGA"}

# FAO_FOOD: Item "Grand Total", Element → (Code, Einheit in der Datei)
TOTAL_ITEM = "Grand Total"
TOTAL = {
    "Food supply (kcal/capita/day)": ("FAO_FOOD:kcal_per_capita", "kcal/cap/d"),
    "Protein supply quantity (g/capita/day)": ("FAO_FOOD:protein_per_capita", "g/cap/d"),
    "Fat supply quantity (g/capita/day)": ("FAO_FOOD:fat_per_capita", "g/cap/d"),
}
# FAO_FOOD_GRP: Element fest, Item → Code
GRP_ELEMENT = "Food supply quantity (kg/capita/yr)"
GRP_UNIT = "kg/cap"
# Item Code der FAO → (Code, Name zuletzt gesehen). Gefiltert wird über den Item Code: Namen ändern sich
# zwischen Ausgaben (Fish, Seafood → Aquatic Animals, Ausgabe 23.11.2026), die Codes nicht (geprüft 01.12.2026).
GRP = {
    2905: ("FAO_FOOD_GRP:cereals", "Cereals - Excluding Beer"),
    2807: ("FAO_FOOD_GRP:rice", "Rice and products"),
    2511: ("FAO_FOOD_GRP:wheat", "Wheat and products"),
    2514: ("FAO_FOOD_GRP:maize", "Maize and products"),
    2907: ("FAO_FOOD_GRP:starchy_roots", "Starchy Roots"),
    2531: ("FAO_FOOD_GRP:potatoes", "Potatoes and products"),
    2943: ("FAO_FOOD_GRP:meat", "Meat"),
    2731: ("FAO_FOOD_GRP:beef", "Bovine Meat"),
    2733: ("FAO_FOOD_GRP:pork", "Pigmeat"),
    2734: ("FAO_FOOD_GRP:poultry", "Poultry Meat"),
    2732: ("FAO_FOOD_GRP:mutton_goat", "Mutton & Goat Meat"),
    2960: ("FAO_FOOD_GRP:fish", "Fish, Seafood"),
    2949: ("FAO_FOOD_GRP:eggs", "Eggs"),
    2948: ("FAO_FOOD_GRP:milk", "Milk - Excluding Butter"),
    2918: ("FAO_FOOD_GRP:vegetables", "Vegetables"),
    2919: ("FAO_FOOD_GRP:fruits", "Fruits - Excluding Wine"),
    2911: ("FAO_FOOD_GRP:pulses", "Pulses"),
    2909: ("FAO_FOOD_GRP:sugar", "Sugar & Sweeteners"),
    2924: ("FAO_FOOD_GRP:alcohol", "Alcoholic Beverages"),
    2655: ("FAO_FOOD_GRP:wine", "Wine"),
    2656: ("FAO_FOOD_GRP:beer", "Beer"),
    2630: ("FAO_FOOD_GRP:coffee", "Coffee and products"),
    2635: ("FAO_FOOD_GRP:tea", "Tea (including mate)"),
    2914: ("FAO_FOOD_GRP:vegetable_oils", "Vegetable Oils"),
    2580: ("FAO_FOOD_GRP:olive_oil", "Olive Oil"),
    2577: ("FAO_FOOD_GRP:palm_oil", "Palm Oil"),
}
QUELLEN = {"FAO_FOOD": sorted(c for c, _ in TOTAL.values()), "FAO_FOOD_GRP": sorted(c for c, _ in GRP.values())}


class LadeFehler(Exception):
    pass


def get_conn():
    return psycopg2.connect(
        host=os.getenv("DB_HOST", "localhost"), port=os.getenv("DB_PORT", "5432"),
        database=os.getenv("DB_NAME", "country_intelligence"),
        user=os.getenv("DB_USER", "postgres"), password=os.getenv("DB_PASSWORD"),
    )


def sha_datei(pfad: Path) -> str:
    h = hashlib.sha256()
    with pfad.open("rb") as f:
        for block in iter(lambda: f.read(1 << 20), b""):
            h.update(block)
    return h.hexdigest()[:16]


def read_file(pfad: Path) -> tuple[pd.DataFrame, str]:
    """Liest nur die benötigten Zeilen (die Datei hat rund 630 MB)."""
    if not pfad.exists() or pfad.stat().st_size == 0:
        raise LadeFehler(f"Datei fehlt oder ist leer: {pfad}")
    sha = sha_datei(pfad)
    teile = []
    with zipfile.ZipFile(pfad) as z:
        if CSV_IN_ZIP not in z.namelist():
            raise LadeFehler(f"{CSV_IN_ZIP} fehlt im Zip (Inhalt: {z.namelist()})")
        kopf = pd.read_csv(z.open(CSV_IN_ZIP), encoding="utf-8", nrows=0).columns
        fehlt = [c for c in SPALTEN if c not in kopf]
        if fehlt:
            raise LadeFehler(f"Spalten fehlen: {fehlt}")
        for ch in pd.read_csv(z.open(CSV_IN_ZIP), encoding="utf-8", usecols=SPALTEN,
                              dtype={"Area Code (M49)": str, "Flag": str}, chunksize=2_000_000):
            teile.append(ch[((ch["Item Code"] == TOTAL_ITEM_CODE) & ch["Element"].isin(TOTAL))
                            | ((ch["Element"] == GRP_ELEMENT) & ch["Item Code"].isin(GRP))])
    return pd.concat(teile, ignore_index=True), sha


def auswahl(df: pd.DataFrame) -> tuple[pd.DataFrame, Counter]:
    """→ Zeilen mit Spalte code; prüft Items (über den Item Code), Elemente und Einheiten."""
    b = Counter()
    gt = df[df["Item Code"] == TOTAL_ITEM_CODE]
    if set(gt["Item"]) != {TOTAL_ITEM}:
        raise LadeFehler(f"Item Code {TOTAL_ITEM_CODE} heißt nicht {TOTAL_ITEM!r}: {sorted(set(gt['Item']))}")
    grp = df[(df["Element"] == GRP_ELEMENT) & (df["Item Code"] != TOTAL_ITEM_CODE)].copy()
    fehlend = sorted((set(TOTAL) - set(gt["Element"])) | {n for c, (_, n) in GRP.items() if c not in set(grp["Item Code"])})
    if fehlend:
        raise LadeFehler(f"Elemente/Item Codes fehlen in der Datei: {fehlend}")
    tot = gt[gt["Element"].isin(TOTAL)].copy()
    tot["code"] = tot["Element"].map(lambda e: TOTAL[e][0])
    falsch = tot[tot["Unit"] != tot["Element"].map(lambda e: TOTAL[e][1])]
    falsch = pd.concat([falsch, grp[grp["Unit"] != GRP_UNIT]])
    if len(falsch):
        raise LadeFehler(f"Einheit unerwartet: {falsch[['Item', 'Element', 'Unit']].drop_duplicates().values.tolist()[:10]}")
    grp["code"] = grp["Item Code"].map(lambda c: GRP[c][0])
    umbenannt = {(c, n_ist) for c, n_ist in set(zip(grp["Item Code"], grp["Item"])) if n_ist != GRP[c][1]}
    for c, n_ist in sorted(umbenannt):
        log.warning(f"  Item Code {c} heißt jetzt {n_ist!r} (zuletzt gesehen {GRP[c][1]!r})")
    out = pd.concat([tot, grp], ignore_index=True)
    b["zeilen_auswahl"] = len(out)
    b["items_umbenannt"] = len(umbenannt)
    return out, b


def parse(df: pd.DataFrame, z: Zuordnung) -> tuple[dict, Counter]:
    df, bericht = auswahl(df)
    df["m49"] = df["Area Code (M49)"].str.replace("'", "", regex=False).str.strip()
    df["jahr"] = df["Year"].astype(int)
    z.pruefe_alle(list(zip(df["m49"], df["jahr"])))
    out, kaputt, doppelt = {}, [], []
    for m49, jahr, code, wert, flag in zip(df["m49"], df["jahr"], df["code"], df["Value"], df["Flag"]):
        iso = z.iso_numeric(m49, jahr)
        if iso is None:
            bericht["verworfen"] += 1
            continue
        if pd.isna(wert):
            bericht[f"ohne_wert_flag_{flag}"] += 1
            continue
        flag = "A" if pd.isna(flag) else str(flag).strip()
        if flag not in FLAGS:
            kaputt.append((m49, jahr, code, wert, f"Flag {flag!r}"))
            continue
        w = float(wert)
        if w < 0:
            kaputt.append((m49, jahr, code, wert, "negativ"))
            continue
        key = (iso, code, str(jahr))
        if key in out:
            doppelt.append(key)
            continue
        out[key] = (w, flag)
        bericht[f"flag_{flag}"] += 1
    if kaputt:
        raise LadeFehler(f"{len(kaputt)} Werte unzulässig: {kaputt[:10]}")
    if doppelt:
        raise LadeFehler(f"{len(doppelt)} Schlüssel mehrfach: {doppelt[:10]}")
    z.pruefe_eindeutig()
    for q, codes in QUELLEN.items():
        bericht[f"werte_{q}"] = sum(1 for k in out if k[1] in codes)
    jahre = sorted({int(k[2]) for k in out})
    bericht[f"jahre_{jahre[0]}_{jahre[-1]}"] = len(jahre)
    return out, bericht


def compare(cur, ids: dict, neu: dict) -> tuple[Counter, list]:
    """Neu gegen alt je Wert, je Quelle gezählt. 'nur_status' = Wert gleich, obs_status anders."""
    c, liste = Counter(), []
    for q, codes in QUELLEN.items():
        cur.execute("""SELECT iso_numeric, indicator_code, time_period, value, obs_status FROM indicators
                       WHERE source_id = %s AND indicator_code = ANY(%s)""", (ids[q], codes))
        alt = {(r[0], r[1], r[2]): (r[3], (r[4] or "").strip()) for r in cur.fetchall()}
        teil = {k: v for k, v in neu.items() if k[1] in codes}
        for k, (w, f) in teil.items():
            if k not in alt:
                art = "neu"
            elif abs(alt[k][0] - w) > 1e-9:
                art = "geaendert"
            elif alt[k][1] != f:
                art = "nur_status"
            else:
                art = "gleich"
            c[f"{q}_{art}"] += 1
            if k[0] in KONTROLLE:
                c[f"kontrolle_{KONTROLLE[k[0]]}_{art}"] += 1
            if art != "gleich":
                a = alt.get(k, (None, None))
                liste.append((*k, art, a[0], w, a[1], f))
        for k in sorted(set(alt) - set(teil)):
            c[f"{q}_nur_in_db"] += 1
            liste.append((*k, "nur_in_db", alt[k][0], None, alt[k][1], None))
        c[f"{q}_db_vorher"] = len(alt)
    return c, liste


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--schreiben", action="store_true")
    ap.add_argument("--datei", type=Path, default=RAW_FILE)
    ap.add_argument("--liste", type=Path, help="Abweichungen neu gegen alt als CSV (Trockenlauf-Beleg)")
    args = ap.parse_args()
    conn = get_conn()
    cur = conn.cursor()
    try:
        ids = {}
        for q, codes in QUELLEN.items():
            cur.execute("SELECT id FROM sources WHERE short_code = %s", (q,))
            r = cur.fetchone()
            if not r:
                raise LadeFehler(f"Quelle {q} fehlt in sources.")
            ids[q] = r[0]
            cur.execute("SELECT indicator_code, source_id FROM indicator_metadata WHERE indicator_code = ANY(%s)", (codes,))
            meta = dict(cur.fetchall())
            fehlend = [c for c in codes if c not in meta]
            falsch = [c for c in codes if c in meta and meta[c] != ids[q]]
            if fehlend or falsch:
                raise LadeFehler(f"{q}: Metadaten fehlen {fehlend} oder zeigen auf andere Quelle {falsch}")
        z = Zuordnung.aus_db(cur, LISTE, "m49")
        log.info(f"=== FAO_FOOD + FAO_FOOD_GRP {'SCHREIBEN' if args.schreiben else 'TROCKEN'} · source_id {ids} · "
                 f"{args.datei.name} (liest rund 630 MB) ===")
        df, sha = read_file(args.datei)
        version_text = f"FAOSTAT FBS {quellen()['fao_food']['version']} sha256:{sha}"
        cur.execute("""SELECT character_maximum_length FROM information_schema.columns
                       WHERE table_name = 'sources' AND column_name = 'loaded_version'""")
        laenge = (cur.fetchone() or [None])[0]
        if laenge is not None and len(version_text) > laenge:
            raise LadeFehler(f"loaded_version {version_text!r} hat {len(version_text)} Zeichen, Spalte erlaubt {laenge}")
        log.info(f"  Datei sha256 {sha}…")
        neu, bericht = parse(df, z)
        log.info(f"  Gelesen: {dict(sorted(bericht.items()))}")
        log.info(f"  {z.bericht_text()}")
        vergleich, liste = compare(cur, ids, neu)
        log.info(f"  Vergleich DB: {dict(sorted(vergleich.items()))}")
        if args.liste:
            with args.liste.open("w", newline="", encoding="utf-8") as f:
                w = csv.writer(f)
                w.writerow(["iso_numeric", "indicator_code", "time_period", "art",
                            "wert_db", "wert_datei", "status_db", "status_datei"])
                w.writerows(liste)
            log.info(f"  Abweichungen ({len(liste)} Zeilen) → {args.liste}")
    except (LadeFehler, LaenderFehler) as e:
        log.error(f"FEHLER: {e}")
        log.error("=== Es wird NICHTS geschrieben. ===")
        conn.rollback()
        conn.close()
        sys.exit(1)
    if not args.schreiben:
        log.info("=== Trocken: geprüft, nichts geschrieben. Schreiben mit --schreiben. ===")
        conn.rollback()
        conn.close()
        return
    try:
        ergebnis = {}
        for q, codes in QUELLEN.items():
            rows = [(iso, code, ids[q], jahr, w, f) for (iso, code, jahr), (w, f) in neu.items() if code in codes]
            res = schreibe(cur, rows, ids[q], version_text)
            n_neu = sum(1 for x in res if x[0])
            ergebnis[q] = (n_neu, len(res) - n_neu, len(rows) - len(res))
        conn.commit()
    except Exception as e:
        conn.rollback()
        conn.close()
        log.error(f"FEHLER beim Schreiben: {e!r}")
        log.error("=== ROLLBACK: Es wurde NICHTS geschrieben (beide Quellen). ===")
        sys.exit(1)
    cur.execute("REFRESH MATERIALIZED VIEW indicator_coverage")
    conn.commit()
    conn.close()
    for q, (n, g, u) in ergebnis.items():
        log.info(f"=== {q} geschrieben: {n} neu, {g} geändert, {u} unverändert. ===")


def schreibe(cur, rows: list, source_id: int, version_text: str) -> list:
    """Werte einer Quelle (DO UPDATE nur bei Änderung, P13) und loaded_version. Commit macht main()."""
    res = execute_values(cur, """
        INSERT INTO indicators (iso_numeric, indicator_code, source_id, time_period, value, obs_status)
        VALUES %s
        ON CONFLICT (iso_numeric, indicator_code, source_id, time_period) DO UPDATE
        SET value = EXCLUDED.value, obs_status = EXCLUDED.obs_status, last_updated = CURRENT_TIMESTAMP
        WHERE indicators.value IS DISTINCT FROM EXCLUDED.value
           OR indicators.obs_status IS DISTINCT FROM EXCLUDED.obs_status
        RETURNING (xmax = 0)
    """, rows, page_size=5000, fetch=True)
    cur.execute("UPDATE sources SET loaded_at = %s, loaded_version = %s WHERE id = %s",
                (dt.date.today(), version_text, source_id))
    return res


if __name__ == "__main__":
    main()
