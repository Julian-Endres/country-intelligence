"""
Repo-Pfade an einer Stelle (CI-188). Ersetzt Path(__file__).parents[n], das beim
Verschieben einer Datei still auf den falschen Ordner zeigt.
"""

from pathlib import Path


def _finde_repo_root() -> Path:
    for ordner in Path(__file__).resolve().parents:
        if (ordner / "pyproject.toml").is_file():
            return ordner
    raise RuntimeError(
        f"Keine pyproject.toml oberhalb von {__file__}. Paket editierbar installieren: pip install -e \".[dev]\"")


REPO_ROOT = _finde_repo_root()
