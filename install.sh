#!/usr/bin/env bash
# Install or update the portal on Ubuntu/Debian. Run: sudo ./install.sh
set -euo pipefail
[ "$(id -u)" -eq 0 ] || { echo "Run with sudo."; exit 1; }
SRC="$(cd "$(dirname "$0")" && pwd)"

apt-get update
apt-get install -y python3 python3-venv logrotate
id wifiportal >/dev/null 2>&1 || useradd --system --no-create-home --shell /usr/sbin/nologin wifiportal
install -d /opt/wifi-portal
install -d -o wifiportal -g wifiportal -m 750 /var/lib/wifi-portal
install -m 644 "$SRC/portal.py" "$SRC/requirements.txt" /opt/wifi-portal/
python3 -m venv /opt/wifi-portal/.venv
/opt/wifi-portal/.venv/bin/pip install -r /opt/wifi-portal/requirements.txt

if [ ! -f /etc/wifi-portal.env ]; then
    read -rsp "Admin password (10+ letters and numbers): " pass; echo
    [[ "$pass" =~ ^[A-Za-z0-9@%+=:,./_-]{10,}$ ]] || { echo "Use 10+ characters, without spaces or quotes."; exit 1; }
    ( umask 077; printf 'ADMIN_USER=admin\nADMIN_PASS=%s\nPORT=80\n' "$pass" > /etc/wifi-portal.env )
fi

install -m 644 "$SRC/deploy/wifi-portal.service" /etc/systemd/system/
install -m 644 "$SRC/deploy/logrotate.conf" /etc/logrotate.d/wifi-portal
systemctl daemon-reload
systemctl enable wifi-portal
systemctl restart wifi-portal
echo "Done. Open http://SERVER-IP/admin"
