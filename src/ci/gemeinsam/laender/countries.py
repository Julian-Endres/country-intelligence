"""
countries.py — Stammtabelle countries aus der festen Datei stamm/countries.csv (CI-188 Stufe C)
==============================================================================================
Ersetzt vier Wege, die zusammen die Tabelle gebaut haben (Mai 2026):
  scripts/pipeline/base/load_countries.py        RestCountries-API live (nicht wiederholbar)
  sql/02_seed/03_update_regions.sql              region aus subregion
  scripts/catalog/populate_cow_codes.py          cow_code, mit ALTER TABLE zur Laufzeit
  scripts/pipeline/governance/map_gw_codes.py    gw_code über country_converter, mit ALTER TABLE

Datei:  src/ci/gemeinsam/laender/stamm/countries.csv (249 Länder, im Repo; Herkunft: README.md im Modul)
Ziel:   Tabelle countries (die Spalten legt das Schema an, nicht dieser Loader)

Aufruf (Shell, Repo-Wurzel, venv aktiv)
---------------------------------------
  python -m ci.gemeinsam.laender.countries
      Trockenlauf (Standard): vergleicht Datei und DB Spalte für Spalte, schreibt NICHTS
  python -m ci.gemeinsam.laender.countries --schreiben
      schreibt (eine Transaktion): neue Länder einfügen, geänderte Felder setzen

Regeln
------
- Die Datei ist die Wahrheit. Ein Land in der DB, das in der Datei fehlt, wird NICHT gelöscht,
  sondern gemeldet (an iso_numeric hängen alle Werte).
- iso_numeric bleibt unveränderlich. Ändert sich ein anderes Feld, zeigt der Trockenlauf alt → neu.
- Kopfzeile, Pflichtfelder (iso_numeric, name, kind; bei kind=current auch iso_code_3, iso_code_2;
  bei kind=historical valid_from, valid_to) und Eindeutigkeit von iso_numeric, iso_code_3, iso_code_2
  (leere Werte zählen nicht) werden geprüft, sonst Abbruch. Historische Einheiten: Nachfolger-Tabelle
  country_successors (Migration), Sicht countries_heute (nur kind=current).
- Leeres Feld = NULL.
"""

from __future__ import annotations

import argparse
import csv
import logging
import os
import sys
from collections import Counter
from pathlib import Path

from dotenv import load_dotenv

load_dotenv()
logging.basicConfig(level=logging.INFO, format="%(asctime)s %(levelname)s %(message)s")
log = logging.getLogger("countries")

STAMM = Path(__file__).resolve().parent / "stamm" / "countries.csv"
SPALTEN = ["iso_numeric", "name", "iso_code_3", "iso_code_2", "region", "subregion", "capital",
           "latitude", "longitude", "area_km2", "is_landlocked", "is_island", "flag_url", "cow_code", "gw_code",
           "kind", "valid_from", "valid_to"]
PFLICHT = ["iso_numeric", "name", "kind"]   # iso_code_3/2 zusätzlich Pflicht bei kind=current
EINDEUTIG = ["iso_numeric", "iso_code_3", "iso_code_2"]
ZAHL = {"latitude", "longitude", "area_km2"}
GANZ = {"cow_code", "gw_code", "valid_from", "valid_to"}
ARTEN = {"current", "historical"}   # G1/G2 (12.12.2026, CI-105): historische Einheiten ohne Alpha-Codes erlaubt
WAHR = {"is_landlocked", "is_island"}


class LadeFehler(Exception):
    pass


def wert(spalte: str, roh):
    """Datei- und DB-Werte in eine Vergleichsform bringen (DB liefert float/bool/int, die Datei Text)."""
    if roh is None:
        return None
    if isinstance(roh, str):
        roh = roh.strip()
        if roh == "":
            return None
    if spalte in ZAHL:
        return float(roh)
    if spalte in GANZ:
        return int(roh)
    if spalte in WAHR:
        if isinstance(roh, bool):
            return roh
        if roh in ("t", "true", "True"):
            return True
        if roh in ("f", "false", "False"):
            return False
        raise LadeFehler(f"{spalte}: {roh!r} ist kein Wahrheitswert")
    return str(roh).strip()   # char(3) wird in der DB rechts aufgefüllt


def lies_stamm(pfad: Path = STAMM) -> dict[str, dict]:
    if not pfad.exists():
        raise LadeFehler(f"Stammdatei fehlt: {pfad}")
    with pfad.open(newline="", encoding="utf-8") as f:
        r = csv.DictReader(f)
        if r.fieldnames != SPALTEN:
            raise LadeFehler(f"Kopfzeile {r.fieldnames} ≠ {SPALTEN}")
        zeilen = list(r)
    if not zeilen:
        raise LadeFehler("Stammdatei ohne Zeilen")
    fehler, out = [], {}
    for nr, z in enumerate(zeilen, start=2):
        try:
            d = {s: wert(s, z[s]) for s in SPALTEN}
        except (ValueError, LadeFehler) as e:
            fehler.append(f"Z. {nr}: {e}")
            continue
        leer = [s for s in PFLICHT if d[s] is None]
        if d["kind"] not in ARTEN:
            fehler.append(f"Z. {nr}: kind {d['kind']!r} nicht in {sorted(ARTEN)}")
            continue
        if d["kind"] == "current":
            leer += [s for s in ("iso_code_3", "iso_code_2") if d[s] is None]
        elif d["valid_from"] is None or d["valid_to"] is None:
            leer += [s for s in ("valid_from", "valid_to") if d[s] is None]
        if leer:
            fehler.append(f"Z. {nr}: Pflichtfeld leer {leer}")
            continue
        out[d["iso_numeric"]] = d
    for s in EINDEUTIG:
        doppelt = [k for k, n in Counter(d[s] for d in out.values() if d[s] is not None).items() if n > 1]
        if doppelt:
            fehler.append(f"{s} doppelt: {doppelt}")
    if len(out) != len(zeilen) and not fehler:
        fehler.append(f"{len(zeilen)} Zeilen, aber {len(out)} verschiedene iso_numeric")
    if fehler:
        raise LadeFehler(f"{pfad.name}: {len(fehler)} Fehler:\n  " + "\n  ".join(fehler))
    return out


def lies_db(cur) -> dict[str, dict]:
    cur.execute(f"SELECT {', '.join(SPALTEN)} FROM countries")
    return {wert("iso_numeric", r[0]): {s: wert(s, v) for s, v in zip(SPALTEN, r)} for r in cur.fetchall()}


def vergleiche(stamm: dict, db: dict) -> tuple[list, dict, list, Counter]:
    """→ (neu: [iso], geaendert: {iso: {spalte: (alt, neu)}}, nur_db: [iso], Zählung je Spalte)."""
    neu = sorted(set(stamm) - set(db))
    nur_db = sorted(set(db) - set(stamm))
    geaendert, je_spalte = {}, Counter()
    for iso in sorted(set(stamm) & set(db)):
        diff = {s: (db[iso][s], stamm[iso][s]) for s in SPALTEN if db[iso][s] != stamm[iso][s]}
        if diff:
            geaendert[iso] = diff
            je_spalte.update(diff.keys())
    return neu, geaendert, nur_db, je_spalte


def get_conn():
    import psycopg2
    return psycopg2.connect(
        host=os.getenv("DB_HOST", "localhost"),
        port=os.getenv("DB_PORT", "5432"),
        database=os.getenv("DB_NAME", "country_intelligence"),
        user=os.getenv("DB_USER", "postgres"),
        password=os.getenv("DB_PASSWORD"),
    )


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--schreiben", action="store_true", help="in die DB schreiben (sonst nur Trockenlauf)")
    ap.add_argument("--datei", type=Path, default=STAMM, help="abweichende Stammdatei")
    args = ap.parse_args()

    conn = get_conn()
    cur = conn.cursor()
    try:
        stamm = lies_stamm(args.datei)
        db = lies_db(cur)
        neu, geaendert, nur_db, je_spalte = vergleiche(stamm, db)
        log.info(f"=== countries {'SCHREIBEN' if args.schreiben else 'TROCKEN'} · Datei {len(stamm)} · DB {len(db)} ===")
        log.info(f"  gleich {len(stamm) - len(neu) - len(geaendert)} · neu {len(neu)} · geändert {len(geaendert)} "
                 f"· nur in der DB {len(nur_db)} · geänderte Felder je Spalte {dict(je_spalte)}")
        for iso in neu:
            log.info(f"  neu: {iso} {stamm[iso]['iso_code_3']} {stamm[iso]['name']}")
        for iso, diff in geaendert.items():
            log.info(f"  geändert: {iso} {stamm[iso]['iso_code_3']}: "
                     + "; ".join(f"{s} {a!r} → {b!r}" for s, (a, b) in diff.items()))
        for iso in nur_db:
            log.warning(f"  nur in der DB (wird NICHT gelöscht): {iso} {db[iso]['iso_code_3']} {db[iso]['name']}")
    except LadeFehler as e:
        log.error(f"FEHLER: {e}")
        log.error("=== Es wird NICHTS geschrieben. ===")
        conn.rollback()
        conn.close()
        sys.exit(1)

    if not args.schreiben or not (neu or geaendert):
        log.info("=== Nichts geschrieben. " + ("Schreiben mit --schreiben. ===" if not args.schreiben else "Keine Änderung. ==="))
        conn.rollback()
        conn.close()
        return

    for iso in neu:
        d = stamm[iso]
        cur.execute(f"INSERT INTO countries ({', '.join(SPALTEN)}) VALUES ({', '.join(['%s'] * len(SPALTEN))})",
                    [d[s] for s in SPALTEN])
    for iso, diff in geaendert.items():
        cur.execute(f"UPDATE countries SET {', '.join(f'{s} = %s' for s in diff)} WHERE iso_numeric = %s",
                    [b for _, b in diff.values()] + [iso])
        if cur.rowcount != 1:
            conn.rollback()
            conn.close()
            raise SystemExit(f"UPDATE {iso}: {cur.rowcount} Zeilen statt 1 – zurückgerollt")
    conn.commit()
    neu2, geaendert2, _, _ = vergleiche(stamm, lies_db(cur))
    conn.close()
    log.info(f"=== Geschrieben: {len(neu)} neu, {len(geaendert)} geändert. Kontrolle nachher: "
             f"neu {len(neu2)}, geändert {len(geaendert2)} (erwartet 0/0) ===")
    if neu2 or geaendert2:
        sys.exit(1)


if __name__ == "__main__":
    main()
