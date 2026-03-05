#!/bin/bash
# TURING AI NODE SETUP — Idempotent production provisioner
# Safe to run multiple times on same server
set -e
LOG=/tmp/turing-setup-$(date +%Y%m%d-%H%M%S).log
log() { echo "[$(date '+%H:%M:%S')] $1" | tee -a $LOG; }
log '=== TURING NODE SETUP START ==='

# Phase 1: System users and groups
log 'Phase 1: Users + groups...'
groupadd -f ai_researchers
groupadd -f ml_engineers
groupadd -f security_audit
id -u turing &>/dev/null || useradd -r -s /bin/false -c 'Turing Service' turing
log 'Phase 1: Done'

# Phase 2: Secure directory structure with ACLs
log 'Phase 2: Directories + ACLs...'
mkdir -p /srv/turing-lab/{model-weights,training-configs,audit-logs,public-docs}
mkdir -p /var/log/turing
chown -R root:ai_researchers /srv/turing-lab/model-weights
chmod -R 2750 /srv/turing-lab/model-weights
chown -R root:ml_engineers /srv/turing-lab/training-configs
chmod -R 2770 /srv/turing-lab/training-configs
chown turing:turing /var/log/turing
log 'Phase 2: Done'

# Phase 3: Install coordinator from APT repo (if available)
log 'Phase 3: Package install...'
if apt-cache show turing-coordinator &>/dev/null; then
  apt-get install -y turing-coordinator
  log 'Phase 3: turing-coordinator installed'
else
  log 'Phase 3: WARN: turing-coordinator not in APT sources (run after repo setup)'
fi

# Phase 4: Firewall
log 'Phase 4: Firewall...'
ufw --force reset
ufw default deny incoming
ufw default allow outgoing
ufw allow 22/tcp
ufw --force enable
log 'Phase 4: Done'

# Phase 5: GPU verification (if NVIDIA present)
log 'Phase 5: GPU check...'
if command -v nvidia-smi &>/dev/null; then
  GPU_COUNT=$(nvidia-smi --query-gpu=name --format=csv,noheader | wc -l)
  log "Phase 5: $GPU_COUNT GPU(s) detected"
  nvidia-smi --query-gpu=index,name,driver_version --format=csv | tee -a $LOG
else
  log 'Phase 5: No nvidia-smi (CPU-only node or driver not installed)'
fi

# Phase 6: Health report
log 'Phase 6: Health check...'
echo ''
echo '======================================================'
echo '  TURING NODE READY — HEALTH REPORT'
echo "  $(date)"
echo '======================================================'
systemctl is-active turing-coordinator 2>/dev/null && echo 'Service: RUNNING' || echo 'Service: not running'
for D in /srv/turing-lab/*/; do
  printf '%-40s %s\n' "$D" "$(ls -ld $D | awk '{print $1,$3,$4}')"
done
echo "Disk:"
df -h / /var/log 2>/dev/null | tail -2
echo "Setup log: $LOG"
echo '======================================================'
