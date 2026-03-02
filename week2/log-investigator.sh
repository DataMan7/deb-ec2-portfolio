#!/bin/bash
# =====================================================
# TURING LOG INVESTIGATOR
# Usage: ./log-investigator.sh [service] [hours-back]
# =====================================================
SERVICE=${1:-ai-coordinator}
HOURS=${2:-6}
SINCE_TIME=$(date -d "$HOURS hours ago" '+%Y-%m-%d %H:%M:%S')

echo "================================================"
echo " LOG INVESTIGATION: $SERVICE"
echo " Window: last $HOURS hours (since $SINCE_TIME)"
echo "================================================"
echo ''

echo '--- CRITICAL EVENTS (errors + warnings) ---'
sudo journalctl -u $SERVICE --since "$SINCE_TIME" -p warning --no-pager 2>/dev/null | head -30

echo ''
echo '--- SERVICE RESTARTS IN WINDOW ---'
sudo journalctl -u $SERVICE --since "$SINCE_TIME" --no-pager 2>/dev/null | grep -i 'start\|restart\|stop\|exit' | head -20

echo ''
echo '--- AUTHENTICATION EVENTS ---'
sudo journalctl --since "$SINCE_TIME" _SYSTEMD_UNIT=ssh.service --no-pager 2>/dev/null | grep -i 'failed\|accepted\|disconnect' | head -20

echo ''
echo '--- DISK EVENTS ---'
sudo journalctl --since "$SINCE_TIME" -k --no-pager 2>/dev/null | grep -i 'disk\|ext4\|xfs\|i/o error' | head -10

echo ''
echo '--- TIMELINE OF ALL SERVICE EVENTS ---'
sudo journalctl -u $SERVICE --since "$SINCE_TIME" --no-pager -o short-precise 2>/dev/null | tail -40

echo ''
echo '--- STRUCTURED JSON EXPORT (last 10 events) ---'
sudo journalctl -u $SERVICE -n 10 -o json 2>/dev/null | python3 -c '
import json,sys
for line in sys.stdin:
  try:
    e = json.loads(line)
    print(f"{e.get(\"__REALTIME_TIMESTAMP\",\"?\")}: {e.get(\"MESSAGE\",\"\")}")
  except: pass
'
