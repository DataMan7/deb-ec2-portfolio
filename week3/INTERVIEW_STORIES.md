# Interview Stories: From Errors to Expertise

## Tell me about a time you debugged a deployment failure?

"I was building a Debian package for a GPU fleet management system. The package installed fine on my laptop but failed on fresh EC2 instances with `chown: invalid group: 'turing:turing'`. 

I discovered that my postinst script assumed the `turing` user existed, but pristine cloud instances don't have it. This taught me that packaging is about system state management, not just file placement. 

I fixed it by making the script idempotent—checking `getent group` before `groupadd`, and `id -u` before `useradd`. I also added `set -e` for fail-fast behavior and proper error handling.

Now I always test packages in clean Docker containers before deployment, and I document these assumptions in the package metadata."

## How do you handle package rollbacks in production?

"I implement a 'hold pattern' for critical infrastructure. When we detect an issue with v1.0.1, I run:
1. `sudo apt install pkg=1.0.0-1` for immediate rollback
2. `sudo apt-mark hold pkg` to prevent accidental re-upgrade
3. Fleet verification with a script that checks `dpkg -l` status codes

The key is that `apt-mark hold` persists across `apt upgrade` runs, giving us time to investigate without blocking security updates for other packages."

## What's your approach to supply chain security?

"I learned this the hard way when I initially used `[trusted=yes]` for my local repo. That's like bypassing security checks because you're in a hurry.

Now I use:
1. GPG signing with reprepro for all internal packages
2. Separate keys for different environments (dev/staging/prod)
3. `lintian` checks in CI/CD to catch packaging errors
4. `dpkg -c` and `dpkg -e` inspection for any external .deb files
5. Conffiles protection to prevent config overwrite on upgrades"

## Explain dpkg status codes?

"`ii` = installed and configured (happy path)
`iF` = installed but failed to configure (broken, needs `dpkg --configure -a` or `apt purge`)
`rc` = removed but config files remain (needs `apt purge` to clean completely)

I monitor these with `dpkg -l | grep -v ^ii` to find broken packages before they cause dependency hell."
