#!/bin/bash
echo '============================================'
echo ' ACCESS CONTROL VERIFICATION REPORT'
echo "  $(date)"
echo '============================================'
echo ''

check() {
  local USER=$1 ACTION=$2 TARGET=$3 EXPECTED=$4
  RESULT=$(sudo -u $USER $ACTION $TARGET 2>&1)
  if [[ "$EXPECTED" == 'allow' && $? -eq 0 ]]; then
    echo "PASS: $USER can $ACTION $TARGET"
  elif [[ "$EXPECTED" == 'deny' && $? -ne 0 ]]; then
    echo "PASS: $USER CANNOT $ACTION $TARGET (correct)"
  else
    echo "FAIL: $USER $ACTION $TARGET — expected $EXPECTED but got: $RESULT"
  fi
}

echo '--- Model Weights Access ---'
check researcher_alice cat /srv/turing-lab/model-weights/model_v2.1.bin allow
check engineer_bob     cat /srv/turing-lab/model-weights/model_v2.1.bin deny
check auditor_carol    cat /srv/turing-lab/model-weights/model_v2.1.bin allow

echo '--- Training Config Access ---'
check engineer_bob     cat /srv/turing-lab/training-configs/run_001.cfg allow
check researcher_alice cat /srv/turing-lab/training-configs/run_001.cfg allow
check auditor_carol    cat /srv/turing-lab/training-configs/run_001.cfg allow

echo '--- Write Test: Only engineers should write to configs ---'
check engineer_bob     'touch /srv/turing-lab/training-configs/test.cfg' '' allow
check researcher_alice 'touch /srv/turing-lab/training-configs/test2.cfg' '' deny

echo ''
echo '--- Full ACL Printout ---'
for DIR in /srv/turing-lab/*/; do
  echo "== $(basename $DIR) =="
  getfacl $DIR
done
