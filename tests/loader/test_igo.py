"""
Tests für igo.py (CI-186) ohne DB und ohne Rohdatei.
Aufruf (Shell, Repo-Wurzel, venv aktiv): python -m pytest tests/loader/test_igo.py -q
"""

import pandas as pd
import pytest

from ci.gemeinsam.laender.zuordnung import LaenderFehler, Zuordnung
from ci.loader import igo as I

KOPF = "schluessel,name_quelle,iso3,aktion,grund,von,bis,beleg\n"
LAENDER = [
    {"iso_numeric": "276", "iso_code_3": "DEU", "iso_code_2": "DE", "name": "Germany", "cow_code": 255, "gw_code": 260},
    {"iso_numeric": "840", "iso_code_3": "USA", "iso_code_2": "US", "name": "United States", "cow_code": 2, "gw_code": 2},
]


def z_mit(tmp_path, liste=""):
    (tmp_path / "IGO.csv").write_text(KOPF + liste, encoding="utf-8")
    return Zuordnung("IGO", "cow", LAENDER, ordner=tmp_path)


def datei(tmp_path, zeilen, igos=("A", "B", "C", "D")):
    """zeilen: (ccode, year, [Werte je IGO]) → CSV im Format 3.0b, Pfad."""
    df = pd.DataFrame([{"ccode": c, "country": "X", "state": "X", "year": y, **dict(zip(igos, w)), "version": 3}
                       for c, y, w in zeilen])
    p = tmp_path / "state_year_formatv3.csv"
    df.to_csv(p, index=False)
    return p


@pytest.fixture(autouse=True)
def wenig_spalten(monkeypatch):
    # Die echte Datei hat 530 IGO-Spalten; für die Tests reicht ein kleiner Kopf.
    orig = I.read_file

    def lesen(pfad):
        df = pd.read_csv(pfad)
        igo = [c for c in df.columns if c not in I.META_SPALTEN]
        unbekannt = set(pd.unique(df[igo].values.ravel())) - I.ERLAUBT
        if unbekannt:
            raise I.LadeFehler(f"Werte außerhalb des Codebooks: {sorted(unbekannt)}")
        return df, igo, "test"
    monkeypatch.setattr(I, "read_file", lesen)
    yield
    monkeypatch.setattr(I, "read_file", orig)


def lauf(tmp_path, zeilen, liste=""):
    df, igo, _ = I.read_file(datei(tmp_path, zeilen))
    return I.parse(I.zaehle(df, igo), z_mit(tmp_path, liste))


def test_zaehlt_voll_assoziiert_beobachter_getrennt(tmp_path):
    out, b = lauf(tmp_path, [(255, 1990, [1, 2, 3, 0])])
    assert out[("276", "IGO:n_full", "1990")] == 1
    assert out[("276", "IGO:n_observer", "1990")] == 2
    assert out[("276", "IGO:n_memberships", "1990")] == 3


def test_minus1_und_minus9_zaehlen_nicht(tmp_path):
    out, b = lauf(tmp_path, [(2, 1950, [1, -9, -1, 1])])
    assert out[("840", "IGO:n_full", "1950")] == 2
    assert out[("840", "IGO:n_memberships", "1950")] == 2
    assert b["land_jahre_mit_minus9"] == 1 and b["zellen_minus9"] == 1


def test_nur_minus9_ergibt_keinen_wert(tmp_path):
    out, b = lauf(tmp_path, [(2, 1950, [-9, -9, -1, -1]), (2, 1951, [1, 0, 0, 0])])
    assert ("840", "IGO:n_full", "1950") not in out
    assert b["land_jahre_ohne_angabe"] == 1
    assert out[("840", "IGO:n_full", "1951")] == 1


def test_bestehende_igo_ohne_mitgliedschaft_ist_null_nicht_leer(tmp_path):
    out, _ = lauf(tmp_path, [(2, 1820, [0, -1, -1, -1])])
    assert out[("840", "IGO:n_memberships", "1820")] == 0


def test_historischer_staat_laut_liste_verworfen(tmp_path):
    out, b = lauf(tmp_path, [(260, 1970, [1, 1, 0, 0]), (255, 1991, [1, 0, 0, 0])],
                  liste="260,GFR,,verwerfen,Vorgängerstaat,,,Test\n")
    assert b["land_jahre_verworfen"] == 1
    assert all(k[0] == "276" and k[2] == "1991" for k in out)


def test_unbekannter_cow_code_bricht_ab(tmp_path):
    with pytest.raises(LaenderFehler, match="817"):
        lauf(tmp_path, [(817, 1970, [1, 0, 0, 0])])


def test_wert_ausserhalb_codebook_bricht_ab(tmp_path):
    with pytest.raises(I.LadeFehler, match="Codebook"):
        lauf(tmp_path, [(2, 1990, [1, 4, 0, 0])])


def test_echte_lesefunktion_erkennt_dyaden_datei(tmp_path, monkeypatch):
    monkeypatch.undo()
    p = tmp_path / "dyadic.csv"
    p.write_text("ccode1,country1,ccode2,country2,year,A\n2,USA,20,CAN,1990,1\n", encoding="utf-8")
    with pytest.raises(I.LadeFehler, match="Spalten fehlen|Dyaden"):
        I.read_file(p)


def test_igo_liste_verwirft_nur_codes_ohne_land():
    # Jede Zeile der echten Liste muss ein Verwerfen sein, und kein Schlüssel darf ein heutiges Land sein.
    # Historische Einheiten (BRD 260, DDR 265, seit 12.12.2026 in countries) bleiben verworfen, bis IGO sie lädt.
    from ci.gemeinsam.laender.zuordnung import lade_liste
    import csv
    from ci.gemeinsam.pfade import REPO_ROOT
    cow = {int(r["cow_code"]) for r in csv.DictReader(open(
        REPO_ROOT / "src/ci/gemeinsam/laender/stamm/countries.csv", encoding="utf-8")) if r["cow_code"] and r["kind"] != "historical"}
    liste = lade_liste("IGO", "cow")
    assert liste and all(e.aktion == "verwerfen" and e.grund for e in liste)
    assert not {int(e.schluessel) for e in liste} & cow
