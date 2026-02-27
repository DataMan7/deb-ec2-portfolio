#!/bin/bash
# =====================================================
# TURING LESSON 1.3: CORPORATE ACL SECURITY SYSTEM
# Fixed Version - Handles prerequisites and edge cases
# Run this with: sudo bash setup-acl-lab.sh
# =====================================================

set -e  # Exit on any error

echo "=== TURING ACL LAB: PRE-FLIGHT CHECKS ==="

# Check if running as root
if [ "$EUID" -ne 0 ]; then 
    echo "ERROR: Run this script with sudo or as root"
    exit 1
fi

# Install ACL tools if missing
if ! command -v setfacl &> /dev/null; then
    echo "Installing ACL tools..."
    apt-get update && apt-get install -y acl
fi

# Verify ACL is enabled on filesystem
if ! mount | grep -q "acl"; then
    echo "WARNING: ACL may not be enabled on root filesystem"
    echo "Checking if we can still use ACLs..."
fi

echo "=== PHASE 0: CLEANUP PREVIOUS RUNS ==="
# Clean up old users if they exist (ignore errors)
for USER in researcher_alice engineer_bob auditor_carol; do
    if id "$USER" &>/dev/null; then
        echo "Removing existing user: $USER"
        userdel -r "$USER" 2>/dev/null || true
    fi
done

# Clean up old groups (ignore errors)
for GROUP in ai_researchers ml_engineers security_audit; do
    if getent group "$GROUP" &>/dev/null; then
        echo "Removing existing group: $GROUP"
        groupdel "$GROUP" 2>/dev/null || true
    fi
done

# Reset directory permissions if they exist
if [ -d "/srv/turing-lab" ]; then
    echo "Cleaning up old /srv/turing-lab..."
    rm -rf /srv/turing-lab
fi

echo "=== PHASE 1: BUILD CORPORATE STRUCTURE ==="

# Create directory structure
mkdir -p /srv/turing-lab/{model-weights,training-configs,audit-logs,public-docs}

# Create groups
groupadd ai_researchers
groupadd ml_engineers
groupadd security_audit

# Create users with home directories and group membership
useradd -m -G ai_researchers researcher_alice
useradd -m -G ml_engineers engineer_bob
useradd -m -G security_audit auditor_carol

# Set passwords
echo 'researcher_alice:turing123' | chpasswd
echo 'engineer_bob:turing123' | chpasswd
echo 'auditor_carol:turing123' | chpasswd

echo "=== PHASE 2: APPLY PERMISSIONS ==="

# MODEL WEIGHTS: root:ai_researchers, 2750 (setgid, rwxr-x---)
# Only ai_researchers can read, only root can write
chown -R root:ai_researchers /srv/turing-lab/model-weights
chmod -R 2750 /srv/turing-lab/model-weights

# TRAINING CONFIGS: root:ml_engineers, 2770 (setgid, rwxrwx---)
# ml_engineers have full access, ai_researchers get read-only via ACL
chown -R root:ml_engineers /srv/turing-lab/training-configs
chmod -R 2770 /srv/turing-lab/training-configs

# Apply ACL for ai_researchers (read+execute only)
setfacl -R -m g:ai_researchers:rx /srv/turing-lab/training-configs
setfacl -R -d -m g:ai_researchers:rx /srv/turing-lab/training-configs

# AUDIT LOGS: root:security_audit, 2750
# Only auditors can read, only root can write
chown -R root:security_audit /srv/turing-lab/audit-logs
chmod -R 2750 /srv/turing-lab/audit-logs

# Give auditors read access to model-weights and training-configs via ACL
for DIR in model-weights training-configs; do
    setfacl -R -m g:security_audit:rx /srv/turing-lab/$DIR
    setfacl -R -d -m g:security_audit:rx /srv/turing-lab/$DIR
done

# PUBLIC DOCS: root:ml_engineers, 2775 (setgid, rwxrwxr-x)
# Everyone can read, ml_engineers and ai_researchers can write
chown -R root:ml_engineers /srv/turing-lab/public-docs
chmod -R 2775 /srv/turing-lab/public-docs

# ACL: ai_researchers get write access too
setfacl -R -m g:ai_researchers:rwx /srv/turing-lab/public-docs
setfacl -R -d -m g:ai_researchers:rwx /srv/turing-lab/public-docs

echo "=== PHASE 3: CREATE TEST DATA ==="

echo 'GPT-Turing-7B weights v2.1 — PROPRIETARY' > /srv/turing-lab/model-weights/model_v2.1.bin
echo 'batch_size=512, lr=0.001, epochs=100' > /srv/turing-lab/training-configs/run_001.cfg
echo 'Public: How to submit training jobs' > /srv/turing-lab/public-docs/guide.md

# Set proper ownership on test files
chown root:ai_researchers /srv/turing-lab/model-weights/model_v2.1.bin
chmod 640 /srv/turing-lab/model-weights/model_v2.1.bin

chown root:ml_engineers /srv/turing-lab/training-configs/run_001.cfg
chmod 664 /srv/turing-lab/training-configs/run_001.cfg

chown root:ml_engineers /srv/turing-lab/public-docs/guide.md
chmod 644 /srv/turing-lab/public-docs/guide.md

echo "=== PHASE 4: VERIFICATION ==="

cat > /tmp/verify-access.sh << 'VERIFY'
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
VERIFY

chmod +x /tmp/verify-access.sh
bash /tmp/verify-access.sh

echo ""
echo "=== SETUP COMPLETE ==="
echo "To verify manually:"
echo "  su - researcher_alice"
echo "  cat /srv/turing-lab/model-weights/model_v2.1.bin"
echo "  exit"
