"""
Tests für die Stammdatei countries.csv (kind, valid_from, valid_to). Ohne DB.

Aufruf (Shell, Repo-Wurzel, venv aktiv): python -m pytest tests/laender/test_countries_stamm.py -q
"""

from ci.gemeinsam.laender.countries import lies_stamm


def test_stamm_hat_historische_einheiten_und_keine_doppelten_codes():
    s = lies_stamm()
    hist = {k: d for k, d in s.items() if d["kind"] == "historical"}
    assert set(hist) == {"278", "280"}
    assert all(d["iso_code_3"] is None and d["valid_to"] == 1990 for d in hist.values())
    assert s["276"]["kind"] == "current"
    # gw_code 260 darf nur DEU tragen (UCDP-Loader bauen gw → iso ohne Eindeutigkeitsprüfung)
    gw = [d["gw_code"] for d in s.values() if d["gw_code"] is not None]
    assert len(gw) == len(set(gw))
