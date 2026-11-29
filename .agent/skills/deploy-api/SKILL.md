---
name: deploy-api
description: Deploy the Tokoku Rameh Go API to the production VPS by building a Linux binary locally, backing up native MySQL, transferring it over SSH, and restarting its systemd service.
---

# Deploy API Skill - Tokoku Rameh

Use this workflow for production API deployments. Do not build or run the API as a Docker container.

## Production setup

- Public API: `https://api.klampisdepo.com`
- SSH target: `root@202.10.40.209`
- Deployment directory: `/var/www/tokokurameh`
- API service: `tokokurameh-api` (systemd, bound to `127.0.0.1:8080`)
- Database: native MySQL 8.0 (`mysql` systemd service, bound to `127.0.0.1:3306`)

The production `.env` stays on the VPS as a root-owned mode-`0600` file. The systemd manager reads the database credentials and JWT secret from it; the API runs as the restricted `tokokurameh` system user.

## Deploy

From the repository root on the trusted Windows development machine:

```powershell
.\deploy\scripts\deploy-backend.ps1
```

The script cross-compiles `app/api` for Linux AMD64, creates a native MySQL backup and downloads a SHA-256-verified copy to a restricted local `Documents\TokokuRamehBackups` directory, transfers the binary and systemd unit, preserves existing uploads, restarts the API, and checks both local and public `/ping` endpoints.

Skip the automatic database backup only when a separate verified backup exists:

```powershell
.\deploy\scripts\deploy-backend.ps1 -SkipBackup
```

The deployment script does not restart MySQL or use Docker. It preserves the previous API binary for rollback.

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
