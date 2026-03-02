#!/bin/bash
# SAFE PRODUCTION SHUTDOWN — SIGTERM first, SIGKILL only if needed
PID="$1"

if [ -z "$PID" ]; then
  echo 'Usage: ./safe-stop.sh <PID>'
  exit 1
fi

if ! kill -0 "$PID" 2>/dev/null; then
  echo "PID $PID is already gone"
  exit 0
fi

echo "Sending SIGTERM to PID $PID (polite shutdown, allows cleanup)..."
kill -SIGTERM "$PID"

for i in $(seq 1 10); do
  if ! kill -0 "$PID" 2>/dev/null; then
    echo "Process $PID exited cleanly after ${i}s — SIGTERM worked"
    exit 0
  fi
  echo "  Waiting... ${i}s"
  sleep 1
done

echo "Process $PID did not stop after 10s. Escalating to SIGKILL..."
kill -SIGKILL "$PID" 2>/dev/null
sleep 1
if ! kill -0 "$PID" 2>/dev/null; then
  echo "Process $PID force-killed"
else
  echo "WARNING: Process $PID still running — may be a zombie (parent must reap)"
fi
