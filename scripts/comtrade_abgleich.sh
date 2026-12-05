#!/bin/bash
# ENTWURF (03./05.12.2026), Laufort: Mac (launchd, täglich 13:00).
# Zieht die Comtrade-Rohdaten vom Heimserver und meldet laut, wenn etwas nicht stimmt:
#   - rsync scheitert, SSH scheitert (z. B. Tailscale verlangt eine Bestätigung im Browser)
#   - der Abholer-Dienst steht auf failed oder die letzte Zusammenfassung hat fehler > 0
#   - der neueste Ordner in data/raw/comtrade_api ist älter als ein Tag (UTC), obwohl noch Abrufe offen sind
# Kein --delete: Auf dem Mac wird nie etwas gelöscht. Ergebnis im Log: logs/comtrade_abgleich.log
# Aufruf von Hand: bash scripts/comtrade_abgleich.sh   (Exit 1 = es gab mindestens einen ALARM)

set -u
REPO="$HOME/Projekte/country-intelligence"
SERVER="${SERVER:-je@koelschensa}"   # nur für den Alarmtest überschreibbar
ZIEL="$REPO/data/raw/comtrade_api"
LOG="$REPO/logs/comtrade_abgleich.log"
SSH_OPT="-o BatchMode=yes -o ConnectTimeout=20"
FEHLER=0

mkdir -p "$ZIEL" "$REPO/logs"

log() { echo "$(date '+%Y-%m-%d %H:%M:%S') $*" >> "$LOG"; }
alarm() {
  log "ALARM $*"
  FEHLER=1
  osascript -e "display notification \"$*\" with title \"Comtrade-Abgleich\"" >> "$LOG" 2>&1 \
    || log "Hinweis: Mitteilung konnte nicht angezeigt werden"
}

log "Start"

# 1 Rohdaten holen (ohne --delete)
rsync -a --partial -e "ssh $SSH_OPT" "$SERVER:country-intelligence/data/raw/comtrade_api/" "$ZIEL/" >> "$LOG" 2>&1
rc=$?
if [ $rc -ne 0 ]; then
  alarm "rsync fehlgeschlagen, Exit $rc"
else
  log "rsync ok, $(du -sh "$ZIEL" | cut -f1), $(find "$ZIEL" -type f | wc -l | tr -d ' ') Dateien"
fi

# 2 Dienststatus und letzte Zusammenfassung vom Server
STATUS=$(ssh $SSH_OPT "$SERVER" 'systemctl is-failed comtrade-abholer.service; journalctl -u comtrade-abholer --since "3 days ago" --no-pager | grep ZUSAMMENFASSUNG | tail -1' 2>> "$LOG")
rc=$?
AKTIV=0
OFFEN=""
if [ $rc -ne 0 ]; then
  alarm "ssh zum Server fehlgeschlagen, Exit $rc"
else
  ZEILE1=$(printf '%s\n' "$STATUS" | sed -n 1p)
  ZEILE2=$(printf '%s\n' "$STATUS" | sed -n 2p)
  log "Dienst: $ZEILE1"
  if [ "$ZEILE1" = "failed" ]; then
    alarm "Dienst comtrade-abholer steht auf failed"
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

# 3 Alter des neuesten Ordners (Ordnernamen sind UTC-Daten)
if [ "$AKTIV" -eq 0 ] && [ "$OFFEN" != "0" ]; then
  NEUESTER=$(ls -1 "$ZIEL" | grep -E '^[0-9]{4}-[0-9]{2}-[0-9]{2}$' | sort | tail -1)
  GRENZE=$(date -u -v-1d '+%Y-%m-%d')
  if [ -z "$NEUESTER" ]; then
    alarm "kein Datumsordner in data/raw/comtrade_api"
  elif [ "$NEUESTER" \< "$GRENZE" ]; then
    alarm "neuester Ordner $NEUESTER ist älter als $GRENZE (UTC), Timer hat nicht geliefert"
  else
    log "Neuester Ordner: $NEUESTER"
  fi
fi

if [ "$OFFEN" = "0" ]; then
  log "HINWEIS: offen=0, die Abholung ist fertig. Timer auf dem Server und diesen Job abschalten."
fi

if [ "$FEHLER" -eq 0 ]; then log "OK"; else log "ENDE mit ALARM"; fi
exit $FEHLER
