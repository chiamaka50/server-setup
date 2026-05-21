#!/bin/bash

set -euo pipefail
# set -e: exit if any command fails
# set -u: exit if you use an undefined variable
# set -o pipefail: catch errors in pipes like cmd1 | cmd2

LOG_FILE="/tmp/setup-$(date +%Y%m%d-%H%M%S).log"

log() {
  echo "[$(date '+%H:%M:%S')] $1" | tee -a "$LOG_FILE"
}

log "Starting server setup..."

log "Updating packages..."
sudo apt update -y
sudo apt upgrade -y
log "Packages updated"

PACKAGES="git curl vim htop wget unzip net-tools"
log "Installing: $PACKAGES"
sudo apt install -y $PACKAGES

NEW_USER="devopsuser"

if id "$NEW_USER" &>/dev/null; then
  log "User $NEW_USER already exists, skipping"
else
  sudo useradd -m -s /bin/bash "$NEW_USER"
  sudo usermod -aG sudo "$NEW_USER"
  log "Created user: $NEW_USER"
fi

sudo timedatectl set-timezone Africa/Lagos
log "Timezone: $(timedatectl | grep 'Time zone')"

sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw allow ssh
sudo ufw --force enable
log "Firewall enabled"

log "Setup complete! Log saved to: $LOG_FILE"

echo ""
echo "Summary:"
echo "  OS: $(lsb_release -d | cut -f2)"
echo "  User created: $NEW_USER"
echo "  Timezone: Africa/Lagos"
echo "  Firewall: active"
