#!/bin/bash
# =====================================================
# TURING SENIOR MINDSET: Evidence-First Framework
# Run this BEFORE touching anything in production
# =====================================================

TIMESTAMP=$(date '+%Y-%m-%d_%H-%M-%S')
REPORT_FILE="/tmp/evidence-$TIMESTAMP.txt"

gather() {
  echo "=== BUILDING STATUS: $(date) ===" | tee $REPORT_FILE
  echo '' | tee -a $REPORT_FILE

  echo '--- FLOOR STATUS (Running Services) ---' | tee -a $REPORT_FILE
  systemctl list-units --type=service --state=running | tee -a $REPORT_FILE

  echo '' | tee -a $REPORT_FILE
  echo '--- FILING CABINETS (Disk Usage) ---' | tee -a $REPORT_FILE
  df -h | tee -a $REPORT_FILE

  echo '' | tee -a $REPORT_FILE
  echo '--- WORKFORCE CAPACITY (CPU + Memory) ---' | tee -a $REPORT_FILE
  free -h | tee -a $REPORT_FILE
  uptime | tee -a $REPORT_FILE

  echo '' | tee -a $REPORT_FILE
  echo '--- RECENT INCIDENTS (Last 20 log lines) ---' | tee -a $REPORT_FILE
  sudo journalctl -n 20 --no-pager | tee -a $REPORT_FILE

  echo '' | tee -a $REPORT_FILE
  echo '--- NETWORK PHONE LINES (Connections) ---' | tee -a $REPORT_FILE
  ss -tulpn | tee -a $REPORT_FILE

  echo '' | tee -a $REPORT_FILE
  echo "EVIDENCE SAVED TO: $REPORT_FILE"
  echo 'READ THIS BEFORE TOUCHING ANYTHING.'
}

gather
