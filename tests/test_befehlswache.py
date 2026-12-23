"""Tests für .claude/hooks/befehlswache.py (H1, N34). Startet den Hook wie Claude Code: JSON auf stdin, Exit 2 = gesperrt."""

import json
import subprocess
import sys
import time
from pathlib import Path

import pytest

HOOK = Path(__file__).resolve().parents[1] / ".claude" / "hooks" / "befehlswache.py"

GESPERRT = [
    # schon vor dem 23.12. gesperrt
    "git add .", "cd x && git commit -m a", "git -C /tmp push", "psql -c 'select 1'", "echo a | psql",
    "python3 -m ci.agent.apply", "python3 src/ci/agent/review.py", "ls x 2>/dev/null", "rsync -a --delete a b",
    "rm -rf x", "rm -fr x", "cat .env",
    # Lücken aus N34
    "git --no-pager commit -m a", "git -c user.name=x --no-pager add a", 'git -C "/a b" push',
    "/opt/homebrew/bin/psql country_intelligence", "/usr/bin/git push", "venv/bin/python3 -m ci.loader.pwt",
    "rm -r data/raw", "rm -R x", "rm -v -r x", "rm x --recursive", "dropdb country_intelligence", "createdb test",
    "/opt/homebrew/bin/pg_restore -d country_intelligence a.dump",
    "python3 -m ci.loader.polity5 --schreiben", "python3 -u -m ci.loader.who.who --codes a --schreiben | tee -a l.log",
    "python3 -m ci.gemeinsam.laender.countries --schreiben", "python3 scripts/rohdaten_umzug.py l.csv --ausfuehren",
    # alte Loader schreiben ohne Schalter
    "python3 -m ci.loader.pwt", "python3 src/ci/loader/vdem.py", "caffeinate -i python3 -u -m ci.loader.wb.wdi --rohdaten 2026-11-29",
    "python3 -m ci.loader.pwt --trocken", "python3 -m ci.loader.gibtesnicht",
    # verpackt
    "echo a\ngit commit -m a", "git \\\n  commit -m a", "PGPASSWORD=x psql", "sudo -u postgres dropdb x", "env A=1 git push",
    'bash -c "git push"', "zsh -lc 'psql x'", "if true; then git push; fi", "echo $(git push)",
]

ERLAUBT = [
    'scripts/db_lesen.sh "select 1"', 'bash scripts/db_lesen.sh "SELECT count(*) FROM indicators"',
    "git status --short", "git --no-pager log -5", "git --no-pager diff docs/BEFEHLE.md", "git log --grep commit",
    "git -C /tmp log --oneline", "git show 9c26272",
    "grep -rn psql docs", "grep -n -- --schreiben src/ci/loader/fh.py", "ls src/ci/loader", "which dropdb",
    "rm logs/a.log", "rm -f a-r.txt", "ls -r", "rsync -a a/ b/",
    "python3 -m ci.loader.polity5", "python3 -m ci.loader.polity5 --datei x.xls",
    "python3 -m ci.loader.wb.wdi --trocken --limit 3", "python3 -m ci.loader.nachlader --plan",
    "python3 -m ci.gemeinsam.laender.countries", "python3 -m py_compile src/ci/loader/pwt.py",
    "python3 -m pytest tests/loader", "TROCKEN=1 bash scripts/serien/serie_2026-12-02_igo.sh",
    "python3 scripts/kontext_kurz.py --pruefen", "sed -n 1,20p src/ci/loader/vdem.py",
]


def wache(eingabe: str) -> subprocess.CompletedProcess:
    return subprocess.run([sys.executable, str(HOOK)], input=eingabe, capture_output=True, text=True)


def befehl(text: str) -> subprocess.CompletedProcess:
    return wache(json.dumps({"tool_input": {"command": text}}))


@pytest.mark.parametrize("text", GESPERRT)
def test_gesperrt(text):
    e = befehl(text)
    assert e.returncode == 2, text
    assert "hat gesperrt" in e.stderr, e.stderr


@pytest.mark.parametrize("text", ERLAUBT)
def test_erlaubt(text):
    e = befehl(text)
    assert e.returncode == 0, e.stderr


@pytest.mark.parametrize("eingabe", ["", "{}", "kein json", '{"tool_input": {"command": null}}'])
def test_unlesbar_wird_gesperrt(eingabe):
    e = wache(eingabe)
    assert e.returncode == 2
    assert "nicht lesbar" in e.stderr


def test_langer_befehl_bleibt_schnell():
    """Verschachtelte Muster können bei langen Befehlen hängen; der Hook läuft vor jedem Befehl."""
    start = time.monotonic()
    befehl("env " * 2000 + "A=1 " * 2000 + "/a" * 5000)
    befehl("sudo -u a " * 2000 + "x")
    befehl("python3 -c 'x = 1'\n" * 2000 + "a/b/c-d " * 5000)
    assert time.monotonic() - start < 5
