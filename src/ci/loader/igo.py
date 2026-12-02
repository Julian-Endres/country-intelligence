"""
igo.py — COW Intergovernmental Organizations (IGO) v3.0, Mitgliedschaften je Land und Jahr
===========================================================================================
Quelle:  Pevehouse, Nordstrom, McManus, Jamison (2020), COW IGO Data v3.0
Datei:   data/raw/igo/v3/state_year_formatv3.csv  (Länder-Jahr-Datei, Codebook Version 3.0b,
         data/reference/IGO-Codebook_v3_short-copy.txt S. 6–7; laut Codebook 15.560 Zeilen, 535 Spalten)
Ziel:    indicators, Codes IGO:n_full, IGO:n_observer, IGO:n_memberships (source_id aus sources.short_code = 'IGO')

Aufruf (Shell, Repo-Wurzel, venv aktiv)
---------------------------------------
  python -m ci.loader.igo
      Trockenlauf (Standard): liest die Datei, prüft, vergleicht mit der DB, zeigt die Kontrollländer, schreibt NICHTS
  python -m ci.loader.igo --schreiben
      schreibt in die DB (alles oder nichts, eine Transaktion), frischt indicator_coverage auf

Neufassung CI-186 (Entwurf Claude 02.12.2026, von Julian zu prüfen)
-------------------------------------------------------------------
Der alte Loader las die DYADEN-Datei (dyadic_formatv3.csv). Dort steht je Länderpaar nur die gemeinsame
VOLLE Mitgliedschaft (Codebook 3.0c: 1 = joint full membership); assoziierte Mitglieder und Beobachter
fehlen ganz. Dazu zählte er nur ccode1, und im Paar gilt immer ccode1 < ccode2 (Befund 25.11.).
Folge: n_observer überall 0, n_memberships = n_full, Länder mit hohen COW-Codes zu niedrig oder gar nicht gezählt.

Regeln
------
- Werte je IGO-Spalte laut Codebook 3.0b: 0 keine Mitgliedschaft, 1 voll, 2 assoziiert, 3 Beobachter,
  -9 fehlende Angabe, -1 IGO besteht nicht. Jeder andere Wert → Abbruch.
- IGO:n_full = Anzahl 1 · IGO:n_observer = Anzahl 2 und 3 (Name in den Metadaten: „observer/associate") ·
  IGO:n_memberships = Summe aus beiden.
- -9 zählt nicht mit; das Land-Jahr bekommt trotzdem einen Wert (Untergrenze, known_issue). Ein Land-Jahr,
  in dem JEDE bestehende IGO -9 trägt, bekommt keinen Wert (keine Angabe ist nicht 0). Beides steht im Log.
- Länder NUR über src/ci/gemeinsam/laender/zuordnung.py (art="cow"): exakter COW-Code aus countries oder Liste
  src/ci/gemeinsam/laender/listen/IGO.csv. Unbekannter Code → Abbruch mit Liste.
- Genau ein Wert je Land, Code und Jahr; ein Land je Jahr nur aus einem COW-Code.
- ON CONFLICT … DO UPDATE nur bei echter Änderung; gezählt: neu / geändert / unverändert.
- Werte in der DB, die die Datei nicht liefert, löscht der Loader NICHT, er meldet sie.
- Quelle und Metadaten legt der Loader nicht an. Fehlen sie, bricht er ab.
"""

import argparse
import datetime as dt
import hashlib
import logging
import os
import sys
from collections import Counter
from pathlib import Path

import pandas as pd
import psycopg2
from dotenv import load_dotenv
from psycopg2.extras import execute_values

from ci.gemeinsam.laender.zuordnung import LaenderFehler, Zuordnung
from ci.gemeinsam.pfade import rohdatei

load_dotenv()
logging.basicConfig(level=logging.INFO, format="%(asctime)s %(levelname)s %(message)s")
log = logging.getLogger("igo")

RAW_FILE = rohdatei("igo", "state_year_formatv3.csv")
SOURCE_CODE = "IGO"
CODES = ("IGO:n_full", "IGO:n_observer", "IGO:n_memberships")
META_SPALTEN = ("ccode", "country", "state", "year", "version")
ERLAUBT = {0, 1, 2, 3, -9, -1}
# Kontrollländer (CLAUDE.md): COW-Code → ISO3, Jahre für die Stichprobe
KONTROLLE = {255: "DEU", 2: "USA", 740: "JPN", 145: "BOL", 475: "NGA"}
KONTROLL_JAHRE = (1930, 1965, 1990, 2014)


class LadeFehler(Exception):
    pass


def get_conn():
    return psycopg2.connect(
        host=os.getenv("DB_HOST", "localhost"),
        port=os.getenv("DB_PORT", "5432"),
        database=os.getenv("DB_NAME", "country_intelligence"),
        user=os.getenv("DB_USER", "postgres"),
        password=os.getenv("DB_PASSWORD"),
    )


# ─── Datei lesen und prüfen ───────────────────────────────────────────────────

def read_file(pfad: Path) -> tuple[pd.DataFrame, list[str], str]:
    if not pfad.exists() or pfad.stat().st_size == 0:
        raise LadeFehler(f"Datei fehlt oder ist leer: {pfad}")
    sha = hashlib.sha256(pfad.read_bytes()).hexdigest()[:16]
    df = pd.read_csv(pfad, low_memory=False)
    fehlend = [c for c in ("ccode", "year") if c not in df.columns]
    if fehlend:
        raise LadeFehler(f"Spalten fehlen: {fehlend} (falsche Datei? Erwartet: Länder-Jahr-Datei 3.0b)")
    if {"ccode1", "ccode2"} & set(df.columns):
        raise LadeFehler("Das ist die Dyaden-Datei (ccode1/ccode2). Erwartet: state_year_formatv3.csv")
    igo_cols = [c for c in df.columns if c not in META_SPALTEN]
    if len(igo_cols) < 400:
        raise LadeFehler(f"Nur {len(igo_cols)} IGO-Spalten (Codebook: 530 bei 535 Spalten) – Datei prüfen")
    if df["ccode"].isna().any() or df["year"].isna().any():
        raise LadeFehler(f"Zeilen ohne ccode oder year: {int(df['ccode'].isna().sum())} / {int(df['year'].isna().sum())}")
    dopp = df.duplicated(["ccode", "year"]).sum()
    if dopp:
        raise LadeFehler(f"{dopp} doppelte Land-Jahre (ccode, year) in der Datei")
    werte = df[igo_cols]
    if werte.isna().any().any():
        n = int(werte.isna().sum().sum())
        raise LadeFehler(f"{n} leere Zellen in IGO-Spalten (Codebook kennt keine leeren Zellen)")
    unbekannt = set(pd.unique(werte.values.ravel())) - ERLAUBT
    if unbekannt:
        raise LadeFehler(f"Werte außerhalb des Codebooks {sorted(ERLAUBT)}: {sorted(unbekannt)[:20]}")
    return df, igo_cols, sha


def zaehle(df: pd.DataFrame, igo_cols: list[str]) -> pd.DataFrame:
    """Je Zeile: voll, assoz_beob, fehlend (-9), bestehend (≠ -1). Rein aus der Datei, ohne Länderzuordnung."""
    w = df[igo_cols]
    return pd.DataFrame({
        "ccode": df["ccode"].astype(int),
        "year": df["year"].astype(int),
        "voll": (w == 1).sum(axis=1),
        "assoz_beob": w.isin([2, 3]).sum(axis=1),
        "fehlend": (w == -9).sum(axis=1),
        "bestehend": (w != -1).sum(axis=1),
    })


def parse(z_df: pd.DataFrame, z: Zuordnung) -> tuple[dict, Counter]:
    """→ {(iso_numeric, code, jahr): wert}, Zählbericht."""
    z.pruefe_alle([(c, y) for c, y in zip(z_df["ccode"], z_df["year"])])   # Abbruch mit voller Liste
    out, bericht = {}, Counter()
    for r in z_df.itertuples(index=False):
        iso = z.iso_numeric(r.ccode, r.year)
        if iso is None:
            bericht["land_jahre_verworfen"] += 1
            continue
        if r.bestehend > 0 and r.fehlend == r.bestehend:
            bericht["land_jahre_ohne_angabe"] += 1      # alles -9: kein Wert
            continue
        if r.fehlend:
            bericht["land_jahre_mit_minus9"] += 1
            bericht["zellen_minus9"] += int(r.fehlend)
        for code, wert in (("IGO:n_full", r.voll), ("IGO:n_observer", r.assoz_beob),
                           ("IGO:n_memberships", r.voll + r.assoz_beob)):
            key = (iso, code, str(r.year))
            if key in out:
                raise LadeFehler(f"Doppelt: {key}")
            out[key] = float(wert)
        bericht["land_jahre"] += 1
    z.pruefe_eindeutig()
    if not out:
        raise LadeFehler("0 Werte gelesen")
    bericht["werte"] = len(out)
    return out, bericht


def compare(cur, source_id: int, neu: dict) -> tuple[Counter, list, dict]:
    cur.execute("""SELECT iso_numeric, indicator_code, time_period, value FROM indicators
                   WHERE source_id = %s AND indicator_code = ANY(%s)""", (source_id, list(CODES)))
    alt = {(r[0], r[1], r[2]): r[3] for r in cur.fetchall()}
    c, beispiele = Counter(), []
    for k, w in neu.items():
        if k not in alt:
            c[f"neu_{k[1]}"] += 1
        elif alt[k] is None or abs(alt[k] - w) > 1e-9:
            c[f"geaendert_{k[1]}"] += 1
            if len(beispiele) < 10:
                beispiele.append((k, alt[k], w))
        else:
            c[f"gleich_{k[1]}"] += 1
    nur_db = sorted(set(alt) - set(neu))
    c["nur_in_db"] = len(nur_db)
    c["db_vorher"] = len(alt)
    return c, beispiele + [("nur_in_db", k, alt[k]) for k in nur_db[:15]], alt


def kontrolle(cur, z_df: pd.DataFrame, neu: dict, alt: dict) -> None:
    """Kontrollländer: Datei (ohne Zuordnung, direkt über COW-Code) · neu · DB alt."""
    cur.execute("SELECT iso_code_3, iso_numeric FROM countries WHERE iso_code_3 = ANY(%s)", (list(KONTROLLE.values()),))
    iso = dict(cur.fetchall())
    datei = {(r.ccode, r.year): r for r in z_df.itertuples(index=False)}
    log.info("  Kontrollländer (Datei voll/assoz+beob/-9 · neu n_full/n_observer/n_memberships · DB alt):")
    for cow, iso3 in KONTROLLE.items():
        for jahr in KONTROLL_JAHRE:
            d = datei.get((cow, jahr))
            k = lambda code: (iso.get(iso3), code, str(jahr))
            n = tuple(neu.get(k(c)) for c in CODES)
            a = tuple(alt.get(k(c)) for c in CODES)
            dt_ = f"{d.voll}/{d.assoz_beob}/{d.fehlend}" if d is not None else "keine Zeile"
            log.info(f"    {iso3} {jahr}: Datei {dt_} · neu {n} · alt {a}")


# ─── Hauptlauf ────────────────────────────────────────────────────────────────

def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--schreiben", action="store_true", help="in die DB schreiben (sonst nur Trockenlauf)")
    ap.add_argument("--datei", type=Path, default=RAW_FILE)
    args = ap.parse_args()

    conn = get_conn()
    cur = conn.cursor()
    try:
        cur.execute("SELECT id FROM sources WHERE short_code = %s", (SOURCE_CODE,))
        r = cur.fetchone()
        if not r:
            raise LadeFehler(f"Quelle {SOURCE_CODE} fehlt in sources. Der Loader legt sie nicht an.")
        source_id = r[0]
        cur.execute("SELECT indicator_code, source_id FROM indicator_metadata WHERE indicator_code = ANY(%s)", (list(CODES),))
        meta = dict(cur.fetchall())
        fehlend = [c for c in CODES if c not in meta]
        falsch = [c for c in CODES if c in meta and meta[c] != source_id]
        if fehlend or falsch:
            raise LadeFehler(f"Metadaten fehlen {fehlend} oder zeigen auf andere Quelle {falsch}")
        z = Zuordnung.aus_db(cur, SOURCE_CODE, "cow")

        df, igo_cols, sha = read_file(args.datei)
        log.info(f"=== IGO {'SCHREIBEN' if args.schreiben else 'TROCKEN'} · source_id {source_id} · "
                 f"{args.datei.name} (sha256 {sha}…) · {len(df)} Zeilen · {len(igo_cols)} IGO-Spalten · "
                 f"Jahre {int(df['year'].min())}–{int(df['year'].max())} ===")
        z_df = zaehle(df, igo_cols)
        neu, bericht = parse(z_df, z)
        log.info(f"  Gelesen: {dict(sorted(bericht.items()))}")
        log.info(f"  {z.bericht_text()}")
        vergleich, beispiele, alt = compare(cur, source_id, neu)
        log.info(f"  Vergleich DB: {dict(sorted(vergleich.items()))}")
        for b in beispiele:
            log.info(f"    {b}")
        kontrolle(cur, z_df, neu, alt)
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

    rows = [(iso, code, source_id, jahr, w, "A") for (iso, code, jahr), w in neu.items()]
    res = execute_values(cur, """
        INSERT INTO indicators (iso_numeric, indicator_code, source_id, time_period, value, obs_status)
        VALUES %s
        ON CONFLICT (iso_numeric, indicator_code, source_id, time_period) DO UPDATE
        SET value = EXCLUDED.value, obs_status = EXCLUDED.obs_status, last_updated = CURRENT_TIMESTAMP
        WHERE indicators.value IS DISTINCT FROM EXCLUDED.value
           OR indicators.obs_status IS DISTINCT FROM EXCLUDED.obs_status
        RETURNING (xmax = 0)
    """, rows, page_size=2000, fetch=True)
    n_neu = sum(1 for x in res if x[0])
    n_geaendert = len(res) - n_neu
    n_gleich = len(rows) - len(res)
    cur.execute("UPDATE sources SET loaded_at = %s, loaded_version = %s WHERE id = %s",
                (dt.date.today(), f"IGO v3.0 state_year sha256:{sha}", source_id))   # varchar(50)
    conn.commit()
    cur.execute("REFRESH MATERIALIZED VIEW indicator_coverage")
    conn.commit()
    conn.close()
    log.info(f"=== Geschrieben: {n_neu} neu, {n_geaendert} geändert, {n_gleich} unverändert. "
             f"sources.loaded_at/loaded_version gesetzt, indicator_coverage aufgefrischt. ===")


if __name__ == "__main__":
    main()
