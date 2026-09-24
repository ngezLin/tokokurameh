# Production Build & Deployment Runbook - Tokoku Rameh

This runbook provides the definitive, tested, and reliable instructions for deploying the **Tokoku Rameh** backend API to the production VPS and compiling the Flutter mobile client application.

---

## 1. Production VPS Environment

| Property | Value |
| :--- | :--- |
| **Server Hostname** | `api.klampisdepo.com` *(Always use the domain or SSH alias `kd-vps`; avoids leaking raw IPs in Git & stays resilient if IP changes)* |
| **SSH User** | `root` |
| **Local SSH Key Path** | `C:\Users\vince\.ssh\id_ed25519` *(Always use this local path! Do NOT use OneDrive paths because OneDrive Files On-Demand causes OpenSSH error: "The cloud file provider is not running")* |
| **SSH Alias (Optional)** | `kd-vps` (configured in `~/.ssh/config` pointing to `api.klampisdepo.com`) |
| **Production Domain** | `https://api.klampisdepo.com` |
| **Deployment Root** | `/var/www/tokokurameh` |
| **Docker Compose Services** | `tokokurameh-backend`, `tokokurameh-mysql`, `tokokurameh-frontend`, `tokokurameh-certbot` |
| **MySQL Container** | `tokokurameh-mysql` (MySQL 8.0, Database: `kd_db`, User: `user1`, Port: 3306) |
| **Backend Container** | `tokokurameh-backend` (Go 1.24, listens on `127.0.0.1:8080`, proxied by frontend Nginx) |

---

## 2. Pre-Deployment: Automated Database Safety Backup

Always take a database backup before updating the backend:

```powershell
ssh -i "C:\Users\vince\.ssh\id_ed25519" -o StrictHostKeyChecking=no root@api.klampisdepo.com 'cd /var/www/tokokurameh && source .env && docker exec tokokurameh-mysql mysqldump -u$DB_USER -p$DB_PASS $DB_NAME > /var/www/tokokurameh/backup_pre_deploy.sql && ls -lh /var/www/tokokurameh/backup_pre_deploy.sql'
```
*(Or if using the `kd-vps` alias: `ssh kd-vps "cd /var/www/tokokurameh && source .env && docker exec tokokurameh-mysql mysqldump -u\$DB_USER -p\$DB_PASS \$DB_NAME > /var/www/tokokurameh/backup_pre_deploy.sql"`)*

---

## 3. Production Deployment (Method B: Local Docker Build)

Build the container image locally with Docker Desktop, stream the image to the VPS Docker daemon, and restart the backend. This eliminates compilation CPU/RAM overhead on the server.

### Option 1: One-Click Script (Recommended)
Run the automated deployment script from the project root:
```powershell
.\scripts\deploy-backend.ps1
```
*(Supports `-SkipBackup` switch if deploying rapid minor revisions).*

### Option 2: Step-by-Step Manual Execution

1. **Build the Linux AMD64 Docker Image Locally**:
   ```powershell
   docker buildx build --platform linux/amd64 -t tokokurameh-api:latest ./api
   ```

2. **Stream & Load Image into VPS Docker Daemon**:
   ```powershell
   docker save -o backend-image.tar tokokurameh-api:latest
   scp backend-image.tar kd-vps:/tmp/backend-image.tar
   ssh kd-vps "docker load -i /tmp/backend-image.tar && rm -f /tmp/backend-image.tar"
   Remove-Item backend-image.tar -ErrorAction SilentlyContinue
   ```

3. **Recreate & Restart Container on VPS**:
   ```powershell
   scp docker-compose.yml kd-vps:/var/www/tokokurameh/docker-compose.yml
   ssh kd-vps "cd /var/www/tokokurameh && docker compose up -d --no-deps backend"
   ```

4. **Verify Live Health**:
   ```powershell
   ssh kd-vps "docker compose ps"
   curl.exe -s https://api.klampisdepo.com/ping
   # Expected output: {"status":"ok"}
   ```

---

### Alternative: Method A (Source Archive Build on VPS)
If Docker Desktop is not running locally, fall back to packaging source code:
```powershell
tar --exclude=".env" --exclude="tmp" --exclude="*.exe" -czf deploy_api.tar.gz api
scp deploy_api.tar.gz docker-compose.yml kd-vps:/var/www/tokokurameh/
Remove-Item deploy_api.tar.gz
ssh kd-vps "cd /var/www/tokokurameh && tar -xzf deploy_api.tar.gz && docker compose up -d --build --no-deps backend"
```

---

## 4. Git & Automated CI/CD (GitHub Actions)

* **Repository**: `https://github.com/ngezLin/klampisdepo.git`
* **Branches**:
  * `main`: Production branch. Pushing to `main` triggers `.github/workflows/cd.yml`.
  * `feature/*`: Working feature branches.
* **CD Trigger**: Triggers automatically on push to `main` when backend (`api/**`) or configuration changes.

---

## 5. Mobile Client APK Build Runbook

### Build Environment Requirements
* Flutter SDK (3.29+ / 3.47+)
* Java JDK 17
* Android SDK 34 / 35
* Build cache location: `$env:PUB_CACHE="D:\projects\klampisdepo\.pub-cache"`

### Step-by-Step Release Build:
From `D:\projects\klampisdepo\mobile`:

1. **Verify Static Analysis (0 errors required)**:
   ```powershell
   flutter analyze --no-fatal-infos
   ```

2. **Compile Production Release APK**:
   ```powershell
   # Pass current date formatted as ddMMyyyy (e.g. 13092026)
   flutter build apk --release --dart-define=BUILD_DATE=13092026
   ```

3. **Output Artifact**:
   * Location: `D:\projects\klampisdepo\mobile\build\app\outputs\flutter-apk\app-release.apk`
   * Copy to Downloads for easy transfer:
     ```powershell
     Copy-Item "build\app\outputs\flutter-apk\app-release.apk" "$HOME\Downloads\klampisdepo-release.apk" -Force
     ```

### Critical Gradle / Android Traps
* **Defunct JCenter Repository**: JCenter is decommissioned. Android build scripts must intercept repository resolution in `mobile/android/build.gradle.kts` and force static versions of test runner libraries (`androidx.test:runner:1.5.2`) to prevent build failures.
* **Flutter Colors**: Avoid nonexistent colors like `Colors.black85`; use `Colors.black87` or `Colors.black.withValues(alpha: 0.85)`.

---

## 6. Database Verification & Diagnostics Runbook

To inspect database records directly on the production VPS:

```powershell
# View stores and cash session settings
ssh -i "C:\Users\vince\.ssh\id_ed25519" -o StrictHostKeyChecking=no root@api.klampisdepo.com "docker exec kd-mysql mysql -uuser1 -pKd171816!X kd_db -e 'SELECT id, name, is_cash_session_enabled FROM stores;'"

# View all staff users and their store assignment
ssh -i "C:\Users\vince\.ssh\id_ed25519" -o StrictHostKeyChecking=no root@api.klampisdepo.com "docker exec kd-mysql mysql -uuser1 -pKd171816!X kd_db -e 'SELECT id, username, role, store_id FROM users;'"

# View item and transaction counts
ssh -i "C:\Users\vince\.ssh\id_ed25519" -o StrictHostKeyChecking=no root@api.klampisdepo.com "docker exec kd-mysql mysql -uuser1 -pKd171816!X kd_db -e 'SELECT count(*) AS items FROM items; SELECT count(*) AS transactions FROM transactions;'"
```
