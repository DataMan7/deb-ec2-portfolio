# Week 3: Errors That Made Me a Better Engineer

## Error 1: The "Ghost Employee" (chown: invalid group)
**Symptom:** `chown: invalid group: 'turing:turing'`
**Root Cause:** postinst script assumed user existed, but EC2 is pristine
**Fix:** Create user BEFORE chown, or use `getent` to check first
**Interview Story:** "I learned that packaging isn't just about files—it's about system state assumptions. Now I always make scripts idempotent."

## Error 2: The "Permission Vault" (control directory 700)
**Symptom:** `dpkg-deb: error: control directory has bad permissions 700`
**Root Cause:** DEBIAN/ folder was too restrictive (owner-only)
**Fix:** `chmod 755 DEBIAN/` - dpkg needs to read the control files
**Interview Story:** "I discovered that security permissions can break builds. Now I verify with `ls -la` before every build."

## Error 3: The "Missing Forklift" (reprepro not found)
**Symptom:** `Command 'reprepro' not found`
**Root Cause:** Didn't install reprepro before trying to use it
**Fix:** `sudo apt install reprepro` - it's not installed by default
**Interview Story:** "I learned to verify tool availability in CI/CD pipelines. Now I use `which reprepro || apt-get install reprepro` in automation."

## Error 4: The "Half-Moved Office" (iF status)
**Symptom:** `iF turing-coordinator` in dpkg -l
**Root Cause:** Package unpacked but postinst failed, leaving system inconsistent
**Fix:** `sudo apt purge turing-coordinator` to clean slate
**Interview Story:** "I learned about dpkg's internal states. 'iF' means 'installed but Failed-config'. This taught me to always check `dpkg -l` before debugging."
