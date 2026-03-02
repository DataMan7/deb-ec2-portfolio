#!/bin/bash
# ============================================================
# TURING PROCESS DIAGNOSTIC TOOLKIT — FIXED v2
# Usage: ./diagnose-process.sh <PID>
# Works on: Ubuntu local + EC2 NVIDIA GPU VMI
# ============================================================

# BUG FIX 1: Was [ -z '$PID' ] — single quotes, never expanded
# FIX: use double quotes so $PID is actually evaluated
PID="$1"
if [ -z "$PID" ]; then
  echo 'Usage: ./diagnose-process.sh <PID>'
  echo ''
  echo 'Top 10 CPU consumers right now:'
  ps aux --sort=-%cpu | head -11
  exit 1
fi

# Verify PID exists before continuing
if ! kill -0 "$PID" 2>/dev/null; then
  echo "ERROR: PID $PID does not exist"
  exit 1
fi

echo '======================================'
echo " DIAGNOSTIC REPORT: PID $PID"
echo " $(date)"
echo '======================================'

echo ''
echo '--- PROCESS IDENTITY ---'
ps -p "$PID" -o pid,ppid,user,%cpu,%mem,vsz,rss,stat,start,time,comm --no-headers 2>/dev/null \
  || echo 'Process not found'

echo ''
echo '--- WHAT IS IT DOING? (3-second syscall sample) ---'
# BUG FIX 2: Added sudo — required on EC2 when ptrace_scope=1
# If you ran the pre-flight and set ptrace_scope=0, sudo is optional
sudo timeout 3 strace -p "$PID" -c 2>&1 | tail -20 \
  || echo 'strace unavailable — install with: sudo apt install strace'

echo ''
echo '--- OPEN FILES (what is it reading/writing?) ---'
# BUG FIX 3: Added sudo — /proc/PID/fd is protected on hardened EC2
sudo ls -la /proc/"$PID"/fd 2>/dev/null | tail -20 \
  || echo 'Cannot read /proc/PID/fd — try: sudo ls -la /proc/$PID/fd'

echo ''
echo '--- MEMORY USAGE ---'
grep -E 'VmRSS|VmSize|VmPeak|State' /proc/"$PID"/status 2>/dev/null \
  || sudo cat /proc/"$PID"/status 2>/dev/null | grep -E 'VmRSS|VmSize|State'

echo ''
echo '--- KERNEL WAIT STATE ---'
# wchan can return binary on some kernels — filter to safe chars
WCHAN=$(cat /proc/"$PID"/wchan 2>/dev/null | tr -cd '[:alnum:]_')
echo "Waiting in kernel function: ${WCHAN:-unknown}"

echo ''
echo '--- RECOMMENDATION ---'
# BUG FIX 4: awk replaces bc (bc missing on EC2 minimal AMI)
# Also added empty-string guard to prevent arithmetic crash
CPU=$(ps -p "$PID" -o %cpu --no-headers 2>/dev/null | tr -d ' ')
if [ -z "$CPU" ]; then
  echo 'Could not read CPU usage'
else
  HIGH=$(awk "BEGIN{print ($CPU > 80) ? 1 : 0}")
  if [ "$HIGH" = '1' ]; then
    echo "WARNING: Process using ${CPU}% CPU"
    echo "  Action: kill -SIGTERM $PID"
    echo "  If still running after 10s: kill -SIGKILL $PID"
  else
    echo "CPU: ${CPU}% — within normal range"
  fi
fi
