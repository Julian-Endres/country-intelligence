"""
Datenbank-Verbindungen für apply.py und die API.

Beide melden sich mit DB_USER / DB_PASSWORD aus .env an (Julians eigener Zugang,
mit Schreibrechten).
  connect_write()   nur für apply.py, das Julian selbst nach seiner Prüfung startet
  get_connection()  für die API (ci.api), die damit bisher nur liest

Die Agenten importieren dieses Modul nie: Sie arbeiten nur mit tools.py
(ci_agent_readonly).
"""

import os

import psycopg2
from dotenv import load_dotenv

load_dotenv()


def connect_write():
    user = os.getenv("DB_USER")
    if not user:
        raise SystemExit("DB_USER fehlt in .env")
    if user == os.getenv("DB_AGENT_USER", "ci_agent_readonly"):
        raise SystemExit("apply.py braucht Julians Zugang (DB_USER), nicht den Agenten-Zugang")
    conn = psycopg2.connect(
        host=os.getenv("DB_HOST"),
        port=os.getenv("DB_PORT"),
        database=os.getenv("DB_NAME"),
        user=user,
        password=os.getenv("DB_PASSWORD"),
        options="-c statement_timeout=60000",
    )
    conn.autocommit = False
    return conn


def get_connection():
    return psycopg2.connect(
        host=os.getenv("DB_HOST"),
        database=os.getenv("DB_NAME"),
        user=os.getenv("DB_USER"),
        password=os.getenv("DB_PASSWORD"),
        port=os.getenv("DB_PORT"),
    )
