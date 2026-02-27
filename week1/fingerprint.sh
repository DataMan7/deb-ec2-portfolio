#!/bin/bash
# ============================================
# MACHINE FINGERPRINT — Run on all 3 machines
# ============================================
MACHINE=${1:-'unknown-machine'}
echo "======================================"
echo " FINGERPRINT: $MACHINE"
echo " Date: $(date)"
echo "======================================"
echo ''
echo '--- OS IDENTITY ---'
cat /etc/os-release
echo ''
echo '--- KERNEL ---'
uname -r
echo ''
echo '--- PACKAGE MANAGER ---'
if command -v apt &>/dev/null; then
  echo 'Debian/APT system detected'
  apt --version
  echo "Installed packages: $(dpkg --get-selections | wc -l)"
  echo 'Repositories:'
  cat /etc/apt/sources.list | grep -v '^#' | grep -v '^$'
elif command -v pacman &>/dev/null; then
  echo 'Arch/Pacman system detected'
  pacman --version | head -1
  echo "Installed packages: $(pacman -Q | wc -l)"
fi
echo ''
echo '--- INIT SYSTEM ---'
ps -p 1 -o comm=
echo ''
echo '--- SERVICE MANAGER ---'
systemctl --version | head -1
echo ''
echo '--- HARDWARE ---'
nproc && echo 'CPU cores'
free -h | grep Mem
df -h / | tail -1
echo ''
if command -v nvidia-smi &>/dev/null; then
  echo '--- GPU FLEET ---'
  nvidia-smi --query-gpu=name,memory.total --format=csv
fi
