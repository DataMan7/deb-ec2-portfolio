#!/bin/bash
# 100x Engineer: Automated rollback verification
set -e

PKG=turing-coordinator
VER_OLD=1.0.0-1
VER_NEW=1.0.1-1

echo "=== ROLLBACK TEST ==="
echo "1. Installing old version..."
sudo apt install -y ${PKG}=${VER_OLD}
dpkg -l $PKG | grep $VER_OLD || exit 1

echo "2. Upgrading to new..."
sudo apt install -y ${PKG}=${VER_NEW}
dpkg -l $PKG | grep $VER_NEW || exit 1

echo "3. Simulating failure - rolling back..."
sudo apt install -y ${PKG}=${VER_OLD}
sudo apt-mark hold $PKG

echo "4. Verifying hold prevents upgrade..."
! sudo apt upgrade -y 2>&1 | grep -q "held back" && echo "FAIL: Hold didn't work" && exit 1

echo "5. Unholding for normal operations..."
sudo apt-mark unhold $PKG

echo "✓ ROLLBACK TEST PASSED"

