"""
Repo- und Rohdaten-Pfade an einer Stelle (CI-188, CI-135).

REPO_ROOT ersetzt Path(__file__).parents[n], das beim Verschieben einer Datei still auf den
falschen Ordner zeigt.

Rohdaten liegen seit 29.11.2026 flach nach Quelle: data/raw/<kürzel>/<version>/<datei>.
Kürzel und Version stehen in quellen.csv (eine Zeile je Quelle, die ein Loader liest).
Loader fragen den Pfad über rohdatei("ghi", "2025_global Hunger index.xlsx") ab, nie fest.
Belege für den Sekretär liegen flach in data/reference/ (REFERENZ).
Backups liegen neben dem Repo in ../country-intelligence-backups/ (BACKUPS).
"""

import csv
import os
from functools import lru_cache
from pathlib import Path


def _finde_repo_root() -> Path:
    for ordner in Path(__file__).resolve().parents:
        if (ordner / "pyproject.toml").is_file():
            return ordner
    raise RuntimeError(
        f"Keine pyproject.toml oberhalb von {__file__}. Paket editierbar installieren: pip install -e \".[dev]\"")


REPO_ROOT = _finde_repo_root()
ROHDATEN = REPO_ROOT / "data" / "raw"
REFERENZ = REPO_ROOT / "data" / "reference"
QUELLEN = Path(__file__).resolve().parent / "quellen.csv"
UMZUG = Path(__file__).resolve().parent / "rohdaten_umzug.csv"
# Backups liegen seit 29.11.2026 außerhalb des Repos (CI-188 Stufe E); abweichender Ort per CI_BACKUPS
BACKUPS = Path(os.environ.get("CI_BACKUPS", REPO_ROOT.parent / "country-intelligence-backups"))


@lru_cache(maxsize=1)
def quellen() -> dict[str, dict]:
    """kuerzel → Zeile aus quellen.csv."""
    with QUELLEN.open(newline="", encoding="utf-8") as f:
        zeilen = list(csv.DictReader(f))
    out = {z["kuerzel"]: z for z in zeilen}
    if len(out) != len(zeilen):
        raise RuntimeError(f"{QUELLEN.name}: Kürzel doppelt")
    return out


def rohordner(kuerzel: str) -> Path:
    """data/raw/<kürzel>/<version>/ der Version, die der Loader liest."""
    q = quellen().get(kuerzel)
    if q is None:
        raise KeyError(f"Kürzel {kuerzel!r} fehlt in {QUELLEN.name}")
    return ROHDATEN / kuerzel / q["version"]


def rohdatei(kuerzel: str, *teile: str) -> Path:
    """Pfad einer Rohdatei. Existenz prüft der Loader (mit eigener Fehlermeldung)."""
    return rohordner(kuerzel).joinpath(*teile)


@lru_cache(maxsize=1)
def umzug_alt_nach_neu() -> dict[str, str]:
    """Alte Pfade (vor dem 29.11.2026, relativ zur Repo-Wurzel) → neue. Für alte Belege und Läufe."""
    with UMZUG.open(newline="", encoding="utf-8") as f:
        return {z["alt"]: z["neu"] for z in csv.DictReader(f)}
