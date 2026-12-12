"""
Tests für ungaip.py (Entwurf 11.12.2026) ohne DB und ohne Rohdatei.
Aufruf (Shell, Repo-Wurzel, venv aktiv): python -m pytest tests/loader/test_ungaip.py -q
"""

import pandas as pd
import pytest

from ci.gemeinsam.laender.zuordnung import LaenderFehler, Zuordnung
from ci.loader import ungaip as U

KOPF = "schluessel,name_quelle,iso3,aktion,grund,von,bis,beleg\n"
LAENDER = [
    {"iso_numeric": "276", "iso_code_3": "DEU", "iso_code_2": "DE", "name": "Germany", "cow_code": 255, "gw_code": 260},
    {"iso_numeric": "840", "iso_code_3": "USA", "iso_code_2": "US", "name": "United States", "cow_code": 2, "gw_code": 2},
]
BRD = '260,German Federal Republic,,verwerfen,"Vorgängerstaat BRD",,,Test\n'
ISO3 = {"276": "DEU", "840": "USA"}


def z_mit(tmp_path, liste=""):
    (tmp_path / "UNGAIP.csv").write_text(KOPF + liste, encoding="utf-8")
    return Zuordnung("UNGAIP", "cow", LAENDER, ordner=tmp_path)


def datei(tmp_path, zeilen):
    """zeilen: (ccode, iso3c, year, ideal, q5, q95, nvotes) → CSV mit den Spaltennamen der Quelle."""
    df = pd.DataFrame([{"ccode": c, "session": 1, "NVotesFP": n, "IdealPointFP": ip, "Q5%FP": q5, "Q95%FP": q95,
                        "iso3c": i, "Countryname": "X", "year": y} for c, i, y, ip, q5, q95, n in zeilen])
    p = tmp_path / "ip.csv"
    df.to_csv(p, index=False)
    return p


def lauf(tmp_path, zeilen, liste=""):
    df, _ = U.read_file(datei(tmp_path, zeilen))
    return U.parse(df, z_mit(tmp_path, liste), ISO3)


def test_vier_codes_je_land_jahr(tmp_path):
    out, b, abw = lauf(tmp_path, [(255, "DEU", 2025, 0.97, 0.84, 1.12, 191)])
    assert out[("276", "UNGAIP:IdealPointFP", "2025")] == 0.97
    assert out[("276", "UNGAIP:Q5FP", "2025")] == 0.84
    assert out[("276", "UNGAIP:Q95FP", "2025")] == 1.12
    assert out[("276", "UNGAIP:NVotesFP", "2025")] == 191
    assert b["werte"] == 4 and abw == []


def test_brd_wird_laut_liste_verworfen(tmp_path):
    out, b, _ = lauf(tmp_path, [(260, "DEU", 1980, 1.5, 1.2, 1.8, 80), (255, "DEU", 1990, 1.8, 1.6, 2.0, 80)], BRD)
    assert b["land_jahre_verworfen"] == 1
    assert ("276", "UNGAIP:IdealPointFP", "1980") not in out


def test_unbekannter_cow_code_bricht_ab(tmp_path):
    with pytest.raises(LaenderFehler):
        lauf(tmp_path, [(999, "XXX", 2000, 0.1, 0.0, 0.2, 50)])


def test_iso3_abweichung_wird_gemeldet(tmp_path):
    _, _, abw = lauf(tmp_path, [(2, "USX", 2000, 2.0, 1.8, 2.2, 50)])
    assert abw == [((2, "USX", "USA"), 1)]


def test_intervall_falsch_herum_bricht_ab(tmp_path):
    with pytest.raises(U.LadeFehler, match="Q5 > IdealPoint"):
        lauf(tmp_path, [(2, "USA", 2000, 2.0, 2.1, 2.2, 50)])


def test_leere_zelle_bricht_ab(tmp_path):
    with pytest.raises(U.LadeFehler, match="Leere Zellen"):
        lauf(tmp_path, [(2, "USA", 2000, None, 1.8, 2.2, 50)])


def test_doppeltes_land_jahr_bricht_ab(tmp_path):
    with pytest.raises(U.LadeFehler, match="doppelte"):
        lauf(tmp_path, [(2, "USA", 2000, 2.0, 1.8, 2.2, 50), (2, "USA", 2000, 2.0, 1.8, 2.2, 50)])


def test_fehlende_spalte_bricht_ab(tmp_path):
    p = tmp_path / "ip.csv"
    pd.DataFrame([{"ccode": 2, "year": 2000, "iso3c": "USA", "IdealPointFP": 1.0, "NVotesFP": 5}]).to_csv(p, index=False)
    with pytest.raises(U.LadeFehler, match="Spalten fehlen"):
        U.read_file(p)
