"""
fao_land.py — FAOSTAT Land Use (Datensatz RL), Werte nach indicators
=====================================================================
ENTWURF (Claude, 01.12.2026). Ersetzt den alten Loader (Mai 2026, in der Git-Historie).

Datei:   data/raw/fao_land/<version>/Inputs_LandUse_E_All_Data_Normalized.zip (Version in quellen.csv),
         darin Inputs_LandUse_E_All_Data_(Normalized).csv, UTF-8.
         Download: https://fenixservices.fao.org/faostat/static/bulkdownloads/Inputs_LandUse_E_All_Data_(Normalized).zip
Ziel:    indicators, 13 Codes FAO_LAND:* (source_id aus sources.short_code = 'FAO_LAND'),
         Element "Area" in 1000 ha, time_period = Jahr.

Aufruf (Shell, Repo-Wurzel, venv aktiv)
---------------------------------------
  python3 -m ci.loader.fao_land                      Trockenlauf, schreibt NICHTS
  python3 -m ci.loader.fao_land --liste DATEI.csv    Trockenlauf + jede Abweichung neu gegen alt als CSV
  python3 -m ci.loader.fao_land --schreiben          schreibt (eine Transaktion)

Warum neu (Abgleich 30.11.2026, reports/fao/): Der alte Loader schrieb mit DO NOTHING und übernahm
deshalb keine Revision der FAO (29.553 von 134.130 Werten veraltet, meist FAO-Schätzungen mit Flag I).
Er setzte obs_status überall 'A', filterte Aggregate und historische Einheiten still über countries
und las die Datei als latin-1 (sie ist UTF-8).

Neu: Länder-Modul mit art="m49" und Liste FAOSTAT.csv (Aggregate und historische Einheiten werden
mit Grund verworfen, Unbekanntes bricht ab). obs_status = FAO-Flag wie geliefert (P18: A, E, I, X).
DO UPDATE nur bei Änderung (P12, P13). Werte, die nur in der DB stehen, werden gemeldet, nie gelöscht (P14).
Metadaten legt der Loader nicht an (P15).
"""

import argparse
import csv
import datetime as dt
import hashlib
import io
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
log = logging.getLogger("fao_land")

RAW_FILE = rohdatei("fao_land", "Inputs_LandUse_E_All_Data_Normalized.zip")
CSV_IN_ZIP = "Inputs_LandUse_E_All_Data_(Normalized).csv"
SOURCE_CODE = "FAO_LAND"
LISTE = "FAOSTAT"            # Länderliste für alle FAOSTAT-Datensätze (gleiche Area-Codes)
ELEMENT = "Area"
EINHEIT = "1000 ha"
FLAGS = {"A", "E", "I", "X"}  # laut Inputs_LandUse_E_Flags.csv; L = Wert fehlt (kein Value)
ITEMS = {
    "Country area": "FAO_LAND:country_area",
    "Land area": "FAO_LAND:land_area",
    "Agricultural land": "FAO_LAND:agricultural_land",
    "Cropland": "FAO_LAND:cropland",
    "Arable land": "FAO_LAND:arable_land",
    "Permanent crops": "FAO_LAND:permanent_crops",
    "Permanent meadows and pastures": "FAO_LAND:pastures",
    "Forest land": "FAO_LAND:forest_land",
    "Primary Forest": "FAO_LAND:primary_forest",
    "Naturally regenerating forest": "FAO_LAND:nat_regen_forest",
    "Planted Forest": "FAO_LAND:planted_forest",
    "Other land": "FAO_LAND:other_land",
    "Inland waters": "FAO_LAND:inland_waters",
}
CODES = sorted(ITEMS.values())
SPALTEN = ["Area Code (M49)", "Area", "Item", "Element", "Year", "Unit", "Value", "Flag"]
KONTROLLE = {"068": "BOL", "276": "DEU", "840": "USA", "392": "JPN", "566": "NGA"}


class LadeFehler(Exception):
    pass


def get_conn():
    return psycopg2.connect(
        host=os.getenv("DB_HOST", "localhost"), port=os.getenv("DB_PORT", "5432"),
        database=os.getenv("DB_NAME", "country_intelligence"),
        user=os.getenv("DB_USER", "postgres"), password=os.getenv("DB_PASSWORD"),
    )


def read_file(pfad: Path) -> tuple[pd.DataFrame, str]:
    if not pfad.exists() or pfad.stat().st_size == 0:
        raise LadeFehler(f"Datei fehlt oder ist leer: {pfad}")
    roh = pfad.read_bytes()
    sha = hashlib.sha256(roh).hexdigest()[:16]
    with zipfile.ZipFile(io.BytesIO(roh)) as z:
        if CSV_IN_ZIP not in z.namelist():
            raise LadeFehler(f"{CSV_IN_ZIP} fehlt im Zip (Inhalt: {z.namelist()})")
        df = pd.read_csv(z.open(CSV_IN_ZIP), encoding="utf-8", dtype={"Area Code (M49)": str, "Flag": str},
                         low_memory=False)
    fehlt = [c for c in SPALTEN if c not in df.columns]
    if fehlt:
        raise LadeFehler(f"Spalten fehlen: {fehlt}")
    return df, sha


def parse(df: pd.DataFrame, z: Zuordnung) -> tuple[dict, Counter]:
    bericht = Counter()
    fehlende_items = sorted(set(ITEMS) - set(df["Item"]))
    if fehlende_items:
        raise LadeFehler(f"Items fehlen in der Datei (umbenannt?): {fehlende_items}")
    df = df[df["Item"].isin(ITEMS) & (df["Element"] == ELEMENT)].copy()
    bericht["zeilen_auswahl"] = len(df)
    einheiten = sorted(df["Unit"].dropna().unique())
    if einheiten != [EINHEIT]:
        raise LadeFehler(f"Einheit nicht nur {EINHEIT!r}: {einheiten}")
    df["m49"] = df["Area Code (M49)"].str.replace("'", "", regex=False).str.strip()
    df["jahr"] = df["Year"].astype(int)
    paare = list(zip(df["m49"], df["jahr"]))
    z.pruefe_alle(paare)
    out, kaputt, doppelt = {}, [], []
    for m49, jahr, item, wert, flag in zip(df["m49"], df["jahr"], df["Item"], df["Value"], df["Flag"]):
        iso = z.iso_numeric(m49, jahr)
        if iso is None:
            bericht["verworfen"] += 1
            continue
        if pd.isna(wert):
            bericht[f"ohne_wert_flag_{flag}"] += 1
            continue
        flag = "A" if pd.isna(flag) else str(flag).strip()
        if flag not in FLAGS:
            kaputt.append((m49, jahr, item, wert, f"Flag {flag!r}"))
            continue
        w = float(wert)
        if w < 0:
            kaputt.append((m49, jahr, item, wert, "negativ"))
            continue
        key = (iso, ITEMS[item], str(jahr))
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
    bericht["werte"] = len(out)
    jahre = sorted({int(k[2]) for k in out})
    bericht[f"jahre_{jahre[0]}_{jahre[-1]}"] = len(jahre)
    return out, bericht


def compare(cur, source_id: int, neu: dict) -> tuple[Counter, list]:
    """Neu gegen alt je Wert. 'geaendert' = Wert anders, 'nur_status' = Wert gleich, obs_status anders."""
    cur.execute("""SELECT iso_numeric, indicator_code, time_period, value, obs_status FROM indicators
                   WHERE source_id = %s AND indicator_code = ANY(%s)""", (source_id, CODES))
    alt = {(r[0], r[1], r[2]): (r[3], (r[4] or "").strip()) for r in cur.fetchall()}
    c, liste = Counter(), []
    for k, (w, f) in neu.items():
        if k not in alt:
            art = "neu"
        elif abs(alt[k][0] - w) > 1e-9:
            art = "geaendert"
        elif alt[k][1] != f:
            art = "nur_status"
        else:
            art = "gleich"
        c[art] += 1
        if k[0] in KONTROLLE:
            c[f"kontrolle_{KONTROLLE[k[0]]}_{art}"] += 1
        if art != "gleich":
            a = alt.get(k, (None, None))
            liste.append((*k, art, a[0], w, a[1], f))
    for k in sorted(set(alt) - set(neu)):
        c["nur_in_db"] += 1
        liste.append((*k, "nur_in_db", alt[k][0], None, alt[k][1], None))
    c["db_vorher"] = len(alt)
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
        cur.execute("SELECT id FROM sources WHERE short_code = %s", (SOURCE_CODE,))
        r = cur.fetchone()
        if not r:
            raise LadeFehler(f"Quelle {SOURCE_CODE} fehlt in sources.")
        source_id = r[0]
        cur.execute("SELECT indicator_code, source_id FROM indicator_metadata WHERE indicator_code = ANY(%s)", (CODES,))
        meta = dict(cur.fetchall())
        fehlend = [c for c in CODES if c not in meta]
        falsch = [c for c in CODES if c in meta and meta[c] != source_id]
        if fehlend or falsch:
            raise LadeFehler(f"Metadaten fehlen {fehlend} oder zeigen auf andere Quelle {falsch}")
        z = Zuordnung.aus_db(cur, LISTE, "m49")
        df, sha = read_file(args.datei)
        log.info(f"=== FAO_LAND {'SCHREIBEN' if args.schreiben else 'TROCKEN'} · source_id {source_id} · "
                 f"{args.datei.name} (sha256 {sha}…) ===")
        version_text = f"FAOSTAT RL {quellen()['fao_land']['version']} sha256:{sha}"
        cur.execute("""SELECT character_maximum_length FROM information_schema.columns
                       WHERE table_name = 'sources' AND column_name = 'loaded_version'""")
        laenge = (cur.fetchone() or [None])[0]
        if laenge is not None and len(version_text) > laenge:
            raise LadeFehler(f"loaded_version {version_text!r} hat {len(version_text)} Zeichen, Spalte erlaubt {laenge}")
        neu, bericht = parse(df, z)
        log.info(f"  Gelesen: {dict(sorted(bericht.items()))}")
        log.info(f"  {z.bericht_text()}")
        vergleich, liste = compare(cur, source_id, neu)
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
    rows = [(iso, code, source_id, jahr, w, f) for (iso, code, jahr), (w, f) in neu.items()]
    try:
        res = schreibe(cur, rows, source_id, version_text)
        conn.commit()
    except Exception as e:
        conn.rollback()
        conn.close()
        log.error(f"FEHLER beim Schreiben: {e!r}")
        log.error("=== ROLLBACK: Es wurde NICHTS geschrieben. ===")
        sys.exit(1)
    cur.execute("REFRESH MATERIALIZED VIEW indicator_coverage")
    conn.commit()
    conn.close()
    n_neu = sum(1 for x in res if x[0])
    log.info(f"=== Geschrieben: {n_neu} neu, {len(res) - n_neu} geändert, {len(rows) - len(res)} unverändert. ===")


def schreibe(cur, rows: list, source_id: int, version_text: str) -> list:
    """Eine Transaktion: Werte (DO UPDATE nur bei Änderung, P13) und loaded_version. Commit macht main()."""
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
