#!/bin/bash
# FIXED: Proper error handling and verification

SERVERS='gpu-node-01 gpu-node-02 gpu-node-03 gpu-node-04 gpu-node-05'
PKG=turing-coordinator
TARGET_VER=1.0.1-1
SUCCESS=0
FAIL=0

echo "=== FLEET DEPLOY: $PKG=$TARGET_VER ==="
echo "Timestamp: $(date)"
echo ""

for SERVER in $SERVERS; do
    echo -n "$SERVER: "
    
    # In production: ssh ubuntu@$SERVER "sudo apt-get update && sudo apt-get install -y $PKG=$TARGET_VER"
    # Simulation: check if version is available AND package is not broken
    
    if apt-cache show ${PKG}=${TARGET_VER} &>/dev/null; then
        # Additional check: verify package isn't in broken state locally
        if dpkg -l $PKG 2>/dev/null | grep -q "^ii"; then
            echo "READY (verified in repo, currently installed)"
        elif dpkg -l $PKG 2>/dev/null | grep -q "^iF"; then
            echo "WARNING (package in broken state - needs repair)"
            FAIL=$((FAIL+1))
            continue
        else
            echo "READY (verified in repo, not installed)"
        fi
        SUCCESS=$((SUCCESS+1))
    else
        echo "FAIL (version $TARGET_VER not found in repository)"
        FAIL=$((FAIL+1))
    fi
done

echo ""
echo "Result: $SUCCESS success / $FAIL failed"
echo ""

if [ $FAIL -gt 0 ]; then
    echo "⚠️  DEPLOYMENT BLOCKED: Fix repository before proceeding"
    echo "Debug: apt-cache policy $PKG"
    exit 1
else
    echo "✅ READY FOR DEPLOYMENT"
    echo "Execute: for s in $SERVERS; do ssh \$s 'sudo apt update && sudo apt install $PKG=$TARGET_VER -y'; done"
fi

echo ""
echo "Rollback procedure (if needed):"
echo "  sudo apt install ${PKG}=1.0.0-1 -y && sudo apt-mark hold ${PKG}"
