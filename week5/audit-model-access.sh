#!/bin/bash
TARGET=${1:-/srv/turing-lab/model-weights}
echo "=== MODEL ACCESS AUDIT: $TARGET  $(date) ==="
echo ''
echo '--- BASE PERMISSIONS ---'
ls -ld $TARGET && stat $TARGET
echo ''
echo '--- ACCESS CONTROL LISTS ---'
getfacl -R $TARGET
echo ''
echo '--- GROUP MEMBERS ---'
GRP=$(stat -c '%G' $TARGET)
echo "Primary group: $GRP"
getent group $GRP
echo ''
echo '--- WORLD-READABLE CHECK ---'
WORLD=$(find $TARGET -perm /o+r -ls 2>/dev/null)
if [ -z "$WORLD" ]; then
  echo 'PASS: No world-readable files'
else
  echo 'FAIL: World-readable files found:'
  echo "$WORLD"
fi
echo ''
echo '--- RECOMMENDATIONS ---'
echo '1. Enable auditd: -w $TARGET -p rwxa -k model_access'
echo '2. Set immutable flag on weight files: chattr +i *.bin'
echo '3. Review ACL quarterly for departed staff'
