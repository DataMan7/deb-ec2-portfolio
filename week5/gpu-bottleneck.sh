#!/bin/bash
echo '=== GPU BOTTLENECK INVESTIGATION ==='
echo ''
if command -v nvidia-smi &>/dev/null; then
  echo '--- GPU UTILIZATION ---'
  nvidia-smi --query-gpu=index,name,utilization.gpu,utilization.memory,memory.used,memory.total --format=csv
  echo ''
fi
echo '--- CPU FEEDING THE GPU? ---'
top -b -n 1 | head -15
echo ''
echo '--- DISK I/O (data loading bottleneck?) ---'
iostat -x 1 3 2>/dev/null | tail -15 || echo 'Run: sudo apt install sysstat'
echo ''
echo '--- NETWORK (data from NFS/S3?) ---'
ss -tun state established | grep -v '127.0.0.1' | head -10
echo ''
echo '--- TRAINING PROCESS ---'
ps aux --sort=-%cpu | grep -iE 'python|torch|train|cuda' | grep -v grep | head -5
echo ''
echo '--- MEMORY PRESSURE ---'
free -h && vmstat 1 3
echo ''
echo '--- IRQ DISTRIBUTION (interrupt balance across CPUs) ---'
cat /proc/interrupts | head -15
mpstat -I SUM 1 3 2>/dev/null | tail -10 || echo 'Run: sudo apt install sysstat'
