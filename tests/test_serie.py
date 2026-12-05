"""Tests für ci.agent.serie (CI-205): Kosten und Gesamtgrenze einer Serie unabhängig von der Locale.

Künstliche Lauf-Ordner, keine echten Läufe. Die Werte 0.43, 0.56, 0.20 sind die der Nachtserie 30.11.
(Summe 1.19, das alte Skript meldete 0,00).

Aufruf (Shell, Repo-Wurzel): LC_ALL=de_DE.UTF-8 python3 -m pytest tests/test_serie.py -q
"""
import json
import os
import subprocess
import sys
import time

import pytest

from ci.agent import serie

DE = "de_DE.UTF-8"


def de_verfuegbar():
    r = subprocess.run(["locale", "-a"], capture_output=True, text=True)
    return DE in r.stdout


braucht_de = pytest.mark.skipif(not de_verfuegbar(), reason=f"Locale {DE} fehlt auf diesem Rechner")


def env_de():
    return {**os.environ, "LC_ALL": DE, "LANG": DE}


def lauf(runs, name, kosten=None, json_kosten=True, status="success"):
    d = runs / name
    d.mkdir()
    k = f"{kosten:.2f} USD" if kosten is not None else "unbekannt"
    zeile = (f"Status: {status}, Modell: claude-sonnet, Turns: 3, Dauer: 1.0 min, Kosten (rechnerisch): {k}"
             if status == "success" else "Status: abgebrochen, Fehler: usage limit")
    (d / "protokoll.md").write_text(f"# Auftrag\n\nx\n\n_{zeile}_\n", encoding="utf-8")
    if json_kosten and kosten is not None:
        (d / "kosten.json").write_text(json.dumps({"total_cost_usd": kosten}), encoding="utf-8")
    return d


@pytest.fixture
def serie_30_11(tmp_path):
    runs = tmp_path / "runs"
    runs.mkdir()
    alt = lauf(runs, "2026-11-29_2200_alt", 5.00)          # vor der Marke, zählt nicht
    os.utime(alt / "protokoll.md", (time.time() - 3600,) * 2)
    marke = tmp_path / ".serie.start"
    marke.touch()
    os.utime(marke, (time.time() - 60,) * 2)
    lauf(runs, "2026-11-30_0130_coldat", 0.43)
    lauf(runs, "2026-11-30_0132_marpor", 0.56)
    lauf(runs, "2026-11-30_0138_dasid", 0.20, json_kosten=False)  # nur Protokollzeile
    return runs, marke


def cli(runs, marke, *args, env=None):
    return subprocess.run([sys.executable, "-m", "ci.agent.serie", *args, "--seit", str(marke), "--runs", str(runs)],
                          capture_output=True, text=True, env=env)


# --- Kontrollfall: das alte Muster ist wirklich kaputt (belegt die Ursache, nicht den Fix) ---

@braucht_de
def test_altes_awk_muster_liest_punkt_unter_de_als_null():
    eingabe = "Kosten (rechnerisch): 0.43\nKosten (rechnerisch): 0.56\nKosten (rechnerisch): 0.20\n"
    awk = ["awk", '{s+=$3} END{printf "%.2f", s+0}']
    de = subprocess.run(awk, input=eingabe, capture_output=True, text=True, env=env_de()).stdout
    c = subprocess.run(awk, input=eingabe, capture_output=True, text=True, env={**os.environ, "LC_ALL": "C"}).stdout
    assert c == "1.19"
    assert de == "0,00", f"Kontrollfall: erwartet 0,00 unter {DE}, bekommen {de!r}"


# --- Funktionen ---

def test_kosten_summe(serie_30_11):
    runs, marke = serie_30_11
    summe, warnungen = serie.kosten_serie(runs, marke)
    assert round(summe, 2) == 1.19
    assert len(warnungen) == 1 and "dasid" in warnungen[0]


def test_abgebrochen_ohne_kosten_zaehlt_null_mit_warnung(serie_30_11):
    runs, marke = serie_30_11
    lauf(runs, "2026-11-30_0140_limit", status="abgebrochen")
    summe, warnungen = serie.kosten_serie(runs, marke)
    assert round(summe, 2) == 1.19
    assert any("abgebrochen" in w for w in warnungen)


def test_regulaerer_lauf_ohne_kosten_ist_fehler(serie_30_11):
    runs, marke = serie_30_11
    d = runs / "2026-11-30_0141_ohne"
    d.mkdir()
    (d / "protokoll.md").write_text("_Status: success, Kosten (rechnerisch): unbekannt_\n", encoding="utf-8")
    with pytest.raises(serie.KostenUnbekannt):
        serie.kosten_serie(runs, marke)


@pytest.mark.parametrize("text", ["2,5", "", "abc", "-1"])
def test_grenze_mit_komma_oder_unsinn_ist_fehler(text):
    with pytest.raises(ValueError):
        serie.grenze_lesen(text)


# --- CLI unter deutscher Locale (der eigentliche Test für CI-205) ---

@braucht_de
def test_cli_kosten_unter_de(serie_30_11):
    runs, marke = serie_30_11
    r = cli(runs, marke, "kosten", env=env_de())
    assert r.returncode == 0, r.stderr
    assert r.stdout.strip() == "1.19"


@braucht_de
@pytest.mark.parametrize("grenze, erwartet", [("2.5", 0), ("1.19", 1), ("1.0", 1)])
def test_cli_frei_unter_de(serie_30_11, grenze, erwartet):
    runs, marke = serie_30_11
    r = cli(runs, marke, "frei", "--grenze", grenze, env=env_de())
    assert r.returncode == erwartet, r.stderr


@braucht_de
@pytest.mark.parametrize("args", [["frei", "--grenze", "2,5"], ["frei"]])
def test_cli_fehler_heisst_nicht_starten(serie_30_11, args):
    runs, marke = serie_30_11
    r = cli(runs, marke, *args, env=env_de())
    assert r.returncode == 2 and "FEHLER" in r.stderr


def test_cli_fehlende_marke_heisst_nicht_starten(serie_30_11, tmp_path):
    runs, _ = serie_30_11
    r = cli(runs, tmp_path / "gibt_es_nicht", "frei", "--grenze", "2.5")
    assert r.returncode == 2 and "Startmarke fehlt" in r.stderr


# --- Bausteine der README-Vorlage in bash unter deutscher Locale ---

@braucht_de
def test_vorlage_bash_unter_de(serie_30_11):
    runs, marke = serie_30_11
    skript = f'''
kosten_serie() {{ python3 -m ci.agent.serie kosten --seit "$MARKE" --runs "$OUT"; }}
budget_frei()  {{ python3 -m ci.agent.serie frei --seit "$MARKE" --runs "$OUT" --grenze "$GRENZE_USD"; }}
OUT="{runs}"; MARKE="{marke}"
GRENZE_USD=2.5; budget_frei && echo "frei $(kosten_serie)" || echo "stopp"
GRENZE_USD=1.0; budget_frei && echo "frei" || echo "stopp $(kosten_serie)"
'''
    r = subprocess.run(["bash", "-c", skript], capture_output=True, text=True,
                       env={**env_de(), "PATH": os.path.dirname(sys.executable) + os.pathsep + os.environ["PATH"]})
    assert r.stdout.split("\n")[:2] == ["frei 1.19", "stopp 1.19"], r.stdout + r.stderr
