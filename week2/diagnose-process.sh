#!/bin/bash
# =====================================================
# TURING PROCESS DIAGNOSTIC TOOLKIT
# Usage: ./diagnose-process.sh PID
# =====================================================
PID=${1:-''}
if [ -z '$PID' ]; then
  echo 'Usage: ./diagnose-process.sh <PID>'
  echo 'Top CPU consumers right now:'
  ps aux --sort=-%cpu | head -10
  exit 1
fi

echo "======================================"
echo " DIAGNOSTIC REPORT: PID $PID"
echo " $(date)"
echo "======================================"

echo ''
echo '--- PROCESS IDENTITY ---'
ps -p $PID -o pid,ppid,user,%cpu,%mem,vsz,rss,stat,start,time,comm --no-headers 2>/dev/null || echo 'Process not found'

echo ''
echo '--- WHAT IS IT DOING? (3-second syscall sample) ---'
timeout 3 strace -p $PID -c 2>&1 | tail -20

echo ''
echo '--- OPEN FILES (what is it reading/writing?) ---'
ls -la /proc/$PID/fd 2>/dev/null | tail -20

echo ''
echo '--- MEMORY MAP ---'
cat /proc/$PID/status 2>/dev/null | grep -E 'VmRSS|VmSize|VmPeak|State'

echo ''
echo '--- KERNEL STATE ---'
cat /proc/$PID/wchan 2>/dev/null
echo ''

echo '--- RECOMMENDATION ---'
CPU=$(ps -p $PID -o %cpu --no-headers 2>/dev/null | tr -d ' ')
if (( $(echo "$CPU > 80" | bc -l) )); then
  echo "WARNING: Process using ${CPU}% CPU — consider SIGTERM if not expected"
  echo 'Command: kill -SIGTERM $PID'
  echo 'If still running after 10s: kill -SIGKILL $PID'
else
  echo "CPU usage ${CPU}% — within normal range"
fi
