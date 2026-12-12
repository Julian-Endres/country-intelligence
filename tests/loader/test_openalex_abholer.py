"""Tests für den OpenAlex-Abholer (ohne Netz, mit nachgebauten Antworten)."""
import datetime as dt
import gzip
import json

import pytest

from ci.loader import openalex_abholer as o

KEY = "geheim123"


class Antwort:
    def __init__(self, status=200, body=None, text=""):
        self.status_code = status
        self.content = json.dumps(body).encode() if body is not None else text.encode()
        self.text = text or (self.content.decode() if self.content else "")

    def json(self):
        return json.loads(self.content)


class Sitzung:
    """Antworten nach Reihenfolge; merkt sich die Parameter jeder Anfrage."""
    def __init__(self, antworten):
        self.antworten, self.aufrufe, self.headers = list(antworten), [], {}

    def get(self, url, params=None, timeout=None):
        self.aufrufe.append(dict(params))
        return self.antworten.pop(0)


def seite(gruppen, count=100, cursor=None):
    return {"meta": {"count": count, "groups_count": len(gruppen), "next_cursor": cursor}, "group_by": gruppen}


def g(key, n=1):
    return {"key": key, "key_display_name": key, "count": n}


def client(antworten, state=None, tmp_path=None, **kw):
    state = state if state is not None else o.lade_state(tmp_path / "s.json")
    return o.Client(KEY, state, state_pfad=tmp_path / "s.json", sleep=0, session=Sitzung(antworten), **kw)


ABRUF = o.Abruf("1_land_jahr", 2020, "", "publication_year:2020", "authorships.countries:include_unknown")


def test_blaettert_bis_kein_cursor(tmp_path):
    c = client([Antwort(body=seite([g("https://openalex.org/countries/DE")], cursor="c2")),
                Antwort(body=seite([g("https://openalex.org/countries/PE"), g("unknown")]))], tmp_path=tmp_path)
    seiten, gruppen, count = o.hole_alle_seiten(ABRUF, c)
    assert len(seiten) == 2 and len(gruppen) == 3 and count == 100
    assert [a["cursor"] for a in c.http.aufrufe] == ["*", "c2"]
    assert all(a["per_page"] == 200 for a in c.http.aufrufe)


def test_ablage_ohne_schluessel_und_laenderliste(tmp_path):
    state = o.lade_state(tmp_path / "s.json")
    c = client([Antwort(body=seite([g("https://openalex.org/countries/DE"), g("https://openalex.org/countries/BO"),
                                    g("https://openalex.org/countries/UNKNOWN")]))], state=state, tmp_path=tmp_path)
    zaehler = {"ok": 0, "leer": 0, "fehler": 0, "gruppen": 0}
    o.hole(ABRUF, c, state, zaehler, roh_dir=tmp_path / "roh")
    assert zaehler["ok"] == 1 and zaehler["gruppen"] == 3
    assert state["laender"]["1_land_jahr|2020"] == ["BO", "DE"]
    datei = next((tmp_path / "roh").rglob("*.json.gz"))
    roh = gzip.open(datei, "rt", encoding="utf-8").read()
    assert KEY not in roh and KEY not in json.dumps(state)
    assert json.loads(roh)["meta"]["filter"] == "publication_year:2020"


def test_leer_ist_eigener_status(tmp_path):
    state = o.lade_state(tmp_path / "s.json")
    c = client([Antwort(body=seite([], count=0))], state=state, tmp_path=tmp_path)
    zaehler = {"ok": 0, "leer": 0, "fehler": 0, "gruppen": 0}
    o.hole(ABRUF, c, state, zaehler, roh_dir=tmp_path / "roh")
    assert zaehler["leer"] == 1 and state["abrufe"][ABRUF.schluessel()]["status"] == "leer"


def test_antwort_ohne_group_by_ist_fehler(tmp_path):
    c = client([Antwort(body={"meta": {"count": 5}, "results": []})], tmp_path=tmp_path)
    with pytest.raises(o.AbrufFehler, match="group_by"):
        o.hole_alle_seiten(ABRUF, c)


def test_4xx_nicht_wiederholt_und_schluessel_bereinigt(tmp_path):
    c = client([Antwort(status=400, text=f"Invalid filter, api_key={KEY}")], tmp_path=tmp_path)
    with pytest.raises(o.AbrufFehler) as e:
        c.get({"filter": "x"})
    assert "400" in str(e.value) and KEY not in str(e.value)
    assert len(c.http.aufrufe) == 1


def test_429_ist_kontingent(tmp_path):
    c = client([Antwort(status=429, text="Too Many Requests")], tmp_path=tmp_path)
    with pytest.raises(o.KontingentErschoepft):
        c.get({"filter": "x"})


def test_tageslimit(tmp_path):
    c = client([], tmp_path=tmp_path, limit=0)
    with pytest.raises(o.KontingentErschoepft):
        c.get({"filter": "x"})


def test_ohne_schluessel_abbruch(tmp_path):
    with pytest.raises(SystemExit, match="OPENALEX_KEY"):
        o.Client("", o.lade_state(tmp_path / "s.json"))


def test_land_jahr_wartet_auf_laenderliste():
    zeilen = o.lese_auftraege()
    z2 = next(z for z in zeilen if z["ebene"] == "land_jahr")
    state = {"abrufe": {}, "laender": {}}
    abrufe, wartend = o.erzeuge_abrufe(z2, state)
    assert abrufe == [] and len(wartend) == int(z2["bis"]) - int(z2["von"]) + 1
    state["laender"][f"{z2['quelle_teil']}|2020"] = ["BO", "DE"]
    abrufe, _ = o.erzeuge_abrufe(z2, state)
    assert [a.land for a in abrufe] == ["BO", "DE"] and "authorships.countries:bo" in abrufe[0].filter


def test_land_code_unerwartetes_format():
    assert o.land_code("https://openalex.org/countries/DE") == "DE"
    assert o.land_code("https://openalex.org/countries/UNKNOWN") is None
    with pytest.raises(o.AbrufFehler):
        o.land_code("https://openalex.org/countries/Deutschland")


def test_faellig_nach_rhythmus():
    state = {"abrufe": {ABRUF.schluessel(): {"status": "ok", "abgerufen": "2026-12-01T00:00:00+00:00"}}}
    assert not o.faellig(ABRUF, state, dt.date(2026, 12, 12), 90)
    assert o.faellig(ABRUF, state, dt.date(2027, 3, 2), 90)
    state["abrufe"][ABRUF.schluessel()]["status"] = "fehler"
    assert o.faellig(ABRUF, state, dt.date(2026, 12, 12), 90)


def test_auftragsliste_gueltig():
    zeilen = o.lese_auftraege()
    assert zeilen[0]["ebene"] == "jahr"
    assert {z["ebene"] for z in zeilen} <= o.EBENEN


def test_lauf_mit_runden(tmp_path, monkeypatch):
    """Ein Lauf holt Teil 1 und danach im selben Lauf die land_jahr-Abrufe."""
    csv_pfad = tmp_path / "auftraege.csv"
    csv_pfad.write_text(",".join(o.SPALTEN) + "\n"
                        "1_land_jahr,jahr,publication_year:{jahr},authorships.countries,,2020,2020,90,t\n"
                        '2_feld,land_jahr,"publication_year:{jahr},authorships.countries:{land}",'
                        "primary_topic.field.id,1_land_jahr,2020,2020,180,t\n", encoding="utf-8")
    monkeypatch.setattr(o, "AUFTRAEGE_CSV", csv_pfad)
    monkeypatch.setattr(o, "STATE_FILE", tmp_path / "state.json")
    monkeypatch.setattr(o, "LOG_FILE", tmp_path / "lauf.log")
    monkeypatch.setattr(o, "ROH_DIR", tmp_path / "roh")
    monkeypatch.setattr(o, "SLEEP", 0)
    monkeypatch.setenv("OPENALEX_KEY", KEY)
    antworten = [Antwort(body=seite([g("https://openalex.org/countries/DE"), g("https://openalex.org/countries/PE")])),
                 Antwort(body=seite([g("https://openalex.org/fields/17")])),
                 Antwort(body=seite([g("https://openalex.org/fields/27")]))]
    sitzung = Sitzung(antworten)
    monkeypatch.setattr(o.requests, "Session", lambda: sitzung)
    assert o.main([]) == 0
    state = json.loads((tmp_path / "state.json").read_text(encoding="utf-8"))
    assert {k for k, v in state["abrufe"].items() if v["status"] == "ok"} == \
        {"1_land_jahr|2020|", "2_feld|2020|DE", "2_feld|2020|PE"}
    assert len(list((tmp_path / "roh").rglob("*.json.gz"))) == 3


def test_fehler_bei_laenderschluessel_legt_nichts_ab(tmp_path):
    state = o.lade_state(tmp_path / "s.json")
    c = client([Antwort(body=seite([g("https://openalex.org/countries/Deutschland")]))], state=state, tmp_path=tmp_path)
    zaehler = {"ok": 0, "leer": 0, "fehler": 0, "gruppen": 0}
    o.hole(ABRUF, c, state, zaehler, roh_dir=tmp_path / "roh")
    assert zaehler == {"ok": 0, "leer": 0, "fehler": 1, "gruppen": 0}
    assert not (tmp_path / "roh").exists()


def test_zweiter_abruf_am_selben_tag_ueberschreibt_nicht(tmp_path):
    seiten = [seite([g("https://openalex.org/countries/DE")])]
    r1, _ = o.lege_ab(ABRUF, seiten, "2026-12-12T15:55:31+00:00", tmp_path)
    r2, _ = o.lege_ab(ABRUF, seiten, "2026-12-12T16:10:02+00:00", tmp_path)
    assert r1 != r2 and r2.endswith("2020_161002.json.gz")
    with pytest.raises(o.AbrufFehler, match="existiert schon"):
        o.lege_ab(ABRUF, seiten, "2026-12-12T16:10:02+00:00", tmp_path)
