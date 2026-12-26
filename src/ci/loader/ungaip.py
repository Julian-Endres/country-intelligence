"""
ungaip.py — UN General Assembly Ideal Points (Bailey, Strezhnev, Voeten), je Land und Jahr
===========================================================================================
Quelle:  Erik Voeten, Anton Strezhnev, Michael Bailey: "United Nations General Assembly Ideal Points",
         Harvard Dataverse doi:10.7910/DVN/LEJUQZ, Version 39 (veröffentlicht 30.07.2026), Lizenz CC0 1.0.
         Methode: Bailey, Strezhnev, Voeten (2017), Journal of Conflict Resolution 61(2), 430–456.
Datei:   data/raw/ungaip/2026-07-30/IdealpointestimatesFP_2026FP.csv (Dataverse-Datei 14098429, abgerufen 11.12.2026),
         Codebook daneben: Codebook_IdealPointEstimates1946-2025.txt, Metadaten: dataverse_metadaten.json
Ziel:    indicators, Codes UNGAIP:IdealPointFP, UNGAIP:Q5FP, UNGAIP:Q95FP, UNGAIP:NVotesFP
         (source_id aus sources.short_code = 'UNGAIP')

Aufruf (Shell, Repo-Wurzel, venv aktiv)
---------------------------------------
  python -m ci.loader.ungaip
      Trockenlauf (Standard): liest die Datei, prüft, vergleicht mit der DB, zeigt die Kontrollländer, schreibt NICHTS
  python -m ci.loader.ungaip --schreiben
      schreibt in die DB (alles oder nichts, eine Transaktion), frischt indicator_coverage auf

Claude 11.12.2026, geladen von Julian 12.12.2026 (45.868 Werte). Vorlage: igo.py (CI-186).

Was die Werte sind
------------------
Ein Ideal Point ist die geschätzte Position eines Landes auf EINER Achse, berechnet aus allen namentlichen
Abstimmungen der Generalversammlung (Bayes-IRT-Modell mit Random Walk). Höher = näher an USA und westlichen
Demokratien, niedriger = näher am Konsens der Entwicklungsländer. Anders als eine Übereinstimmungsquote
(UNVOTE:agree_*) berücksichtigt das Modell, WELCHE Resolutionen zur Abstimmung kamen, und ist über die Jahre
vergleichbar. Die Datei schätzt nur aus Schlussabstimmungen ("final passage", FP), einschließlich gescheiterter.

Codes (Teil nach dem Doppelpunkt = Spaltenname der Quelle; '%' entfernt, Entscheidung 12.12.)
  UNGAIP:IdealPointFP  Mittelwert der Posterior-Verteilung
  UNGAIP:Q5FP          5-%-Quantil  (Spalte "Q5%FP")   } zusammen das 90-%-Glaubwürdigkeitsintervall
  UNGAIP:Q95FP         95-%-Quantil (Spalte "Q95%FP")  }
  UNGAIP:NVotesFP      Zahl der Abstimmungen, an denen das Land im Jahr teilnahm
Nicht geladen: Q0%/Q10%/Q50%/Q90%/Q100% (Q50 ≈ Mittelwert, Rest ohne eigenen Nutzen), session (= Jahr, je
Land-Jahr genau eine), iso3c/Countryname (nur zur Kontrolle der COW-Zuordnung).

Regeln
------
- Länder NUR über src/ci/gemeinsam/laender/zuordnung.py (art="cow"): exakter COW-Code aus countries oder Liste
  src/ci/gemeinsam/laender/listen/UNGAIP.csv. West Germany (COW 260 -> 280) and East Germany (265 -> 278) are loaded
  as historical units since 2026-12-12; only Czechoslovakia (315) and North/South Yemen (678/680) are still rejected
  (rule of 2026-11-15). COW 345 (Jugoslawien/Serbien und Montenegro/Serbien) und 365 (Sowjetunion/Russland)
  sind in der Quelle je EINE Einheit und behalten ihre ganze Reihe (wie IGO, Entscheidung 02.12.).
  Unbekannter Code → Abbruch mit Liste.
- iso3c der Datei wird gegen countries.iso_code_3 des zugeordneten Landes verglichen; Abweichungen stehen
  namentlich im Log (erwartet: 345 YUG/SCG → SRB). Kein Abbruch, die Zuordnung läuft über den COW-Code.
- Pflichtspalten müssen da sein, Werte numerisch und nicht leer, Q5 ≤ IdealPoint ≤ Q95, NVotesFP ≥ 1.
  Sonst Abbruch mit Beispiel.
- Genau ein Wert je Land, Code und Jahr; ein Land je Jahr nur aus einem COW-Code.
- ON CONFLICT … DO UPDATE nur bei echter Änderung; gezählt: neu / geändert / unverändert.
- Werte in der DB, die die Datei nicht liefert, löscht der Loader NICHT, er meldet sie.
- Quelle und Metadaten legt der Loader nicht an (Migration 2026-12-11_ungaip_quelle_metadaten.sql).
  Fehlen sie, bricht er ab.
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
log = logging.getLogger("ungaip")

RAW_FILE = rohdatei("ungaip", "IdealpointestimatesFP_2026FP.csv")
SOURCE_CODE = "UNGAIP"
# Spalte der Quelle → Spalte nach dem Einlesen ('%' ist kein Python-Name) → Code
UMBENENNEN = {"Q5%FP": "Q5FP", "Q95%FP": "Q95FP"}
SPALTEN = {
    "IdealPointFP": "UNGAIP:IdealPointFP",
    "Q5FP": "UNGAIP:Q5FP",
    "Q95FP": "UNGAIP:Q95FP",
    "NVotesFP": "UNGAIP:NVotesFP",
}
CODES = tuple(SPALTEN.values())
PFLICHT = ("ccode", "year", "iso3c", "IdealPointFP", "Q5%FP", "Q95%FP", "NVotesFP")
# Kontrollländer (CLAUDE.md): COW-Code → ISO3; dazu Peru als Fall aus dem Thema USA/China
KONTROLLE = {255: "DEU", 2: "USA", 740: "JPN", 145: "BOL", 475: "NGA", 135: "PER"}
KONTROLL_JAHRE = (1980, 1990, 2010, 2024, 2025)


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

def read_file(pfad: Path) -> tuple[pd.DataFrame, str]:
    if not pfad.exists() or pfad.stat().st_size == 0:
        raise LadeFehler(f"Datei fehlt oder ist leer: {pfad}")
    sha = hashlib.sha256(pfad.read_bytes()).hexdigest()[:16]
    df = pd.read_csv(pfad)
    if df.empty:
        raise LadeFehler("0 Zeilen in der Datei")
    fehlend = [c for c in PFLICHT if c not in df.columns]
    if fehlend:
        raise LadeFehler(f"Spalten fehlen: {fehlend} (vorhanden: {list(df.columns)})")
    df = df.rename(columns=UMBENENNEN)
    leer = df[["ccode", "year", "iso3c", *SPALTEN]].isna().sum()
    if leer.any():
        raise LadeFehler(f"Leere Zellen in Pflichtspalten: {leer[leer > 0].to_dict()}")
    for c in ("ccode", "year", *SPALTEN):
        nicht_num = pd.to_numeric(df[c], errors="coerce").isna()
        if nicht_num.any():
            raise LadeFehler(f"Nicht numerisch in {c}: {df.loc[nicht_num, c].head(5).tolist()}")
    for c in ("ccode", "year", "NVotesFP"):
        if (df[c] % 1 != 0).any():
            raise LadeFehler(f"{c} nicht ganzzahlig: {df.loc[df[c] % 1 != 0, c].head(5).tolist()}")
    dopp = df.duplicated(["ccode", "year"]).sum()
    if dopp:
        raise LadeFehler(f"{dopp} doppelte Land-Jahre (ccode, year) in der Datei")
    falsch = df[(df["Q5FP"] > df["IdealPointFP"]) | (df["IdealPointFP"] > df["Q95FP"])]
    if len(falsch):
        raise LadeFehler(f"{len(falsch)} Zeilen mit Q5 > IdealPoint oder IdealPoint > Q95, z. B. "
                         f"{falsch[['ccode', 'year', 'Q5FP', 'IdealPointFP', 'Q95FP']].head(3).values.tolist()}")
    if (df["NVotesFP"] < 1).any():
        raise LadeFehler(f"NVotesFP < 1 in {(df['NVotesFP'] < 1).sum()} Zeilen")
    df["ccode"] = df["ccode"].astype(int)
    df["year"] = df["year"].astype(int)
    return df, sha


def parse(df: pd.DataFrame, z: Zuordnung, iso3_von: dict) -> tuple[dict, Counter, list]:
    """→ {(iso_numeric, code, jahr): wert}, Zählbericht, ISO3-Abweichungen Datei ↔ countries."""
    z.pruefe_alle([(c, y) for c, y in zip(df["ccode"], df["year"])])   # Abbruch mit voller Liste
    out, bericht, abweichung = {}, Counter(), Counter()
    for r in df.itertuples(index=False):
        iso = z.iso_numeric(r.ccode, r.year)
        if iso is None:
            bericht["land_jahre_verworfen"] += 1
            continue
        if iso3_von.get(iso) != r.iso3c:
            abweichung[(r.ccode, r.iso3c, iso3_von.get(iso))] += 1
        for spalte, code in SPALTEN.items():
            key = (iso, code, str(r.year))
            if key in out:
                raise LadeFehler(f"Doppelt: {key}")
            out[key] = float(getattr(r, spalte))
        bericht["land_jahre"] += 1
        if r.NVotesFP < 10:
            bericht["land_jahre_unter_10_stimmen"] += 1
    z.pruefe_eindeutig()
    if not out:
        raise LadeFehler("0 Werte gelesen")
    bericht["werte"] = len(out)
    return out, bericht, sorted(abweichung.items())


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


def kontrolle(cur, df: pd.DataFrame, neu: dict, alt: dict) -> None:
    """Kontrollländer: Datei (direkt über COW-Code, ohne Zuordnung) · neu · DB alt."""
    cur.execute("SELECT iso_code_3, iso_numeric FROM countries WHERE iso_code_3 = ANY(%s)", (list(KONTROLLE.values()),))
    iso = dict(cur.fetchall())
    datei = {(r.ccode, r.year): r for r in df.itertuples(index=False)}
    log.info("  Kontrollländer (Datei IdealPoint/NVotes · neu IdealPoint/NVotes · DB alt IdealPoint):")
    for cow, iso3 in KONTROLLE.items():
        for jahr in KONTROLL_JAHRE:
            d = datei.get((cow, jahr))
            dt_ = f"{d.IdealPointFP:.4f}/{d.NVotesFP}" if d is not None else "keine Zeile"
            k = lambda code: (iso.get(iso3), code, str(jahr))
            n_ip, n_nv = neu.get(k("UNGAIP:IdealPointFP")), neu.get(k("UNGAIP:NVotesFP"))
            n_ = f"{n_ip:.4f}/{n_nv:.0f}" if n_ip is not None else "kein Wert"
            log.info(f"    {iso3} {jahr}: Datei {dt_} · neu {n_} · alt {alt.get(k('UNGAIP:IdealPointFP'))}")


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
            raise LadeFehler(f"Quelle {SOURCE_CODE} fehlt in sources. Der Loader legt sie nicht an "
                             f"(Migration 2026-12-11_ungaip_quelle_metadaten.sql).")
        source_id = r[0]
        cur.execute("SELECT indicator_code, source_id FROM indicator_metadata WHERE indicator_code = ANY(%s)", (list(CODES),))
        meta = dict(cur.fetchall())
        fehlend = [c for c in CODES if c not in meta]
        falsch = [c for c in CODES if c in meta and meta[c] != source_id]
        if fehlend or falsch:
            raise LadeFehler(f"Metadaten fehlen {fehlend} oder zeigen auf andere Quelle {falsch}")
        z = Zuordnung.aus_db(cur, SOURCE_CODE, "cow")
        cur.execute("SELECT iso_numeric, iso_code_3 FROM countries")
        iso3_von = dict(cur.fetchall())

        df, sha = read_file(args.datei)
        log.info(f"=== UNGAIP {'SCHREIBEN' if args.schreiben else 'TROCKEN'} · source_id {source_id} · "
                 f"{args.datei.name} (sha256 {sha}…) · {len(df)} Zeilen · "
                 f"Jahre {df['year'].min()}–{df['year'].max()} · {df['ccode'].nunique()} COW-Codes ===")
        neu, bericht, abweichung = parse(df, z, iso3_von)
        log.info(f"  Gelesen: {dict(sorted(bericht.items()))}")
        log.info(f"  {z.bericht_text()}")
        log.info(f"  ISO3 Datei ≠ countries (Zuordnung über COW, nur zur Kontrolle): {len(abweichung)} Fälle")
        for (ccode, iso3_datei, iso3_db), n in abweichung:
            log.info(f"    COW {ccode}: Datei {iso3_datei} → countries {iso3_db} ({n} Jahre)")
        vergleich, beispiele, alt = compare(cur, source_id, neu)
        log.info(f"  Vergleich DB: {dict(sorted(vergleich.items()))}")
        for b in beispiele:
            log.info(f"    {b}")
        kontrolle(cur, df, neu, alt)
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
                (dt.date.today(), f"Dataverse v39 FP sha256:{sha}", source_id))   # varchar(50)
    conn.commit()
    cur.execute("REFRESH MATERIALIZED VIEW indicator_coverage")
    conn.commit()
    conn.close()
    log.info(f"=== Geschrieben: {n_neu} neu, {n_geaendert} geändert, {n_gleich} unverändert. "
             f"sources.loaded_at/loaded_version gesetzt, indicator_coverage aufgefrischt. ===")


if __name__ == "__main__":
    main()
