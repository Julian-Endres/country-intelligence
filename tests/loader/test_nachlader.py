"""Tests für den Nachlader (ohne Netz, mit nachgebauten Antworten)."""
import datetime as dt
import json

import pytest

from ci.loader import nachlader as n


class Antwort:
    def __init__(self, status=200, headers=None, content=b"", url="https://x.test/datei.zip"):
        self.status_code, self.headers, self.content, self.url = status, headers or {}, content, url

    def iter_content(self, chunk_size):
        yield self.content

    def json(self):
        return json.loads(self.content)

    def close(self):
        pass


class Sitzung:
    """Gibt je (Methode, URL) die hinterlegte Antwort zurück und zählt die Aufrufe."""
    def __init__(self, antworten):
        self.antworten, self.aufrufe, self.headers = antworten, [], {}

    def request(self, methode, url, **kw):
        self.aufrufe.append((methode, url))
        return self.antworten[(methode, url)]


ZEILE = {"kuerzel": "test_q", "check": "head", "ziel": "https://x.test/datei.zip", "auswahl": "",
         "rhythmus_tage": "7", "lizenz": "CC BY 4.0", "beschreibung": "Test"}


def client(antworten):
    return n.Client(session=Sitzung(antworten), pause=0)


def kopf(etag="abc", laenge=4):
    return {"ETag": f'"{etag}"', "Last-Modified": "Mon, 16 Nov 2026 01:08:49 GMT", "Content-Length": str(laenge)}


def test_neue_ausgabe_eigener_ordner_und_unveraendert(tmp_path, monkeypatch):
    monkeypatch.setattr(n, "RESERVE_GB", 0)
    c = client({("HEAD", ZEILE["ziel"]): Antwort(headers=kopf()),
                ("GET", ZEILE["ziel"]): Antwort(headers=kopf(), content=b"DATA")})
    state = {"quellen": {}}
    assert n.bearbeite(ZEILE, c, state, plan=False, roh=tmp_path) == "neu"
    ordner = tmp_path / "test_q" / f"2026-11-16_{n.hashlib.sha1(b'abc').hexdigest()[:8]}"
    assert (ordner / "datei.zip").read_bytes() == b"DATA"
    meta = json.loads((ordner / "_abruf.json").read_text(encoding="utf-8"))
    assert meta["dateien"][0]["bytes"] == 4 and meta["lizenz"] == "CC BY 4.0"
    # zweiter Lauf: gleiche Ausgabe, kein Download
    assert n.bearbeite(ZEILE, c, state, plan=False, roh=tmp_path) == "unveraendert"
    assert [a for a in c.http.aufrufe if a[0] == "GET"] == [("GET", ZEILE["ziel"])]


def test_neue_ausgabe_neuer_ordner_alter_bleibt(tmp_path, monkeypatch):
    monkeypatch.setattr(n, "RESERVE_GB", 0)
    state = {"quellen": {}}
    for etag, inhalt in (("v1", b"AAAA"), ("v2", b"BBBB")):
        c = client({("HEAD", ZEILE["ziel"]): Antwort(headers=kopf(etag)),
                    ("GET", ZEILE["ziel"]): Antwort(headers=kopf(etag), content=inhalt)})
        assert n.bearbeite(ZEILE, c, state, plan=False, roh=tmp_path) == "neu"
    ordner = sorted((tmp_path / "test_q").iterdir())
    assert len(ordner) == 2
    assert {(o / "datei.zip").read_bytes() for o in ordner} == {b"AAAA", b"BBBB"}


def test_abgebrochener_download_ist_fehler(tmp_path, monkeypatch):
    monkeypatch.setattr(n, "RESERVE_GB", 0)
    c = client({("HEAD", ZEILE["ziel"]): Antwort(headers=kopf(laenge=100)),
                ("GET", ZEILE["ziel"]): Antwort(headers=kopf(laenge=100), content=b"kurz")})
    state = {"quellen": {}}
    with pytest.raises(n.QuellenFehler, match="erwartet"):
        n.bearbeite(ZEILE, c, state, plan=False, roh=tmp_path)
    assert state["quellen"] == {}  # nichts als erledigt vermerkt


def test_plan_laedt_nichts(tmp_path):
    c = client({("HEAD", ZEILE["ziel"]): Antwort(headers=kopf())})
    state = {"quellen": {}}
    assert n.bearbeite(ZEILE, c, state, plan=True, roh=tmp_path) == "neu (plan)"
    assert not any(tmp_path.iterdir()) and state["quellen"] == {}


def test_4xx_wird_nicht_wiederholt():
    c = client({("HEAD", ZEILE["ziel"]): Antwort(status=404)})
    with pytest.raises(n.QuellenFehler, match="404"):
        n.check_head(c, ZEILE)
    assert len(c.http.aufrufe) == 1


def test_ohne_etag_und_last_modified_ist_fehler():
    c = client({("HEAD", ZEILE["ziel"]): Antwort(headers={"Content-Length": "4"})})
    with pytest.raises(n.QuellenFehler, match="Änderung nicht erkennbar"):
        n.check_head(c, ZEILE)


def test_dateiname_ohne_pfadteile():
    r = Antwort(headers={"Content-Disposition": 'attachment; filename="../../boese.xlsx"'})
    assert n.dateiname_aus(r, "https://x.test/download") == "boese.xlsx"


def test_faellig_nach_rhythmus():
    heute = dt.date(2026, 12, 11)
    state = {"quellen": {"test_q": {"status": "unveraendert", "geprueft": "2026-12-08T04:00:00+00:00"}}}
    assert not n.faellig(ZEILE, state, heute)
    state["quellen"]["test_q"]["geprueft"] = "2026-12-04T04:00:00+00:00"
    assert n.faellig(ZEILE, state, heute)
    state["quellen"]["test_q"]["status"] = "fehler"
    state["quellen"]["test_q"]["geprueft"] = "2026-12-11T04:00:00+00:00"
    assert n.faellig(ZEILE, state, heute)


def test_auftragsliste_gueltig():
    zeilen = n.lese_auftraege()
    assert {z["check"] for z in zeilen} <= n.CHECK_TYPEN
    assert all(z["lizenz"] for z in zeilen)


# ─── Check link (12.12.) ──────────────────────────────────────────────────────

SEITE = "https://x.test/bulk"
LINK_ZEILE = {**ZEILE, "kuerzel": "test_link", "check": "link", "ziel": SEITE,
              "auswahl": r"/bdds/(?P<ausgabe>\d{6})/(SDG|OPRI)\.zip$"}
HTML = (b'<a href="https://x.test/bdds/202602/SDG.zip">alt</a>'
        b'<a href="/bdds/202611/SDG.zip">SDG</a> <a href="/bdds/202611/OPRI.zip">OPRI</a>'
        b'<a href="/bdds/202611/Background.pdf">PDF</a>')


def test_link_nimmt_nur_neueste_ausgabe():
    c = client({("GET", SEITE): Antwort(content=HTML, url=SEITE)})
    ausgabe, _, dateien = n.check_link(c, LINK_ZEILE)
    assert [u for u, _ in dateien] == ["https://x.test/bdds/202611/OPRI.zip", "https://x.test/bdds/202611/SDG.zip"]
    assert "202602" not in ausgabe


def test_link_ohne_treffer_ist_fehler():
    c = client({("GET", SEITE): Antwort(content=b"<html><div id='app'></div></html>", url=SEITE)})
    with pytest.raises(n.QuellenFehler, match="kein Link passt"):
        n.check_link(c, LINK_ZEILE)


def test_link_ohne_muster_ist_fehler():
    with pytest.raises(n.QuellenFehler, match="braucht ein Muster"):
        n.check_link(client({}), {**LINK_ZEILE, "auswahl": ""})


def test_link_neue_ausgabe_laedt_und_bleibt_dann_unveraendert(tmp_path, monkeypatch):
    monkeypatch.setattr(n, "RESERVE_GB", 0)
    sdg, opri = "https://x.test/bdds/202611/SDG.zip", "https://x.test/bdds/202611/OPRI.zip"
    c = client({("GET", SEITE): Antwort(content=HTML, url=SEITE),
                ("GET", sdg): Antwort(content=b"S", url=sdg, headers={"Content-Length": "1"}),
                ("GET", opri): Antwort(content=b"O", url=opri, headers={"Content-Length": "1"})})
    state = {"quellen": {}}
    assert n.bearbeite(LINK_ZEILE, c, state, plan=False, roh=tmp_path) == "neu"
    (ordner,) = (tmp_path / "test_link").iterdir()
    assert {p.name for p in ordner.iterdir()} == {"SDG.zip", "OPRI.zip", "_abruf.json"}
    assert n.bearbeite(LINK_ZEILE, c, state, plan=False, roh=tmp_path) == "unveraendert"
