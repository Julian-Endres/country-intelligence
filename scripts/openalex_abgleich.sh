#!/bin/bash
# ENTWURF (12.12.2026), Laufort: Mac (launchd, täglich 13:40). Muster: scripts/comtrade_abgleich.sh,
# Netz-Warten und Zeitlimits wie scripts/nachlader_abgleich.sh (Entscheidung 08.12.).
# Zieht die OpenAlex-Rohdaten vom Heimserver und meldet laut, wenn etwas nicht stimmt:
#   - Server nicht erreichbar, rsync oder SSH scheitert
#   - der Dienst openalex-abholer.service steht auf failed oder die letzte Zusammenfassung hat fehler > 0
#   - keine Zusammenfassung in den letzten 3 Tagen (Timer läuft nicht)
#   - der neueste Ordner ist älter als ein Tag (UTC), obwohl noch Abrufe offen sind
# Kein --delete: Auf dem Mac wird nie etwas gelöscht. Ergebnis im Log: logs/openalex_abgleich.log
# Aufruf von Hand: bash scripts/openalex_abgleich.sh   (Exit 1 = es gab mindestens einen ALARM)

set -u

if [ -z "${CI_WACH:-}" ]; then
  CI_WACH=1 exec /usr/bin/caffeinate -i /bin/bash "$0" "$@"
fi
REPO="$HOME/Projekte/country-intelligence"
SERVER="${SERVER:-je@koelschensa}"   # nur für den Alarmtest überschreibbar
ZIEL="$REPO/data/raw/openalex"
LOG="$REPO/logs/openalex_abgleich.log"
SSH_OPT="-o BatchMode=yes -o ConnectTimeout=20 -o ServerAliveInterval=15 -o ServerAliveCountMax=4"
HOST="${SERVER#*@}"
FEHLER=0

mkdir -p "$ZIEL" "$REPO/logs"

log() { echo "$(date '+%Y-%m-%d %H:%M:%S') $*" >> "$LOG"; }
alarm() {
  log "ALARM $*"
  FEHLER=1
  osascript -e "display notification \"$*\" with title \"OpenAlex-Abgleich\"" >> "$LOG" 2>&1 \
    || log "Hinweis: Mitteilung konnte nicht angezeigt werden"
}

log "Start"

VERSUCH=0
until nc -z -G 10 "$HOST" 22 >> "$LOG" 2>&1; do
  VERSUCH=$((VERSUCH + 1))
  if [ "$VERSUCH" -ge 10 ]; then
    log "Server $HOST nach $VERSUCH Versuchen (ca. 5 min) nicht erreichbar"
    break
  fi
  log "Server $HOST nicht erreichbar, Versuch $VERSUCH, neuer Versuch in 30 s"
  sleep 30
done

# 1 Rohdaten holen (ohne --delete, ohne halbfertige *.part)
if ssh $SSH_OPT "$SERVER" "test -d country-intelligence/data/raw/openalex" 2>> "$LOG"; then
  rsync -a --partial --timeout=120 --exclude '*.part' -e "ssh $SSH_OPT" \
    "$SERVER:country-intelligence/data/raw/openalex/" "$ZIEL/" >> "$LOG" 2>&1
  rc=$?
  if [ $rc -ne 0 ]; then
    alarm "rsync fehlgeschlagen, Exit $rc"
  else
    log "rsync ok, $(du -sh "$ZIEL" | cut -f1), $(find "$ZIEL" -type f | wc -l | tr -d ' ') Dateien"
  fi
else
  log "auf dem Server noch kein Ordner data/raw/openalex"
fi

# 2 Dienststatus und letzte Zusammenfassung vom Server
STATUS=$(ssh $SSH_OPT "$SERVER" 'systemctl is-failed openalex-abholer.service; journalctl -u openalex-abholer --since "3 days ago" --no-pager | grep ZUSAMMENFASSUNG | tail -1' 2>> "$LOG")
rc=$?
AKTIV=0
OFFEN=""
if [ $rc -ne 0 ] && [ -z "$STATUS" ]; then
  alarm "ssh zum Server fehlgeschlagen, Exit $rc"
else
  ZEILE1=$(printf '%s\n' "$STATUS" | sed -n 1p)
  ZEILE2=$(printf '%s\n' "$STATUS" | sed -n 2p)
  log "Dienst: $ZEILE1"
  if [ "$ZEILE1" = "failed" ]; then
    alarm "Dienst openalex-abholer steht auf failed"
  fi
  if [ "$ZEILE1" = "activating" ] || [ "$ZEILE1" = "active" ]; then
    AKTIV=1
    log "Lauf ist gerade aktiv, Altersprüfung entfällt"
  fi
  if [ -z "$ZEILE2" ]; then
    alarm "keine Zusammenfassung der letzten 3 Tage im Journal"
  else
    NFEHLER=$(printf '%s\n' "$ZEILE2" | sed -n 's/.*"fehler": \([0-9]*\).*/\1/p')
    OFFEN=$(printf '%s\n' "$ZEILE2" | sed -n 's/.*"offen": \([0-9]*\).*/\1/p')
    log "Letzte Zusammenfassung: fehler=${NFEHLER:-?} offen=${OFFEN:-?}"
    if [ -z "$NFEHLER" ]; then
      alarm "Zusammenfassung ohne lesbares Feld fehler"
    elif [ "$NFEHLER" -gt 0 ]; then
      alarm "Letzter Lauf mit $NFEHLER fehlgeschlagenen Abrufen (bleiben offen, morgen erneut)"
    fi
  fi
fi

# 3 Alter des neuesten Ordners (Ordnernamen sind UTC-Daten). offen=0 heißt: bis zum nächsten
# Rhythmus (rhythmus_tage) nichts fällig, dann entsteht absichtlich kein neuer Ordner.
if [ "$AKTIV" -eq 0 ] && [ -n "$OFFEN" ] && [ "$OFFEN" != "0" ]; then
  NEUESTER=$(ls -1 "$ZIEL" | grep -E '^[0-9]{4}-[0-9]{2}-[0-9]{2}$' | sort | tail -1)
  GRENZE=$(date -u -v-1d '+%Y-%m-%d')
  if [ -z "$NEUESTER" ]; then
    alarm "kein Datumsordner in data/raw/openalex"
  elif [ "$NEUESTER" \< "$GRENZE" ]; then
    alarm "neuester Ordner $NEUESTER ist älter als $GRENZE (UTC), Timer hat nicht geliefert"
  else
    log "Neuester Ordner: $NEUESTER"
  fi
fi

if [ "$FEHLER" -eq 0 ]; then log "OK"; else log "ENDE mit ALARM"; fi
exit $FEHLER
