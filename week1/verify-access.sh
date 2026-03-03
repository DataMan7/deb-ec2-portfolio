#!/bin/bash
# Fixed verification script with proper exit code handling

echo "============================================"
echo " ACCESS CONTROL VERIFICATION REPORT"
echo "  $(date)"
echo "============================================"
echo ""

# Function to test access - FIXED VERSION
check_access() {
    local USER=$1
    local ACTION=$2
    local TARGET=$3
    local EXPECTED=$4
    local DESC="$5"

    echo -n "Testing: $DESC... "

    # Run command and capture output and exit code properly
    local OUTPUT
    OUTPUT=$(su - "$USER" -c "$ACTION '$TARGET'" 2>&1)
    local EXIT_CODE=$?

    if [ "$EXPECTED" == "allow" ] && [ $EXIT_CODE -eq 0 ]; then
        echo "PASS"
        return 0
    elif [ "$EXPECTED" == "deny" ] && [ $EXIT_CODE -ne 0 ]; then
        echo "PASS (correctly denied)"
        return 0
    else
        echo "FAIL"
        echo "  Expected: $EXPECTED, Got exit code: $EXIT_CODE"
        echo "  Output: $OUTPUT"
        return 1
    fi
}

echo "--- Model Weights Access (should be: alice YES, bob NO, carol YES) ---"
check_access researcher_alice "cat" "/srv/turing-lab/model-weights/model_v2.1.bin" "allow" "alice reads model weights"
check_access engineer_bob "cat" "/srv/turing-lab/model-weights/model_v2.1.bin" "deny" "bob reads model weights"
check_access auditor_carol "cat" "/srv/turing-lab/model-weights/model_v2.1.bin" "allow" "carol reads model weights"

echo ""
echo "--- Training Config Access (should be: all YES) ---"
check_access engineer_bob "cat" "/srv/turing-lab/training-configs/run_001.cfg" "allow" "bob reads configs"
check_access researcher_alice "cat" "/srv/turing-lab/training-configs/run_001.cfg" "allow" "alice reads configs"
check_access auditor_carol "cat" "/srv/turing-lab/training-configs/run_001.cfg" "allow" "carol reads configs"

echo ""
echo "--- Write Tests ---"
# Test write access to training-configs (only bob should succeed)
check_access engineer_bob "touch" "/srv/turing-lab/training-configs/bob_test.tmp" "allow" "bob writes to configs"
check_access researcher_alice "touch" "/srv/turing-lab/training-configs/alice_test.tmp" "deny" "alice writes to configs (should fail)"

echo ""
echo "--- ACL Verification ---"
echo "Model weights ACL:"
getfacl /srv/turing-lab/model-weights/ 2>/dev/null | head -10

echo ""
echo "Training configs ACL:"
getfacl /srv/turing-lab/training-configs/ 2>/dev/null | head -10

echo ""
echo "Public docs ACL:"
getfacl /srv/turing-lab/public-docs/ 2>/dev/null | head -10

echo ""
echo "--- Directory Permissions Check ---"
ls -la /srv/turing-lab/
