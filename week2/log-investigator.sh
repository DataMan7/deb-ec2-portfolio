#!/bin/bash
# ============================================================
# TURING LOG INVESTIGATOR — FIXED v2
# Usage: ./log-investigator.sh [service] [hours-back]
# Works on: Ubuntu local + EC2 NVIDIA GPU VMI
# ============================================================
SERVICE=${1:-ai-coordinator}
HOURS=${2:-6}
SCRIPT_DIR=$(dirname "$(realpath "$0")")
SINCE_TIME=$(date -d "$HOURS hours ago" '+%Y-%m-%d %H:%M:%S' 2>/dev/null \
             || date -v-${HOURS}H '+%Y-%m-%d %H:%M:%S')

echo '================================================'
echo " LOG INVESTIGATION: $SERVICE"
echo " Window: last $HOURS hours (since $SINCE_TIME)"
echo '================================================'
echo ''

echo '--- CRITICAL EVENTS (errors + warnings) ---'
sudo journalctl -u "$SERVICE" --since "$SINCE_TIME" -p warning --no-pager 2>/dev/null \
  | head -30 || echo 'No warning/error events in window'

echo ''
echo '--- SERVICE LIFECYCLE (starts, stops, restarts) ---'
sudo journalctl -u "$SERVICE" --since "$SINCE_TIME" --no-pager 2>/dev/null \
  | grep -iE 'start|restart|stop|exit|kill|fail' | head -20

echo ''
echo '--- KERNEL EVENTS (OOM kills, disk errors) ---'
sudo journalctl -k --since "$SINCE_TIME" --no-pager 2>/dev/null \
  | grep -iE 'oom|killed|error|disk|ext4|xfs|nvme|i/o' | head -10 \
  || echo 'No kernel events found'

echo ''
echo '--- SSH / AUTH EVENTS ---'
sudo journalctl --since "$SINCE_TIME" _SYSTEMD_UNIT=ssh.service --no-pager 2>/dev/null \
  | grep -iE 'failed|accepted|disconnect|invalid' | head -15 \
  || sudo grep -i 'failed\|invalid' /var/log/auth.log 2>/dev/null | tail -10

echo ''
echo '--- FULL TIMELINE (last 40 events for this service) ---'
sudo journalctl -u "$SERVICE" --since "$SINCE_TIME" --no-pager -o short-precise 2>/dev/null \
  | tail -40

echo ''
echo '--- STRUCTURED JSON (last 10 events, parsed) ---'
sudo journalctl -u "$SERVICE" -n 10 -o json 2>/dev/null \
  | python3 "$SCRIPT_DIR/parse_journal.py"
