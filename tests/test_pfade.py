"""Tests für src/ci/gemeinsam/pfade.py (CI-135). Ohne Rohdaten: data/ liegt nicht im Repo."""

import re

from ci.gemeinsam.pfade import REPO_ROOT, quellen, rohdatei, umzug_alt_nach_neu


def test_quellen_csv_vollstaendig():
    q = quellen()
    assert q, "quellen.csv leer"
    for k, z in q.items():
        assert None not in z, f"{k}: mehr Felder als Spalten (Komma im Namen ohne Anführungszeichen?)"
        assert re.fullmatch(r"[a-z0-9_]+", k), k
        assert z["version"] and z["loader"], k


def test_jeder_loader_nennt_bekannte_kuerzel():
    """Ein Tippfehler im Kürzel fiele sonst erst beim Lauf auf."""
    bekannt = set(quellen())
    fehlt = []
    for f in (REPO_ROOT / "src" / "ci" / "loader").rglob("*.py"):
        for k in re.findall(r'roh(?:datei|ordner)\("([^"]+)"', f.read_text(encoding="utf-8")):
            if k not in bekannt:
                fehlt.append((f.name, k))
    assert not fehlt


def test_keine_festen_rohdatenpfade_in_loadern():
    """Seit 29.11.2026 fragen Loader den Pfad über das Kürzel ab (Ausnahme: ILO legt je Abruf einen Datumsordner an)."""
    treffer = []
    for f in (REPO_ROOT / "src" / "ci" / "loader").rglob("*.py"):
        for nr, zeile in enumerate(f.read_text(encoding="utf-8").splitlines(), 1):
            code = zeile.split("#", 1)[0]
            if re.search(r'["\']data/raw/|"data" / "raw"|Manuell_27-05|/home/julian', code) and f.name != "ilo.py":
                treffer.append(f"{f.relative_to(REPO_ROOT)}:{nr}")
    assert not treffer, treffer


def test_rohdatei_pfad_form():
    assert rohdatei("ghi", "x.xlsx") == REPO_ROOT / "data" / "raw" / "ghi" / quellen()["ghi"]["version"] / "x.xlsx"


def test_umzugsliste_eindeutig():
    m = umzug_alt_nach_neu()
    assert len(set(m.values())) == len(m)
    assert all(a.startswith("data/raw/") and n.startswith("data/") for a, n in m.items())
