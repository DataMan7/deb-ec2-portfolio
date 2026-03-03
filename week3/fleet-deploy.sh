#!/bin/bash
SERVERS='gpu-node-01 gpu-node-02 gpu-node-03 gpu-node-04 gpu-node-05'
PKG=turing-coordinator
TARGET_VER=1.0.1-1
SUCCESS=0; FAIL=0
echo "=== FLEET DEPLOY: $PKG=$TARGET_VER ==="
for SERVER in $SERVERS; do
  echo -n "$SERVER: "
  # In production: ssh ubuntu@$SERVER "sudo apt-get update && sudo apt-get install -y $PKG=$TARGET_VER"
  # Simulation: check if version is available locally
  if apt-cache show ${PKG}=${TARGET_VER} &>/dev/null; then
    echo 'READY (package verified in repo)'
    SUCCESS=$((SUCCESS+1))
  else
    echo 'FAIL (version not in repo)'
    FAIL=$((FAIL+1))
  fi
done
echo ""
echo "Result: $SUCCESS success / $FAIL failed"
echo "Rollback: sudo apt install ${PKG}=1.0.0-1 -y && sudo apt-mark hold ${PKG}"
