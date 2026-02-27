#!/bin/bash
# SAFE PRODUCTION SHUTDOWN — always SIGTERM first
PID=$1
echo "Sending SIGTERM to PID $PID (polite shutdown)..."
kill -SIGTERM $PID
# Wait up to 10 seconds for clean exit
for i in $(seq 1 10); do
  if ! kill -0 $PID 2>/dev/null; then
    echo "Process $PID exited cleanly after ${i}s"
    exit 0
  fi
  sleep 1
done
echo "Process did not stop after 10s. Sending SIGKILL (forced)..."
kill -SIGKILL $PID
echo "Process $PID force-killed"
