# Klampis Depo - Engineering Skills & Runbooks Index

This repository provides single-source-of-truth documentation, build runbooks, exact command lines, and architectural best practices for **Klampis Depo** across the Go backend API, Flutter mobile client, and production VPS environment.

Refer to these guides directly to eliminate guesswork and trial-and-error:

---

## Skills Catalog

| Document | Purpose | Key Contents |
| :--- | :--- | :--- |
| [**`deploy_skills.md`**](skills/deploy_skills.md) | **Production Deployment Runbook** | Hostname (`api.klampisdepo.com`), local SSH key (`C:\Users\vince\.ssh\id_ed25519`), zero-downtime archive deployment, DB backup, container restarts, and health checks. |
| [**`api_reference.md`**](skills/api_reference.md) | **API & Architecture Reference** | Complete endpoint catalog, RBAC rules (`dev` > `owner` > `admin` > `cashier`), multi-store resolution, cashier shift setting, query parameters, and security policies. |
| [**`backend.md`**](skills/backend.md) | **Go / Gin / GORM Development** | Model-Service-Controller conventions, GORM concurrency row-locks, SQL injection prevention, safe type assertions, pagination, and transaction safety. |
| [**`build_mobile.md`**](skills/build_mobile.md) | **Mobile Build & Release Runbook** | Step-by-step release APK build, Gradle dependency management, JCenter workarounds, build definitions, and verification commands. |
| [**`mobile.md`**](skills/mobile.md) | **Flutter / Riverpod UI Patterns** | State management, Dio client interceptors, avoid dialog rebuild traps, custom private ConsumerWidgets, and Indonesian localization rules. |

---

## Quick Reference Commands

### 1. Fast Production VPS Deploy (Method B)
From `D:\projects\klampisdepo`:

**One-Click Script:**
```powershell
.\scripts\deploy-backend.ps1
```

**Or Manual Steps:**
```powershell
# 1. Take DB Backup
ssh kd-vps "cd /var/www/klampisdepo && source .env && docker exec kd-mysql mysqldump -u\$DB_USER -p\$DB_PASS \$DB_NAME > /var/www/klampisdepo/backup_pre_deploy.sql"

# 2. Build Linux AMD64 image locally
docker buildx build --platform linux/amd64 -t klampisdepo-backend:latest ./api

# 3. Stream image to VPS Docker daemon
docker save klampisdepo-backend:latest | gzip > backend-image.tar.gz
scp backend-image.tar.gz kd-vps:/tmp/backend-image.tar.gz
ssh kd-vps "docker load < /tmp/backend-image.tar.gz && rm /tmp/backend-image.tar.gz"
Remove-Item backend-image.tar.gz -ErrorAction SilentlyContinue

# 4. Restart container & verify
scp docker-compose.yml kd-vps:/var/www/klampisdepo/docker-compose.yml
ssh kd-vps "cd /var/www/klampisdepo && docker compose up -d --no-deps backend"
curl.exe -s https://api.klampisdepo.com/ping
```

### 2. Fast Mobile Release APK Build
From `D:\projects\klampisdepo\mobile`:
```powershell
flutter analyze --no-fatal-infos
flutter build apk --release --dart-define=BUILD_DATE=13092026
# Output: D:\projects\klampisdepo\mobile\build\app\outputs\flutter-apk\app-release.apk
```

### 3. Production Database Inspection
```powershell
# Inspect stores & cashier shift settings
ssh -i "C:\Users\vince\.ssh\id_ed25519" -o StrictHostKeyChecking=no root@api.klampisdepo.com "docker exec kd-mysql mysql -uuser1 -pKd171816!X kd_db -e 'SELECT id, name, is_cash_session_enabled FROM stores;'"

# Inspect staff accounts and store assignment
ssh -i "C:\Users\vince\.ssh\id_ed25519" -o StrictHostKeyChecking=no root@api.klampisdepo.com "docker exec kd-mysql mysql -uuser1 -pKd171816!X kd_db -e 'SELECT id, username, role, store_id FROM users;'"
```
