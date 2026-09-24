---
name: deploy-api
description: Deploy the Tokoku Rameh Go backend API to the production VPS (/var/www/tokokurameh) using local Docker image builds or remote rebuilds.
---

# Deploy API Skill - Tokoku Rameh

This skill defines the definitive procedure for deploying the **Tokoku Rameh** backend API (Go 1.24 + Gin + GORM) to the production VPS.

---

## 1. Production VPS Specifications

* **Domain**: `https://api.klampisdepo.com`
* **SSH Host / Alias**: `kd-vps` (or `root@api.klampisdepo.com`)
* **SSH Key**: `C:\Users\vince\.ssh\id_ed25519`
* **Remote Deployment Root**: `/var/www/tokokurameh`
* **Docker Compose Services**:
  * `backend` (`tokokurameh-backend`): Go 1.24 binary listening on `127.0.0.1:8080`
  * `db` (`tokokurameh-mysql`): MySQL 8.0 (`kd_db`)
  * `frontend` (`tokokurameh-frontend`): Nginx reverse proxy (handles SSL & proxies `/api/` to backend)
  * `certbot` (`tokokurameh-certbot`): SSL certificate renewal

## 2. Project Folder Structure

```
D:\projects\tokokurameh\
├── app/
│   ├── api/        ← Go backend source
│   ├── web/        ← React web frontend
│   └── mobile/     ← Flutter mobile app
├── deploy/
│   ├── docker-compose.yml       ← Local dev (has build contexts)
│   ├── docker-compose.prod.yml  ← VPS production (image-only, no build)
│   ├── docker-compose.ci.yml
│   └── scripts/
│       ├── deploy-backend.ps1
│       └── build-upload-apk.ps1
└── docs/
    ├── llm-context/
    ├── postman/
    └── ...
```

---

## 3. Pre-Deployment: Automated Database Safety Backup

Always dump the production MySQL database before deploying any backend changes. Backups are timestamped and stored in `/var/www/tokokurameh/backups/`:

```powershell
ssh kd-vps "mkdir -p /var/www/tokokurameh/backups && cd /var/www/tokokurameh && source .env && docker exec tokokurameh-mysql mysqldump -u`$DB_USER -p`$DB_PASS `$DB_NAME > /var/www/tokokurameh/backups/backup_`$(date +%Y%m%d_%H%M%S).sql"
```

---

## 4. Deployment Methods

### Method B: Local Docker Build (Recommended)
Building locally avoids CPU/RAM spikes and OOM killed errors on the VPS.

#### One-Click Automation
```powershell
.\deploy\scripts\deploy-backend.ps1
```
*(Supports `-SkipBackup` if doing rapid non-database updates).*

#### Manual Step-by-Step
1. **Build Linux AMD64 Docker Image Locally**:
   ```powershell
   docker buildx build --platform linux/amd64 -t tokokurameh-api:latest ./app/api
   ```

2. **Save, Transfer & Load into VPS Docker Daemon**:
   ```powershell
   docker save -o backend-image.tar tokokurameh-api:latest
   scp backend-image.tar kd-vps:/tmp/backend-image.tar
   ssh kd-vps "docker load -i /tmp/backend-image.tar && rm -f /tmp/backend-image.tar"
   Remove-Item backend-image.tar -ErrorAction SilentlyContinue
   ```

3. **Recreate Backend Container with Zero Database Downtime**:
   ```powershell
   scp deploy\docker-compose.yml kd-vps:/var/www/tokokurameh/docker-compose.yml
   ssh kd-vps "cd /var/www/tokokurameh && docker compose up -d --no-deps backend"
   ```

4. **Verify Health**:
   ```powershell
   ssh kd-vps "cd /var/www/tokokurameh && docker compose ps"
   curl.exe -s https://api.klampisdepo.com/ping
   # Expected response: {"status":"ok"}
   ```

---

### Method A: Source Sync & Remote Build (Fallback)
If Docker Desktop is not running locally:

```powershell
tar --exclude=".env" --exclude="tmp" --exclude="*.exe" -czf deploy_api.tar.gz app/api
scp deploy_api.tar.gz deploy\docker-compose.yml kd-vps:/var/www/tokokurameh/
Remove-Item deploy_api.tar.gz
ssh kd-vps "cd /var/www/tokokurameh && tar -xzf deploy_api.tar.gz && docker compose up -d --build --no-deps backend"
```

---

## 5. Diagnostics & Live Logs

```powershell
# Tail backend logs
ssh kd-vps "docker compose -f /var/www/tokokurameh/docker-compose.yml logs --tail=100 -f backend"

# Restart backend container only
ssh kd-vps "cd /var/www/tokokurameh && docker compose restart backend"
```
