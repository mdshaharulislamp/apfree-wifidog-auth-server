# WiFi Captive Portal

A captive portal server for routers and access points running **ApFree WiFiDog**, with phone OTP login, vouchers and billing integration. Python, Flask and SQLite in a single file.

## Features
- Phone number + OTP login, with a configurable SMS gateway
- Vouchers with time and data limits (can be switched off)
- Billing system integration (status, expiry, quota)
- Device limit per account, MAC auto login and roaming
- Customer status page
- Admin panel: dashboard, live graphs, sessions, users, gateways, logs, extra admin accounts

## Requirements
- Ubuntu/Debian server (or Docker on Linux), Python 3.10+
- Router/AP with ApFree WiFiDog that can reach the server
- SMS gateway account for production

## Install

```sh
git clone https://github.com/mdshaharulislamp/wifi-captive-portal.git
cd wifi-captive-portal
sudo ./install.sh
```

Service commands: `systemctl status wifi-portal`, `journalctl -u wifi-portal -f`.
Data is in `/var/lib/wifi-portal`. To update: `git pull && sudo ./install.sh`.

### Docker
```sh
cp .env.example .env      # set ADMIN_PASS
docker compose up -d --build
```

### Manual (development)
```sh
python3 -m venv .venv && . .venv/bin/activate
pip install -r requirements.txt
ADMIN_PASS='a-long-password' PORT=8080 python portal.py
```

## First setup
1. Configure the router using `router/wifidogx.conf.example`, then restart WiFiDog.
2. Open `http://SERVER-IP/admin` and log in.
3. **Gateways**: approve your router once it appears (about a minute). Customer pages are blocked until then.
4. **Settings**: enter the SMS gateway, and optionally the billing API, then use the test buttons.
5. **Vouchers**: create codes.

For testing without SMS, enable *Show the OTP on the user's verification page* in Settings. **Never leave it on in production.**

## Billing API
The portal requests your URL with `?phone=NUMBER`. Expected reply:

```json
{"active": 1, "expires_at": "2027-01-31 23:59:59", "quota_mb": 50000}
```
or `{"active": 0}`. `expires_at` is required for active users; `quota_mb` is optional.

## Configuration
Environment variables: `ADMIN_PASS` (required), `ADMIN_USER`, `HOST`, `PORT`, `PORTAL_DB`, `LOG_DB`, `TRACE_LOG`, `DEFAULT_SESSION_MINUTES`, `BILLING_RECHECK_SEC`, `OTP_MAX_PER_HOUR`. Everything else is in the admin Settings page.

## Security notes
- The server uses plain HTTP and Flask's built-in server. It suits pilots and small sites. Add HTTPS or use a trusted network for admin access before wider use.
- MAC cloning of an already connected device cannot be detected by the portal.
- Users behind the same NAT address as a router cannot be told apart from hotspot users.
- API keys are stored unencrypted in the database. Never commit `*.db`, `*.log` or `.env`.

## Tests
```sh
python -m unittest discover -s tests -v
```

## License
MIT, see `LICENSE`.
