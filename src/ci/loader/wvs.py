"""
wvs.py — World Values Survey, Zeitreihe 1981–2022 v5.0 (Individualdaten → Land und Erhebungsjahr)
==================================================================================================
ENTWURF CI-160 (Claude, 29.11.2026). Ersetzt den alten Ladeweg (ungewichtet, DO NOTHING, iso3 direkt).

Quelle:  World Values Survey Association, „WVS Time Series 1981–2022" v5.0
Datei:   data/raw/wvs/v5_0/WVS_Time_Series_1981-2022_csv_v5_0.csv (Individualdaten, 1,38 GB)
Ziel:    indicators, 19 Codes WVS:* (source_id aus sources.short_code = 'WVS')

Aufruf (Shell, Repo-Wurzel, venv aktiv)
---------------------------------------
  python -m ci.loader.wvs               Trockenlauf mit Vergleich gegen die DB, schreibt NICHTS
  python -m ci.loader.wvs --schreiben   schreibt (eine Transaktion)
  python -m ci.loader.wvs --ohne-db     nur Datei lesen und aggregieren (Test ohne DB, Kontrollländer)

Regeln (Neufassung CI-160)
--------------------------
- Gewicht S017 (Original-Gewicht des Landes, gleicht Alter, Geschlecht usw. innerhalb des Landes aus;
  data/reference/wvs_weight_page.txt). Für Ländermittel reicht S017, die equilibrierten Gewichte
  S018/S019 sind innerhalb eines Landes proportional dazu.
- Antwortcodes < 0 sind fehlende Werte (-1 weiß nicht, -2 keine Antwort, -3 trifft nicht zu,
  -4 nicht gefragt, -5 fehlt). Ein Code außerhalb der erlaubten Skala → Abbruch.
- Je Code eine Art:
    mittel    gewichteter Mittelwert der Antwortcodes (Skalen 1–4 und 1–10, Faktorwerte)
    anteil:K  gewichteter Anteil der Antwort K in Prozent (A165, F034: Ja/Nein- und Kategorie-Fragen,
              deren Code-Mittel nicht lesbar ist)
- Faktorwerte (tradrat5, TradAgg, SurvSAgg) haben keine Missing-Codes; leer = fehlt, negative Werte
  sind echte Werte (SurvSAgg bis −5,66).
- D006 und D019 werden NICHT mehr geladen: in der Datei nur 0/1-codiert, nur 1981–2004, Bedeutung
  von 1 nicht belegt. Die Fragen aus Wave 7 liegen vermutlich in D059/D060 (1–4, 1995–2023);
  das prüft erst das Codebook (CI-160). Vorhandene DB-Werte meldet der Trockenlauf, er löscht sie nicht.
- Zeitbezug = S020 (Erhebungsjahr der Person). Kolumbien Welle 3 verteilt sich auf 1997 und 1998
  (je eine halbe Stichprobe), wie bisher.
- Länder nur über src/ci/gemeinsam/laender/zuordnung.py (COUNTRY_ALPHA = ISO3, Liste listen/WVS.csv).
  Unbekannter Code → Abbruch.
- ON CONFLICT … DO UPDATE nur bei echter Änderung; gezählt: neu / geändert / unverändert.
- Werte in der DB, die der neue Ladeweg nicht liefert, löscht der Loader NICHT, er meldet sie.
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
from dotenv import load_dotenv

from ci.gemeinsam.laender.zuordnung import LaenderFehler, Zuordnung
from ci.gemeinsam.pfade import rohdatei

load_dotenv()
logging.basicConfig(level=logging.INFO, format="%(asctime)s %(levelname)s %(message)s")
log = logging.getLogger("wvs")

RAW_FILE = rohdatei("wvs", "WVS_Time_Series_1981-2022_csv_v5_0.csv")
SOURCE_CODE = "WVS"
LAND, JAHR, GEWICHT = "COUNTRY_ALPHA", "S020", "S017"
CHUNK = 50_000
RUNDEN = 6
KONTROLLE = ("BOL", "DEU", "USA", "JPN", "NGA")
CODES_ALT_NICHT_MEHR = ("WVS:D006", "WVS:D019")

# Spalte → (indicator_code, Art, erlaubte Codes (min, max) oder None für Faktorwerte)
VARIABLEN = {
    "A001":     ("WVS:A001",     "mittel",   (1, 4)),
    "A002":     ("WVS:A002",     "mittel",   (1, 4)),
    "A006":     ("WVS:A006",     "mittel",   (1, 4)),
    "A008":     ("WVS:A008",     "mittel",   (1, 4)),
    "A165":     ("WVS:A165",     "anteil:1", (1, 2)),   # 1 = Most people can be trusted
    "E035":     ("WVS:E035",     "mittel",   (1, 10)),
    "E069_01":  ("WVS:E069_01",  "mittel",   (1, 4)),
    "E069_02":  ("WVS:E069_02",  "mittel",   (1, 4)),
    "E069_07":  ("WVS:E069_07",  "mittel",   (1, 4)),
    "E069_11":  ("WVS:E069_11",  "mittel",   (1, 4)),
    "E069_12":  ("WVS:E069_12",  "mittel",   (1, 4)),
    "F034":     ("WVS:F034",     "anteil:1", (1, 3)),   # 1 = A religious person
    "F063":     ("WVS:F063",     "mittel",   (1, 10)),
    "F118":     ("WVS:F118",     "mittel",   (1, 10)),
    "F120":     ("WVS:F120",     "mittel",   (1, 10)),
    "F121":     ("WVS:F121",     "mittel",   (1, 10)),
    "tradrat5": ("WVS:tradrat5", "mittel",   None),
    "TradAgg":  ("WVS:tradagg",  "mittel",   None),
    "SurvSAgg": ("WVS:survsagg", "mittel",   None),
}
CODES = tuple(v[0] for v in VARIABLEN.values())


class LadeFehler(Exception):
    pass


def get_conn():
    import psycopg2
    return psycopg2.connect(
        host=os.getenv("DB_HOST", "localhost"),
        port=os.getenv("DB_PORT", "5432"),
        database=os.getenv("DB_NAME", "country_intelligence"),
        user=os.getenv("DB_USER", "postgres"),
        password=os.getenv("DB_PASSWORD"),
    )


VERSION_MAX = 50   # sources.loaded_version ist character varying(50) (sql/schema.sql)


def version_text(sha: str) -> str:
    """Text für sources.loaded_version; zu lang → Abbruch schon im Trockenlauf, nicht erst beim Schreiben."""
    v = f"WVS TS v5.0 csv sha256:{sha} S017"
    if len(v) > VERSION_MAX:
        raise LadeFehler(f"loaded_version {len(v)} Zeichen, erlaubt {VERSION_MAX}: {v}")
    return v


def sha256_kurz(pfad: Path) -> str:
    h = hashlib.sha256()
    with pfad.open("rb") as f:
        for block in iter(lambda: f.read(1 << 24), b""):
            h.update(block)
    return h.hexdigest()[:16]


def aggregiere_block(df: pd.DataFrame, summen: dict, bericht: Counter) -> None:
    """Addiert je (Land, Jahr, Spalte) Gewichtssumme, gewichtete Summe und Fallzahl auf."""
    if df[LAND].isna().any() or df[JAHR].isna().any():
        raise LadeFehler(f"{int(df[LAND].isna().sum())} Zeilen ohne {LAND}, {int(df[JAHR].isna().sum())} ohne {JAHR}")
    w = pd.to_numeric(df[GEWICHT], errors="raise")
    if w.isna().any() or (w <= 0).any():
        raise LadeFehler(f"Gewicht {GEWICHT} fehlt oder ≤ 0 in {int(w.isna().sum() + (w <= 0).sum())} Zeilen")
    jahre = pd.to_numeric(df[JAHR], errors="raise")
    if not (jahre == jahre.round()).all():
        raise LadeFehler(f"{JAHR} nicht ganzzahlig")
    laender = df[LAND].astype(str).str.strip().to_numpy()
    jahre = jahre.astype(int).to_numpy()
    for spalte, (code, art, skala) in VARIABLEN.items():
        x = pd.to_numeric(df[spalte], errors="raise")
        if skala is None:
            gueltig = x.notna()
        else:
            if x.isna().any():
                raise LadeFehler(f"{spalte}: {int(x.isna().sum())} leere Zellen (erwartet: Codes < 0 für fehlend)")
            fehlend = x < 0
            bericht[f"fehlend_{spalte}"] += int(fehlend.sum())
            gueltig = ~fehlend
            lo, hi = skala
            aus = gueltig & ((x < lo) | (x > hi) | (x != x.round()))
            if aus.any():
                raise LadeFehler(f"{spalte}: {int(aus.sum())} Codes außerhalb {lo}–{hi}: "
                                 f"{sorted(x[aus].unique().tolist())[:10]}")
        if art.startswith("anteil:"):
            k = int(art.split(":")[1])
            y = (x == k).astype(float) * 100.0
        else:
            y = x
        teil = pd.DataFrame({"l": laender, "j": jahre, "w": w.to_numpy(), "wy": (w * y).to_numpy(), "n": 1})
        teil = teil[gueltig.to_numpy()]
        for (land, jahr), r in teil.groupby(["l", "j"])[["w", "wy", "n"]].sum().iterrows():
            s = summen.setdefault((land, int(jahr), spalte), [0.0, 0.0, 0])
            s[0] += r["w"]
            s[1] += r["wy"]
            s[2] += int(r["n"])


def lies_datei(pfad: Path) -> tuple[dict, Counter]:
    if not pfad.exists() or pfad.stat().st_size == 0:
        raise LadeFehler(f"Datei fehlt oder ist leer: {pfad}")
    kopf = pd.read_csv(pfad, nrows=0).columns.tolist()
    fehlend = [c for c in [LAND, JAHR, GEWICHT, *VARIABLEN] if c not in kopf]
    if fehlend:
        raise LadeFehler(f"Spalten fehlen: {fehlend}")
    summen, bericht = {}, Counter()
    for block in pd.read_csv(pfad, usecols=[LAND, JAHR, GEWICHT, *VARIABLEN], chunksize=CHUNK,
                             dtype={LAND: str}, low_memory=False):
        bericht["zeilen_datei"] += len(block)
        aggregiere_block(block, summen, bericht)
    if not summen:
        raise LadeFehler("0 Werte gelesen")
    return summen, bericht


def zu_werten(summen: dict, z: Zuordnung | None, bericht: Counter) -> dict:
    """(iso3, jahr, spalte) → Summen  ⇒  (iso_numeric oder iso3, code, jahr) → Wert."""
    paare = sorted({(l, j) for (l, j, _) in summen})
    if z is not None:
        z.pruefe_alle(paare)
    out = {}
    for (land, jahr, spalte), (sw, swy, n) in summen.items():
        iso = z.iso_numeric(land, jahr) if z is not None else land
        if iso is None:
            bericht["verworfen_werte"] += 1
            continue
        code = VARIABLEN[spalte][0]
        # float(): Summen sind numpy-Zahlen; psycopg2 schreibt np.float64 sonst als Text „np.float64(…)“
        out[(iso, code, str(jahr))] = float(round(float(swy) / float(sw), RUNDEN))
        bericht[code] += 1
        if n < 100:
            bericht["werte_unter_100_antworten"] += 1
    if z is not None:
        z.pruefe_eindeutig()
    bericht["werte"] = len(out)
    bericht["land_jahre"] = len(paare)
    return out


def kontrollzeilen(neu: dict, alt: dict | None, iso_zu_i3: dict | None) -> list[str]:
    """Kontrollländer: A008 und F063 je Jahr, neu (und alt, falls DB)."""
    zeilen = []
    for (iso, code, jahr), w in sorted(neu.items(), key=lambda t: (t[0][1], str(t[0][0]), t[0][2])):
        i3 = iso_zu_i3.get(iso, iso) if iso_zu_i3 else iso
        if i3 in KONTROLLE and code in ("WVS:A008", "WVS:F063", "WVS:A165"):
            a = alt.get((iso, code, jahr)) if alt is not None else None
            zeilen.append(f"{i3} {code} {jahr}: neu {w:.3f}" + (f" · alt {a:.3f}" if a is not None else ""))
    return zeilen


def vergleiche(cur, source_id: int, neu: dict) -> tuple[Counter, list, dict, dict]:
    cur.execute("""SELECT iso_numeric, indicator_code, time_period, value FROM indicators
                   WHERE source_id = %s AND indicator_code = ANY(%s)""",
                (source_id, list(CODES + CODES_ALT_NICHT_MEHR)))
    alt = {(r[0], r[1], r[2]): r[3] for r in cur.fetchall()}
    cur.execute("SELECT iso_numeric, iso_code_3 FROM countries")
    i3 = dict(cur.fetchall())
    c, bsp = Counter(), []
    for k, w in neu.items():
        if k not in alt:
            c["neu"] += 1
        elif alt[k] is None or abs(alt[k] - w) > 1e-9:
            c["wert_geaendert"] += 1
            c[f"geaendert_{k[1]}"] += 1
            if len(bsp) < 20:
                bsp.append(("geaendert", i3[k[0]], k[1], k[2], alt[k], w))
        else:
            c["gleich"] += 1
    nur_db = sorted(set(alt) - set(neu))
    for k in nur_db:
        c[f"nur_in_db_{k[1]}"] += 1
    c["nur_in_db"] = len(nur_db)
    c["db_vorher"] = len(alt)
    bsp += [("nur_in_db", i3[k[0]], k[1], k[2], alt[k]) for k in nur_db if k[1] not in CODES_ALT_NICHT_MEHR][:20]
    return c, bsp, alt, i3


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    modus = ap.add_mutually_exclusive_group()
    modus.add_argument("--schreiben", action="store_true")
    modus.add_argument("--ohne-db", action="store_true", help="nur Datei aggregieren, keine DB")
    ap.add_argument("--datei", type=Path, default=RAW_FILE)
    args = ap.parse_args()

    if args.ohne_db:
        summen, bericht = lies_datei(args.datei)
        neu = zu_werten(summen, None, bericht)
        log.info(f"=== WVS OHNE DB · {args.datei.name} ===")
        log.info(f"  Gelesen: {dict(sorted(bericht.items()))}")
        for zeile in kontrollzeilen(neu, None, None):
            log.info(f"    {zeile}")
        log.info("=== Ohne DB: nichts verglichen, nichts geschrieben. ===")
        return

    conn = get_conn()
    cur = conn.cursor()
    try:
        cur.execute("SELECT id FROM sources WHERE short_code = %s", (SOURCE_CODE,))
        r = cur.fetchone()
        if not r:
            raise LadeFehler(f"Quelle {SOURCE_CODE} fehlt in sources.")
        source_id = r[0]
        cur.execute("SELECT indicator_code, source_id FROM indicator_metadata WHERE indicator_code = ANY(%s)", (list(CODES),))
        meta = dict(cur.fetchall())
        fehlend = [c for c in CODES if c not in meta]
        falsch = [c for c in CODES if c in meta and meta[c] != source_id]
        if fehlend or falsch:
            raise LadeFehler(f"Metadaten fehlen {fehlend} oder zeigen auf andere Quelle {falsch}")
        z = Zuordnung.aus_db(cur, SOURCE_CODE, "iso3")
        sha = sha256_kurz(args.datei)
        version_text(sha)
        log.info(f"=== WVS {'SCHREIBEN' if args.schreiben else 'TROCKEN'} · source_id {source_id} · "
                 f"{args.datei.name} (sha256 {sha}…) ===")
        summen, bericht = lies_datei(args.datei)
        neu = zu_werten(summen, z, bericht)
        log.info(f"  Gelesen: {dict(sorted(bericht.items()))}")
        log.info(f"  {z.bericht_text()}")
        vergleich, bsp, alt, i3 = vergleiche(cur, source_id, neu)
        log.info(f"  Vergleich DB: {dict(sorted(vergleich.items()))}")
        for b in bsp:
            log.info(f"    {b}")
        log.info("  Kontrollländer (A008, A165, F063):")
        for zeile in kontrollzeilen(neu, alt, i3):
            log.info(f"    {zeile}")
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

    from psycopg2.extras import execute_values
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
                (dt.date.today(), version_text(sha), source_id))
    conn.commit()
    cur.execute("REFRESH MATERIALIZED VIEW indicator_coverage")
    conn.commit()
    conn.close()
    log.info(f"=== Geschrieben: {n_neu} neu, {n_geaendert} geändert, {n_gleich} unverändert. ===")


if __name__ == "__main__":
    main()
