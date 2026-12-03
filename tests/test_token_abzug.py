"""Tests für scripts/token_abzug.py mit künstlichen Sitzungsdateien (keine echten Verläufe).

Aufruf (Shell, Repo-Wurzel): python3 -m pytest tests/test_token_abzug.py -q
"""
import csv
import importlib.util
import json
import subprocess
import sys
from pathlib import Path

SKRIPT = Path(__file__).resolve().parent.parent / "scripts" / "token_abzug.py"
spec = importlib.util.spec_from_file_location("token_abzug", SKRIPT)
ta = importlib.util.module_from_spec(spec)
spec.loader.exec_module(ta)


def schritt(sid, mid, zeit, modell, cache_read, output=100, seite=False, werkzeug=None):
    content = [{"type": "tool_use", "id": f"tu_{mid}", "name": werkzeug, "input": {"file_path": "a.md"}}] \
        if werkzeug else [{"type": "text", "text": "ok"}]
    return {"type": "assistant", "sessionId": sid, "requestId": f"req_{mid}", "timestamp": zeit,
            "isSidechain": seite, "message": {"id": mid, "model": modell, "content": content,
                                              "usage": {"input_tokens": 10, "output_tokens": output,
                                                        "cache_read_input_tokens": cache_read,
                                                        "cache_creation_input_tokens": 0}}}


def baue_quelle(wurzel):
    p = wurzel / "-Users-x-Projekte-country-intelligence"
    p.mkdir(parents=True)
    a = [{"type": "user", "sessionId": "s-a", "timestamp": "2026-12-02T10:00:00Z",
          "message": {"role": "user", "content": "<wake>Systemnachricht</wake>"}},
         schritt("s-a", "m1", "2026-12-02T10:00:01Z", "claude-opus-5-5", 100_000, werkzeug="Read"),
         schritt("s-a", "m1", "2026-12-02T10:00:01Z", "claude-opus-5-5", 100_000, werkzeug="Read"),  # Doppelzeile
         schritt("s-a", "m2", "2026-12-02T10:01:00Z", "claude-sonnet-5-5", 300_000),
         schritt("s-a", "m3", "2026-12-02T10:02:00Z", "claude-haiku-5-5", 900_000, seite=True),
         {"type": "ai-title", "sessionId": "s-a", "aiTitle": "KI-Titel"},
         {"type": "custom-title", "sessionId": "s-a", "customTitle": "Token-Abzug je Thread"}]
    b = [{"type": "user", "sessionId": "s-b", "timestamp": "2026-12-02T11:00:00Z",
          "message": {"role": "user", "content": "Bitte prüfe den Loader"}},
         schritt("s-b", "m9", "2026-12-02T11:00:05Z", "claude-sonnet-5-5", 20_000)]
    for name, zeilen in (("s-a.jsonl", a), ("s-b.jsonl", b)):
        (p / name).write_text("".join(json.dumps(z) + "\n" for z in zeilen), encoding="utf-8")


def lauf(tmp_path):
    quelle, ziel = tmp_path / "quelle", tmp_path / "ziel"
    baue_quelle(quelle)
    r = subprocess.run([sys.executable, str(SKRIPT), "--von", "2026-12-01", "--bis", "2026-12-03",
                        "--quelle", str(quelle), "--ziel", str(ziel)], capture_output=True, text=True)
    assert r.returncode == 0, r.stderr
    return ziel, r.stdout


def lies(p):
    with open(p, encoding="utf-8") as f:
        return list(csv.DictReader(f))


def test_threads_datei(tmp_path):
    ziel, out = lauf(tmp_path)
    t = lies(next(ziel.glob("*_token_threads.csv")))
    assert [r["session_id"] for r in t] == ["s-a", "s-b"]          # teuerste zuerst
    a = {r["session_id"]: r for r in t}["s-a"]
    assert a["titel"] == "Token-Abzug je Thread" and a["titel_quelle"] == "custom-title"
    assert a["schritte"] == "3" and a["schritte_nebenzweig"] == "1"   # Doppelzeile zusammengefasst
    assert a["kontext_max"] == "300010"                             # Nebenzweig (900.010) nicht im Kontext
    assert a["opus_schritte"] == "1"
    b = {r["session_id"]: r for r in t}["s-b"]
    assert b["titel"] == "Bitte prüfe den Loader" and b["titel_quelle"] == "erste_nachricht"
    assert b["opus_anteil_usd_pct"] == "0.0"
    assert "Kontrolle Threads" in out


def test_threads_summe_gleich_schritte(tmp_path):
    ziel, _ = lauf(tmp_path)
    s = lies(next(ziel.glob("*_token_schritte.csv")))
    t = lies(next(ziel.glob("*_token_threads.csv")))
    assert sum(int(r["schritte"]) for r in t) == len(s)
    assert abs(sum(float(r["usd_rechnerisch"]) for r in t) - sum(float(r["usd_rechnerisch"]) for r in s)) < 1e-3
    a = next(r for r in t if r["session_id"] == "s-a")
    opus = sum(float(r["usd_rechnerisch"]) for r in s if r["session_id"] == "s-a" and "opus" in r["modell"])
    alle = sum(float(r["usd_rechnerisch"]) for r in s if r["session_id"] == "s-a")
    assert float(a["opus_anteil_usd_pct"]) == round(100 * opus / alle, 1)


def test_thread_zeilen_aus_csv(tmp_path):
    """Dieselbe Rechnung aus einer vorhandenen _token_schritte.csv (Zahlen als Text), z. B. für alte Tage."""
    ziel, _ = lauf(tmp_path)
    s = lies(next(ziel.glob("*_token_schritte.csv")))
    t = lies(next(ziel.glob("*_token_threads.csv")))
    neu = ta.thread_zeilen(s)
    assert [r["session_id"] for r in neu] == [r["session_id"] for r in t]
    assert [r["usd_rechnerisch"] for r in neu] == [float(r["usd_rechnerisch"]) for r in t]


def test_vorhandene_threads_datei_bricht_ab(tmp_path):
    ziel, _ = lauf(tmp_path)
    for p in ziel.glob("*.csv"):
        if not p.name.endswith("_token_threads.csv"):
            p.unlink()
    r = subprocess.run([sys.executable, str(SKRIPT), "--von", "2026-12-01", "--bis", "2026-12-03",
                        "--quelle", str(tmp_path / "quelle"), "--ziel", str(ziel)], capture_output=True, text=True)
    assert r.returncode != 0 and "gibt es schon" in r.stderr
