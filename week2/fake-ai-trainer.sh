#!/bin/bash
MODE=${1:-normal}
LOG=/tmp/ai-trainer.log

echo "[$(date)] AI Trainer PID $$ starting in mode: $MODE" >> $LOG

if [ "$MODE" = 'hog' ]; then
  echo "[$(date)] WARNING: Entering high-load mode" >> $LOG
  while true; do
    # awk instead of bc — works on EC2 without bc installed
    UTIL=$(awk 'BEGIN{srand(); printf "%d", rand()*100}')
    echo "[$(date)] Batch processed. GPU util: ${UTIL}%" >> $LOG
    for i in $(seq 1 10000); do echo $i > /dev/null; done
    sleep 0.1
  done
else
  EPOCH=1
  while true; do
    # awk replaces bc for loss calculation
    LOSS=$(awk "BEGIN{printf \"%.4f\", 1/$EPOCH}")
    echo "[$(date)] Epoch $EPOCH done. Loss: $LOSS" >> $LOG
    EPOCH=$((EPOCH + 1))
    sleep 5
  done
fi
