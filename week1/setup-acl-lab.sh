#!/bin/bash
set -e  # Exit on any error - SENIOR MINDSET: fail fast, don't compound problems

# =====================================================
# TURING CORPORATE ACL LAB - PRODUCTION GRADE SETUP
# Senior Engineer: Evidence-based, idempotent, verified
# =====================================================

echo "=== TURING ACL LAB: PRE-FLIGHT CHECKS ==="

# 1. CHECK PREREQUISITES - SENIOR: never assume tools exist
echo "Installing ACL tools..."
sudo apt update -qq
sudo apt install -y acl > /dev/null

# 2. CHECK FILESYSTEM ACL SUPPORT
if mount | grep "on / " | grep -q acl; then
    echo "✓ ACL supported on root filesystem"
else
    echo "⚠️  WARNING: ACL may not be enabled on root filesystem"
    echo "   Attempting to remount with ACL..."
    sudo mount -o remount,acl /
fi

# 3. CLEANUP FUNCTION - SENIOR: idempotent operations
cleanup_previous_run() {
    echo "=== PHASE 0: CLEANUP PREVIOUS RUNS ==="
    
    # Remove users if they exist (ignore errors)
    for user in researcher_alice engineer_bob auditor_carol; do
        if id "$user" &>/dev/null; then
            echo "Removing existing user: $user"
            sudo userdel -f "$user" 2>/dev/null || true
        fi
    done
    
    # Remove groups if they exist
    for group in ai_researchers ml_engineers security_audit; do
        if getent group "$group" &>/dev/null; then
            echo "Removing existing group: $group"
            sudo groupdel "$group" 2>/dev/null || true
        fi
    done
    
    # Clean up directory
    echo "Cleaning up old /srv/turing-lab..."
    sudo rm -rf /srv/turing-lab
}

# Run cleanup
cleanup_previous_run

echo "=== PHASE 1: BUILD CORPORATE STRUCTURE ==="

# Create directory structure
sudo mkdir -p /srv/turing-lab/{model-weights,training-configs,audit-logs,public-docs}

# Create groups
sudo groupadd ai_researchers
sudo groupadd ml_engineers
sudo groupadd security_audit
echo "✓ Groups created"

# Create users with home directories and proper group membership
sudo useradd -m -G ai_researchers researcher_alice
sudo useradd -m -G ml_engineers engineer_bob
sudo useradd -m -G security_audit auditor_carol
echo "✓ Users created"

# Set passwords - using chpasswd with explicit input format
echo "researcher_alice:Training2026!" | sudo chpasswd
echo "engineer_bob:Training2026!" | sudo chpasswd
echo "auditor_carol:Training2026!" | sudo chpasswd
echo "✓ Passwords set"

# Verify users and groups
echo "✓ Verification:"
for user in researcher_alice engineer_bob auditor_carol; do
    echo "  $user groups: $(groups $user | cut -d: -f2)"
done

echo "=== PHASE 2: APPLY PERMISSIONS ==="

# MODEL WEIGHTS - most sensitive
sudo chown -R root:ai_researchers /srv/turing-lab/model-weights
sudo chmod -R 2750 /srv/turing-lab/model-weights
echo "✓ Model weights: root:ai_researchers, 2750"

# TRAINING CONFIGS - engineers read/write, researchers read-only via ACL
sudo chown -R root:ml_engineers /srv/turing-lab/training-configs
sudo chmod -R 2770 /srv/training-configs
sudo setfacl -R -m g:ai_researchers:r-x /srv/turing-lab/training-configs
sudo setfacl -R -d -m g:ai_researchers:r-x /srv/turing-lab/training-configs
echo "✓ Training configs: ml_engineers ownership + ACL for ai_researchers"

# AUDIT LOGS - auditors only
sudo chown -R root:security_audit /srv/turing-lab/audit-logs
sudo chmod -R 2750 /srv/turing-lab/audit-logs
echo "✓ Audit logs: root:security_audit, 2750"

# Give auditors read-only access to all areas (using loop)
for dir in model-weights training-configs; do
    sudo setfacl -R -m g:security_audit:r-x /srv/turing-lab/$dir
done
echo "✓ Auditors granted read-only access to model-weights and training-configs"

# PUBLIC DOCS - everyone reads, engineers and researchers write
sudo chown -R root:ml_engineers /srv/turing-lab/public-docs
sudo chmod -R 2775 /srv/turing-lab/public-docs
sudo setfacl -R -m g:ai_researchers:rwx /srv/turing-lab/public-docs
echo "✓ Public docs: ml_engineers ownership + ACL for ai_researchers write"

echo "=== PHASE 3: CREATE TEST DATA ==="

# Create test files with proper ownership
echo 'GPT-Turing-7B weights v2.1 — PROPRIETARY' | sudo tee /srv/turing-lab/model-weights/model_v2.1.bin > /dev/null
sudo chown root:ai_researchers /srv/turing-lab/model-weights/model_v2.1.bin
sudo chmod 640 /srv/turing-lab/model-weights/model_v2.1.bin

echo 'batch_size=512, lr=0.001, epochs=100' | sudo tee /srv/turing-lab/training-configs/run_001.cfg > /dev/null
sudo chown root:ml_engineers /srv/turing-lab/training-configs/run_001.cfg
sudo chmod 660 /srv/turing-lab/training-configs/run_001.cfg

echo 'Public: How to submit training jobs' | sudo tee /srv/turing-lab/public-docs/guide.md > /dev/null
sudo chown root:ml_engineers /srv/turing-lab/public-docs/guide.md
sudo chmod 664 /srv/turing-lab/public-docs/guide.md
echo "✓ Test data created"

echo "=== PHASE 4: VERIFICATION ==="

# Create improved verification script with better error checking
cat > /tmp/verify-access.sh << 'VERIFY'
#!/bin/bash
# SENIOR MINDSET: Verification must be exhaustive and clear

check_access() {
    local user=$1
    local expected=$2
    local cmd=$3
    local description=$4
    
    echo -n "Testing: $user $description... "
    
    # Use 'su' instead of 'sudo -u' for proper environment
    if su - "$user" -c "$cmd" 2>/dev/null; then
        result="allowed"
        exitcode=0
    else
        result="denied"
        exitcode=1
    fi
    
    if [[ "$expected" == "$result" ]]; then
        echo -e "\033[32mPASS\033[0m"
    else
        echo -e "\033[31mFAIL\033[0m (expected $expected, got $result)"
        FAILED=1
    fi
}

FAILED=0

echo "============================================"
echo " ACCESS CONTROL VERIFICATION REPORT"
echo "  $(date)"
echo "============================================"
echo ""

echo "--- Model Weights Access (should be: alice YES, bob NO, carol YES) ---"
check_access researcher_alice "allowed" "cat /srv/turing-lab/model-weights/model_v2.1.bin" "reads model weights"
check_access engineer_bob "denied" "cat /srv/turing-lab/model-weights/model_v2.1.bin" "reads model weights"
check_access auditor_carol "allowed" "cat /srv/turing-lab/model-weights/model_v2.1.bin" "reads model weights"

echo ""
echo "--- Training Config Access (should be: all YES) ---"
check_access engineer_bob "allowed" "cat /srv/turing-lab/training-configs/run_001.cfg" "reads configs"
check_access researcher_alice "allowed" "cat /srv/turing-lab/training-configs/run_001.cfg" "reads configs"
check_access auditor_carol "allowed" "cat /srv/turing-lab/training-configs/run_001.cfg" "reads configs"

echo ""
echo "--- Write Tests ---"
check_access engineer_bob "allowed" "touch /srv/turing-lab/training-configs/bob_test.tmp" "writes to configs"
check_access researcher_alice "denied" "touch /srv/turing-lab/training-configs/alice_test.tmp" "writes to configs"

echo ""
echo "--- ACL Verification ---"
echo "Model weights ACL:"
getfacl /srv/turing-lab/model-weights/ 2>/dev/null | grep -E "^#|^user|^group|^mask|^other" | head -10

echo ""
echo "Training configs ACL:"
getfacl /srv/turing-lab/training-configs/ 2>/dev/null | grep -E "^#|^user|^group|^mask|^other" | head -10

echo ""
echo "--- Directory Permissions Check ---"
ls -la /srv/turing-lab/ | grep -E 'model|training|audit|public'

if [ $FAILED -eq 0 ]; then
    echo -e "\n✅ \033[32mALL TESTS PASSED\033[0m - ACL system correctly configured"
else
    echo -e "\n❌ \033[31mTESTS FAILED\033[0m - Review ACL configuration"
fi
VERIFY

chmod +x /tmp/verify-access.sh
sudo /tmp/verify-access.sh

echo ""
echo "=== SETUP COMPLETE ==="
echo "To verify manually:"
echo "  su - researcher_alice"
echo "  cat /srv/turing-lab/model-weights/model_v2.1.bin"
echo "  exit"
