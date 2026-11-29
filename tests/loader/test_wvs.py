"""
Tests für wvs.py (CI-160) ohne DB und ohne Rohdatei.
Aufruf (Shell, Repo-Wurzel, venv aktiv): python -m pytest tests/loader/test_wvs.py -q
"""

from collections import Counter

import pandas as pd
import pytest

from ci.loader import wvs as W


def block(zeilen):
    """zeilen: Liste von dicts mit Land, Jahr, Gewicht und einzelnen Variablen; Rest gilt als -4 bzw. leer."""
    voll = []
    for z in zeilen:
        r = {W.LAND: z["land"], W.JAHR: z["jahr"], W.GEWICHT: z.get("w", 1.0)}
        for spalte, (_, _, skala) in W.VARIABLEN.items():
            r[spalte] = z.get(spalte, -4 if skala else float("nan"))
        voll.append(r)
    return pd.DataFrame(voll)


def werte(zeilen):
    s, b = {}, Counter()
    W.aggregiere_block(block(zeilen), s, b)
    return W.zu_werten(s, None, Counter()), b


def test_gewichteter_mittelwert_ohne_missing_codes():
    out, b = werte([{"land": "DEU", "jahr": 2013, "w": 3.0, "A008": 1},
                    {"land": "DEU", "jahr": 2013, "w": 1.0, "A008": 3},
                    {"land": "DEU", "jahr": 2013, "w": 5.0, "A008": -1}])   # weiß nicht: zählt nicht
    assert out[("DEU", "WVS:A008", "2013")] == pytest.approx(1.5)
    assert b["fehlend_A008"] == 1


def test_anteil_in_prozent_statt_code_mittel():
    # A165: 1 = Most people can be trusted, 2 = Need to be very careful
    out, _ = werte([{"land": "BOL", "jahr": 2017, "A165": 1},
                    {"land": "BOL", "jahr": 2017, "A165": 2},
                    {"land": "BOL", "jahr": 2017, "A165": 2},
                    {"land": "BOL", "jahr": 2017, "A165": 2}])
    assert out[("BOL", "WVS:A165", "2017")] == pytest.approx(25.0)


def test_faktorwerte_negativ_sind_echte_werte():
    out, _ = werte([{"land": "JPN", "jahr": 2019, "SurvSAgg": -5.5},
                    {"land": "JPN", "jahr": 2019, "SurvSAgg": -4.5}])
    assert out[("JPN", "WVS:survsagg", "2019")] == pytest.approx(-5.0)


def test_nur_fehlende_antworten_ergeben_keinen_wert():
    out, _ = werte([{"land": "NGA", "jahr": 2018, "A008": -2}])
    assert ("NGA", "WVS:A008", "2018") not in out


def test_code_ausserhalb_der_skala_bricht_ab():
    with pytest.raises(W.LadeFehler, match="außerhalb"):
        werte([{"land": "USA", "jahr": 2017, "A008": 7}])


def test_gewicht_null_bricht_ab():
    with pytest.raises(W.LadeFehler, match="Gewicht"):
        werte([{"land": "USA", "jahr": 2017, "w": 0.0, "A008": 1}])


def test_d006_d019_nicht_mehr_im_ladeweg():
    assert "WVS:D006" not in W.CODES and "WVS:D019" not in W.CODES


def test_werte_sind_python_float_fuer_psycopg2():
    # Lauf 29.11. 16:48: np.float64 landete als „np.float64(1.04…)“ im SQL → InvalidSchemaName
    out, _ = werte([{"land": "DEU", "jahr": 2013, "w": 2.0, "A008": 1}])
    assert all(type(v) is float for v in out.values())


def test_loaded_version_passt_in_die_spalte():
    # Lauf 29.11. 16:50: 66 Zeichen in character varying(50) → Abbruch beim Schreiben
    assert len(W.version_text("b396ab482bb1e785")) <= 50
