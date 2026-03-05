#!/bin/bash
set -e
sudo ufw --force reset
sudo ufw default deny incoming
sudo ufw default allow outgoing
# SSH — always first
sudo ufw allow 22/tcp comment 'SSH management'
# AI cluster communication
sudo ufw allow from 10.0.0.0/8 to any port 8080 comment 'Coordinator API'
sudo ufw allow from 192.168.0.0/16 to any port 9090 comment 'Prometheus metrics'
# HTTPS for model downloads
sudo ufw allow out 443/tcp
sudo ufw allow out 80/tcp
sudo ufw --force enable
sudo ufw status verbose
