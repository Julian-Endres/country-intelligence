"""Folders of the search in one place. Code, rules and test questions are in git, working data is not.

WORK holds db_stand/ (written by db_stand.py), the working copy of the begriffe_/themen_ files and the backups.
"""
from pathlib import Path

from ci.gemeinsam.pfade import REPO_ROOT

CODE = Path(__file__).resolve().parent
TESTFRAGEN = CODE / "testfragen"
WORK = REPO_ROOT / "reports" / "suche" / "pilot"


def testdatei(name):
    """A path as given, otherwise a file name in testfragen/."""
    pfad = Path(name)
    return pfad if pfad.exists() else TESTFRAGEN / name
