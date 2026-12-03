"""Tests für den Comtrade-Abholer, ohne Netz (künstliche Antworten)."""

import datetime as dt
import gzip
import json

import pytest

from ci.loader import comtrade_abholer as ab

HEUTE = dt.datetime.now(dt.timezone.utc).date()  # wie der State (abgerufen = jetzt)
FEST = dt.date(2026, 12, 3)


@pytest.fixture(autouse=True)
def ohne_warten(monkeypatch):
    monkeypatch.setattr(ab.time, "sleep", lambda s: None)
MELDER = {"DEU": [(280, 1900, 1990), (276, 1991, 9999)], "BOL": [(68, 1900, 9999)],
          "USA": [(841, 1900, 1980), (842, 1981, 9999)]}


class Antwort:
    def __init__(self, status=200, body=None, text=""):
        self.status_code = status
        self._body = body
        self.text = text or json.dumps(body)
        self.content = self.text.encode()

    def json(self):
        return self._body


class FakeSession:
    """Gibt je Aufruf die nächste Antwort aus der Liste; merkt sich Parameter und Header."""
    def __init__(self, antworten):
        self.antworten = list(antworten)
        self.aufrufe = []

    def get(self, url, params=None, timeout=None, headers=None):
        self.aufrufe.append((url, dict(params), dict(headers)))
        a = self.antworten.pop(0)
        return a(params) if callable(a) else a


def zeilen(n):
    return {"count": n, "data": [{"x": i} for i in range(n)]}


def client(tmp_path, antworten, limit=100):
    state = {"tag": None, "calls_heute": 0, "calls_gesamt": 0, "abrufe": {}}
    s = FakeSession(antworten)
    return ab.Client("GEHEIM", state, tmp_path / "state.json", limit=limit, sleep=0, session=s), state, s


def abruf(**kw):
    basis = dict(teil="t", prio=1, freq="M", cl="HS", cmd=("AG4",), melder=(276,), partner=(),
                 flows=("X", "M"), breakdown="classic", perioden=("202611", "202610"))
    basis.update(kw)
    return ab.Abruf(**basis)


def zaehler():
    return {"ok": 0, "leer": 0, "geteilt": 0, "fehler": 0, "zeilen": 0}


def test_perioden():
    assert ab.perioden_liste("M", "2026-10", "heute", FEST) == ["202610", "202611", "202612"]
    assert ab.perioden_liste("A", "2019", "2021", HEUTE) == ["2019", "2020", "2021"]


def test_codes_nach_jahr_und_unbekanntes_land():
    assert ab.code_fuer(MELDER, "DEU", 2025) == 276
    assert ab.code_fuer(MELDER, "DEU", 1985) == 280
    with pytest.raises(SystemExit):
        ab.code_fuer(MELDER, "XXX", 2025)


def test_abrufe_neueste_zuerst_und_gebuendelt():
    zeile = {"teil": "t", "prio": "1", "freq": "M", "cl": "HS", "cmd": "7108;2805", "melder": "ALLE",
             "melder_je_call": "2", "partner": "ALLE", "flows": "X,M", "breakdown": "classic",
             "von": "2026-07", "bis": "heute", "perioden_je_call": "3"}
    abrufe = ab.erzeuge_abrufe(zeile, MELDER, FEST)
    assert abrufe[0].perioden == ("202612", "202611", "202610")
    assert abrufe[0].melder == (68, 276) and abrufe[1].melder == (842,)
    assert abrufe[0].cmd == ("7108", "2805")
    assert len(abrufe) == 4  # 2 Periodenblöcke × 2 Melderblöcke


def test_ok_leer_und_fehler_bleibt_offen(tmp_path):
    c, state, _ = client(tmp_path, [Antwort(body=zeilen(3)), Antwort(body={"data": []}),
                                    Antwort(400, text="Bad Request")])
    z = zaehler()
    a1, a2, a3 = abruf(melder=(1,)), abruf(melder=(2,)), abruf(melder=(3,))
    for a in (a1, a2, a3):
        ab.hole(a, c, state, z, 100, [10, 20], HEUTE, roh_dir=tmp_path / "roh")
    assert (z["ok"], z["leer"], z["fehler"], z["zeilen"]) == (1, 1, 1, 3)
    assert state["abrufe"][a3.schluessel()]["status"] == "fehler"
    assert ab.faellig(a3, state, HEUTE)          # Fehler wird beim nächsten Lauf wiederholt
    assert not ab.faellig(a2, state, HEUTE)      # leer: erst nach LEER_WIEDER_TAGE
    assert ab.faellig(a2, state, HEUTE + dt.timedelta(days=ab.LEER_WIEDER_TAGE))


def test_schluessel_nicht_in_rohdaten(tmp_path):
    c, state, s = client(tmp_path, [Antwort(body=zeilen(1))])
    ab.hole(abruf(), c, state, zaehler(), 100, [], HEUTE, roh_dir=tmp_path / "roh")
    assert s.aufrufe[0][2]["Ocp-Apim-Subscription-Key"] == "GEHEIM"
    datei = next((tmp_path / "roh").rglob("*.json.gz"))
    with gzip.open(datei, "rt") as f:
        assert "GEHEIM" not in f.read()
    assert "GEHEIM" not in (tmp_path / "state.json").read_text()


def test_grenze_teilt_erst_perioden_dann_fluesse(tmp_path):
    # 1. Gesamt: Grenze; 2. Periode 202611: ok; 3. Periode 202610: Grenze; 4./5. Flüsse X, M: ok
    c, state, s = client(tmp_path, [Antwort(body=zeilen(5)), Antwort(body=zeilen(2)),
                                    Antwort(body=zeilen(5)), Antwort(body=zeilen(1)), Antwort(body=zeilen(1))])
    z = zaehler()
    ab.hole(abruf(), c, state, z, 5, [10, 20], HEUTE, roh_dir=tmp_path / "roh")
    assert [a[1]["period"] for a in s.aufrufe] == ["202611,202610", "202611", "202610", "202610", "202610"]
    assert [a[1]["flowCode"] for a in s.aufrufe[3:]] == ["X", "M"]
    assert (z["geteilt"], z["ok"], z["zeilen"]) == (2, 3, 4)


def test_geteilter_abruf_holt_nur_fehlende_teile(tmp_path):
    c, state, s = client(tmp_path, [Antwort(body=zeilen(5)), Antwort(body=zeilen(2)), Antwort(500, text="x"),
                                    Antwort(500, text="x"), Antwort(500, text="x"), Antwort(body=zeilen(3))])
    a = abruf()
    ab.hole(a, c, state, zaehler(), 5, [], HEUTE, roh_dir=tmp_path / "roh")
    assert ab.faellig(a, state, HEUTE)           # ein Teil ist gescheitert
    vorher = len(s.aufrufe)
    ab.hole(a, c, state, zaehler(), 5, [], HEUTE, roh_dir=tmp_path / "roh")
    assert len(s.aufrufe) == vorher + 1           # nur der fehlende Teil, kein neuer Gesamt-Call
    assert s.aufrufe[-1][1]["period"] == "202610"
    assert not ab.faellig(a, state, HEUTE)


def test_tageskontingent(tmp_path):
    c, state, _ = client(tmp_path, [Antwort(body=zeilen(1))] * 3, limit=2)
    z = zaehler()
    ab.hole(abruf(melder=(1,)), c, state, z, 100, [], HEUTE, roh_dir=tmp_path / "roh")
    ab.hole(abruf(melder=(2,)), c, state, z, 100, [], HEUTE, roh_dir=tmp_path / "roh")
    with pytest.raises(ab.KontingentErschoepft):
        ab.hole(abruf(melder=(3,)), c, state, z, 100, [], HEUTE, roh_dir=tmp_path / "roh")


def test_monatsdaten_werden_aufgefrischt(tmp_path):
    c, state, _ = client(tmp_path, [Antwort(body=zeilen(1))] * 2)
    neu, alt = abruf(perioden=(f"{HEUTE.year}{HEUTE.month:02d}",)), abruf(perioden=("202001",))
    for a in (neu, alt):
        ab.hole(a, c, state, zaehler(), 100, [], HEUTE, roh_dir=tmp_path / "roh")
    spaeter = HEUTE + dt.timedelta(days=ab.FRISCH_WIEDER_TAGE)
    assert ab.faellig(neu, state, spaeter)       # jüngste Monate werden nachgeholt
    assert not ab.faellig(alt, state, spaeter)   # alte Monate nicht


def test_max_calls_zaehlt_auch_teilabrufe(tmp_path):
    # Pilotbefund 03.12.: --max-calls 2 ergab 6 Calls, weil Teilabrufe nicht zählten
    c, state, s = client(tmp_path, [Antwort(body=zeilen(5))] * 10)
    c.lauf_limit = 2
    with pytest.raises(ab.LaufGrenze):
        ab.hole(abruf(), c, state, zaehler(), 5, [], HEUTE, roh_dir=tmp_path / "roh")
    assert len(s.aufrufe) == 2
    assert state["calls_heute"] == 2   # das Tageskontingent zählt jeden Request mit


def test_verfuegbarkeit_filtert_ungemeldete_monate():
    zeile = {"teil": "t", "prio": "1", "freq": "M", "cl": "HS", "cmd": "AG4", "melder": "DEU;BOL",
             "melder_je_call": "1", "partner": "ALLE", "flows": "X,M", "breakdown": "classic",
             "von": "2026-07", "bis": "heute", "perioden_je_call": "3"}
    verf = {(276, "202609"), (276, "202608"), (68, "202607")}   # Oktober bis Dezember noch nicht gemeldet
    abrufe = ab.erzeuge_abrufe(zeile, MELDER, FEST, verf)
    assert [(x.melder, x.perioden) for x in abrufe] == [((276,), ("202609", "202608", "202607")),
                                                        ((68,), ("202609", "202608", "202607"))]


def test_verfuegbarkeit_cache_und_felder(tmp_path):
    body = {"data": [{"reporterCode": 276, "period": 202609}, {"reporterCode": 68, "period": 202608}]}
    c, state, s = client(tmp_path, [Antwort(body=body), Antwort(body={"data": [{"x": 1}]})])
    paare = ab.verfuegbarkeit(c, state, "M", "HS", ["202608", "202609"], FEST)
    assert paare == {(276, "202609"), (68, "202608")}
    assert ab.verfuegbarkeit(c, state, "M", "HS", ["202608"], FEST) == paare   # aus dem Zwischenspeicher
    assert len(s.aufrufe) == 1
    with pytest.raises(SystemExit):   # unbekannte Felder -> laut abbrechen
        ab.verfuegbarkeit(c, state, "M", "HS", ["202610"], FEST)
