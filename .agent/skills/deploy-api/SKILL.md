---
name: deploy-api
description: Deploy the Tokoku Rameh Go API to the production VPS by building a Linux binary locally, transferring it over SSH, and restarting its systemd service. MySQL remains in Docker.
---

# Deploy API Skill - Tokoku Rameh

Use this workflow for production API deployments. Do not build or run the API as a Docker container.

## Production setup

- Public API: `https://api.klampisdepo.com`
- SSH target: `root@202.10.40.209`
- Deployment directory: `/var/www/tokokurameh`
- API service: `tokokurameh-api` (systemd, bound to `127.0.0.1:8080`)
- Database: `tokokurameh-mysql` (MySQL 8.0 in Docker, persistent volume)

The production `.env` stays on the VPS. The systemd unit reads database credentials and the JWT secret from it, and sets the API's database host to `127.0.0.1`.

## Deploy

From the repository root on the trusted Windows development machine:

```powershell
.\deploy\scripts\deploy-backend.ps1
```

The script cross-compiles `app/api` for Linux AMD64, takes a timestamped MySQL backup, transfers the binary, systemd unit, and MySQL-only Compose file, migrates existing upload files if necessary, restarts the API, and checks both local and public `/ping` endpoints.

Skip the automatic database backup only when a separate verified backup exists:

```powershell
.\deploy\scripts\deploy-backend.ps1 -SkipBackup
```

The deployment script does not restart or recreate MySQL. It disables restart-on-boot for the old API container before stopping it, and preserves the previous API binary for rollback.

## VPS diagnostics and rollback

```bash
sudo systemctl status tokokurameh-api
sudo journalctl -u tokokurameh-api -n 100 --no-pager
curl -i http://127.0.0.1:8080/ping
```

Rollback:

```bash
cd /var/www/tokokurameh
sudo cp -p bin/tokokurameh-api.previous bin/tokokurameh-api
sudo systemctl restart tokokurameh-api
```
