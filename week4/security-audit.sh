#!/bin/bash
echo '================================'
echo ' TURING NODE SECURITY AUDIT'
echo " $(date)"
echo '================================'
echo ''
echo '--- FIREWALL ---'
sudo ufw status verbose
echo ''
echo '--- SSH HARDENING ---'
cat /etc/ssh/sshd_config.d/turing-hardening.conf 2>/dev/null || echo 'No hardening file'
echo ''
echo '--- FAIL2BAN ---'
sudo fail2ban-client status sshd 2>/dev/null || echo 'fail2ban not running'
echo ''
echo '--- SUDO USERS ---'
grep -E '^[^#]+ALL' /etc/sudoers /etc/sudoers.d/* 2>/dev/null
echo ''
echo '--- LISTENING PORTS ---'
ss -tulpn | grep LISTEN
echo ''
echo '--- RECENT FAILED AUTH ---'
sudo journalctl -u ssh -n 20 --no-pager 2>/dev/null | grep -i 'failed\|invalid' | tail -5
