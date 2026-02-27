#!/bin/bash
# Simulates an AI training process with various behaviors
MODE=${1:-normal}
LOG=/tmp/ai-trainer.log

echo "[$(date)] AI Trainer PID $$ starting in mode: $MODE" >> $LOG

if [ "$MODE" = 'hog' ]; then
  # CPU HOG MODE — simulates runaway process
  echo "[$(date)] WARNING: Entering high-load training mode" >> $LOG
  while true; do
    echo "[$(date)] Processing batch... GPU utilization: $((RANDOM % 100))%" >> $LOG
    # Busy loop with a brief sleep to avoid completely locking terminal
    for i in $(seq 1 10000); do echo $i > /dev/null; done
    sleep 0.1
  done
else
  # NORMAL MODE — healthy process
  EPOCH=1
  while true; do
    echo "[$(date)] Epoch $EPOCH complete. Loss: $(echo 'scale=4; 1/'$EPOCH | bc)" >> $LOG
    EPOCH=$((EPOCH + 1))
    sleep 5
  done
fi
