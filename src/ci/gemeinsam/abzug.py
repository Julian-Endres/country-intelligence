"""
Standard-Abzug der Indikatoren (Entscheidung E10, 05.12.2026).

Eine Abfrage für alle, die Metadaten, Quelle, Abdeckung, Fokusländer und offene known_issues
je aktivem Indikator brauchen: Datenkarte (scripts/datenkarte.py), PDF-Karten je Domain,
Übersichtsseite (CI-232), Analysen. Die SQL steht nur an einem Ort:
sql/queries/standard_abzug_indikatoren.sql (auch direkt mit scripts/db_lesen.sh -f lesbar).

Nur lesend, fest als ci_agent_readonly (Entscheidung B, 28.11.). Leeres Ergebnis = Abbruch (Regel 7).

    from ci.gemeinsam.abzug import lade_indikatoren
    zeilen = lade_indikatoren()                      # alle aktiven Codes
    zeilen = lade_indikatoren(domain="Health & Survival")
"""

import os
from pathlib import Path

import psycopg2
import psycopg2.extras
from dotenv import load_dotenv

REPO = Path(__file__).resolve().parents[3]
SQL_INDIKATOREN = REPO / "sql" / "queries" / "standard_abzug_indikatoren.sql"
FOKUS = ("DEU", "ARG", "BOL", "COL", "MEX", "PER")  # Bezugspunkt DEU, Lateinamerika-Auswahl (CLAUDE.md)

load_dotenv(REPO / ".env")


def verbinden():
    """Read-only-Verbindung als ci_agent_readonly. Anderer Benutzer = Abbruch."""
    user = os.getenv("DB_AGENT_USER", "ci_agent_readonly")
    password = os.getenv("DB_AGENT_PASSWORD")
    if user != "ci_agent_readonly":
        raise SystemExit(f"abzug: nur ci_agent_readonly erlaubt, nicht {user}")
    if not password:
        raise SystemExit("abzug: DB_AGENT_PASSWORD fehlt in .env")
    return psycopg2.connect(
        host=os.getenv("DB_HOST", "localhost"),
        port=os.getenv("DB_PORT", "5432"),
        database=os.getenv("DB_NAME", "country_intelligence"),
        user=user,
        password=password,
        options="-c statement_timeout=120000 -c default_transaction_read_only=on",
    )


def abfrage(sql, conn=None):
    """Führt eine lesende Abfrage aus und gibt Zeilen als dict zurück."""
    eigene = conn is None
    conn = conn or verbinden()
    try:
        with conn.cursor(cursor_factory=psycopg2.extras.RealDictCursor) as cur:
            cur.execute(sql)
            return [dict(z) for z in cur.fetchall()]
    finally:
        if eigene:
            conn.close()


def lade_indikatoren(domain=None, conn=None):
    """Standard-Abzug, optional auf eine Domain begrenzt. Leeres Ergebnis bricht ab."""
    zeilen = abfrage(SQL_INDIKATOREN.read_text(encoding="utf-8"), conn)
    if not zeilen:
        raise SystemExit("abzug: Standard-Abzug ist leer – DB, Rechte oder Filter prüfen")
    if domain is not None:
        zeilen = [z for z in zeilen if z["domain"] == domain]
        if not zeilen:
            raise SystemExit(f"abzug: keine aktiven Indikatoren in Domain {domain!r}")
    return zeilen
