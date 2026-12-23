"""
Tests für wb/wdi.py (CI-106) ohne DB und ohne Netz.
Aufruf (Shell, Repo-Wurzel, venv aktiv): python -m pytest tests/loader/test_wb_wdi.py -q
"""

import pytest

from ci.gemeinsam.laender.zuordnung import LISTEN_ORDNER, LaenderFehler, Zuordnung
from ci.loader.wb import wdi as W

LAENDER = [  # Ausschnitt aus countries
    {"iso_numeric": "068", "iso_code_3": "BOL", "iso_code_2": "BO", "name": "Bolivia", "cow_code": 145, "gw_code": 145},
    {"iso_numeric": "276", "iso_code_3": "DEU", "iso_code_2": "DE", "name": "Germany", "cow_code": 255, "gw_code": 260},
    {"iso_numeric": "566", "iso_code_3": "NGA", "iso_code_2": "NG", "name": "Nigeria", "cow_code": 475, "gw_code": 475},
]
WB_LAENDER = [  # Ausschnitt aus api.worldbank.org/v2/country
    {"id": "BOL", "iso2Code": "BO", "name": "Bolivia", "region": {"id": "LCN"}},
    {"id": "WLD", "iso2Code": "1W", "name": "World", "region": {"id": "NA", "value": "Aggregates"}},
    {"id": "AFE", "iso2Code": "ZH", "name": "Africa Eastern and Southern", "region": {"id": "NA"}},
    {"id": "XKX", "iso2Code": "XK", "name": "Kosovo", "region": {"id": "ECS"}},
]


def z():
    return Zuordnung("WB", "iso3", LAENDER, LISTEN_ORDNER)


def obs(iso3, jahr, wert, land_id=None, status=""):
    return {"country": {"id": land_id or iso3[:2], "value": iso3}, "countryiso3code": iso3,
            "date": str(jahr), "value": wert, "obs_status": status}


def roh(beob, total=None):
    return {"code": "WB:SP.TEST", "api_source": "2",
            "seiten": [[{"page": 1, "pages": 1, "total": len(beob) if total is None else total}, beob]]}


AGG = W.aggregat_ids(WB_LAENDER)


def test_aggregate_ueber_iso2_und_iso3():
    assert AGG["1W"] == "World" and AGG["WLD"] == "World" and "BO" not in AGG


def test_null_ist_ein_wert_none_nicht():
    out, b, _ = W.parse(roh([obs("BOL", 2020, 0), obs("BOL", 2021, None), obs("DEU", 2020, 1.5)]), AGG, z())
    assert out[("068", "2020")] == (0.0, "A")
    assert ("068", "2021") not in out
    assert b["werte_null"] == 1 and b["ohne_wert"] == 1


def test_null_heisst_fehlt_nur_in_den_genannten_codes():
    beob = [obs("BOL", 1991, 0), obs("BOL", 1992, 14.2), obs("DEU", 1991, 0.0)]
    out, b, _ = W.parse({**roh(beob), "code": "WB:NV.AGR.TOTL.ZS"}, AGG, z())
    assert out == {("068", "1992"): (14.2, "A")}
    assert b["null_als_fehlt"] == 2 and b["werte_null"] == 0 and b["ohne_wert"] == 0
    # Kontrollfall: In jedem anderen Code bleibt die 0 ein Wert
    out, b, _ = W.parse(roh(beob), AGG, z())
    assert len(out) == 3 and b["null_als_fehlt"] == 0 and b["werte_null"] == 2


def test_aggregate_gezaehlt_auch_ohne_iso3():
    out, b, agg = W.parse(roh([obs("", 2020, 5, land_id="ZH"), obs("WLD", 2020, 7, land_id="1W"),
                               obs("BOL", 2020, 1)]), AGG, z())
    assert len(out) == 1 and b["aggregat_zeilen"] == 2
    assert agg == {"Africa Eastern and Southern": 1, "World": 1}


def test_kosovo_laut_liste_verworfen():
    out, b, _ = W.parse(roh([obs("XKX", 2020, 3, land_id="XK"), obs("BOL", 2020, 1)]), AGG, z())
    assert b["laut_liste_verworfen"] == 1 and len(out) == 1


def test_unbekanntes_land_bricht_ab_mit_liste():
    with pytest.raises(LaenderFehler, match="ABC"):
        W.parse(roh([obs("ABC", 2020, 1), obs("BOL", 2020, 1)]), AGG, z())


def test_ohne_iso3_und_kein_aggregat_bricht_ab():
    with pytest.raises(W.LadeFehler, match="ohne countryiso3code"):
        W.parse(roh([obs("", 2020, 1, land_id="QQ")]), AGG, z())


def test_unvollstaendige_seiten_brechen_ab():
    with pytest.raises(W.LadeFehler, match="Kopf sagt 5"):
        W.parse(roh([obs("BOL", 2020, 1)], total=5), AGG, z())


def test_leer_ist_fehler():
    with pytest.raises(W.LadeFehler, match="0 Beobachtungen"):
        W.parse(roh([]), AGG, z())


@pytest.mark.parametrize("o, text", [
    (obs("BOL", "2020Q1", 1), "nicht jährlich"),
    (obs("BOL", 2020, "1,5"), "nicht numerisch"),
    (obs("BOL", 2020, 1, status="X"), "obs_status"),
])
def test_formfehler(o, text):
    with pytest.raises(W.LadeFehler, match=text):
        W.parse(roh([o]), AGG, z())


def test_status_wie_geliefert():
    out, _, _ = W.parse(roh([obs("BOL", 2020, 1, status="e")]), AGG, z())
    assert out[("068", "2020")] == (1.0, "E")


def test_mehrfach_bricht_ab():
    with pytest.raises(W.LadeFehler, match="mehrfach"):
        W.parse(roh([obs("BOL", 2020, 1), obs("BOL", 2020, 2)]), AGG, z())


def test_vergleich_klassen():
    alt = {("068", "2020"): (1.0, "A"), ("068", "2019"): (2.0, "A"),
           ("068", "2018"): (3.0, "A"), ("068", "2000"): (9.0, "A")}
    neu = {("068", "2020"): (1.0, "A"), ("068", "2019"): (2.5, "A"),
           ("068", "2018"): (3.0, "E"), ("068", "2021"): (4.0, "A")}
    c, geaendert, nur_db = W.vergleiche(alt, neu)
    assert (c["gleich"], c["wert_geaendert"], c["nur_status_geaendert"], c["neu"], c["nur_in_db"]) == (1, 1, 1, 1, 1)
    assert geaendert == [(("068", "2019"), 2.0, 2.5)] and nur_db == [("068", "2000")]


def test_api_meldung_mit_http_200():
    fehler = [{"message": [{"id": "120", "key": "Invalid value", "value": "The provided parameter value is not valid"}]}]
    assert "Invalid value" in W.api_meldung(fehler)
    assert W.api_meldung([{"page": 1}, []]) is None


def test_wgi_ausgeschlossen_mit_grund():
    for d in ("CC", "GE", "PV", "RL", "RQ", "VA"):
        assert "CI-118" in W.AUSGESCHLOSSEN[f"WB:{d}.EST"]


def test_vergleich_exakt_wie_sql():
    # Kleinste Abweichung zählt als geändert, wie IS DISTINCT FROM beim Schreiben
    c, geaendert, _ = W.vergleiche({("068", "2020"): (0.1 + 0.2, "A")}, {("068", "2020"): (0.3, "A")})
    assert c["wert_geaendert"] == 1
