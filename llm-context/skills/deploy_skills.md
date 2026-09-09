# Build & Deployment Skills & Runbook

This guide outlines the build pipelines, server environments, execution runbooks, and pre-push verification gates for deploying the **Klampis Depo** API backend service and building the Flutter mobile application.

---

## 1. Production Backend Environment Details

* **Production VPS IP Address**: `202.10.40.209` (Linux AMD64)
* **Production API Domain**: `https://api.klampisdepo.com`
* **Deployment Root**: `/var/www/klampisdepo`
* **Container Runtime**: Docker Compose (`kd-backend`, `kd-mysql`, `kd-frontend`, `kd-certbot`)
* **SSH Key**: Managed securely in GitHub Secrets (`VPS_SSH_KEY` / `VPS_KNOWN_HOSTS`) or via local SSH client at `C:\Users\vince\OneDrive\Documents\ssh\id_ed25519`.

---

## 2. Automated GitHub Actions CI/CD Flow

1. Push feature branches -> Create Pull Request to `develop` or `main`.
2. GitHub Actions runs `.github/workflows/ci.yml`:
   - Go mod verification, `gofmt`, `go vet`, `go test`, `go build`, and `docker build`.
3. Merge PR into `main` -> Triggers `.github/workflows/cd.yml`:
   - Pre-deployment validation.
   - Hardened SSH with host key verification.
   - Syncs code via `rsync -avz --delete` (excluding `.env` and persistent volumes).
   - Rebuilds and restarts backend: `docker compose up -d --build --no-deps backend`.
   - Verifies container health (`healthy` status) and HTTP `/ping` endpoint.

---

## 3. Manual VPS Backend Deployment Runbook

If manual intervention or direct deployment is required:

### Option A: Docker Compose Deployment (Recommended)
```bash
# Connect to VPS
ssh -i C:\Users\vince\OneDrive\Documents\ssh\id_ed25519 root@202.10.40.209

# Navigate to project root
cd /var/www/klampisdepo

# Pull latest changes & rebuild backend container
docker compose up -d --build --no-deps backend

# Verify health status
docker inspect --format='{{json .State.Health.Status}}' kd-backend

# View logs
docker compose logs -f --tail=50 backend
```

### Option B: Standalone Binary Cross-Compilation (Fallback)
```powershell
# From api directory:
$env:GOOS="linux"; $env:GOARCH="amd64"; go build -o main .
scp -i C:\Users\vince\OneDrive\Documents\ssh\id_ed25519 -o StrictHostKeyChecking=no main root@202.10.40.209:/tmp/kd-api
ssh -i C:\Users\vince\OneDrive\Documents\ssh\id_ed25519 -o StrictHostKeyChecking=no root@202.10.40.209 "mv /var/www/kd-api /var/www/kd-api.backup.previous; mv /tmp/kd-api /var/www/kd-api; chmod +x /var/www/kd-api; systemctl restart kd-api"
```

---

## 4. Mobile Application Build & Deployment Runbook

### Prerequisites
* Java JDK 17 (`flutter config --jdk-dir "C:\Program Files\Microsoft\jdk-17.0.20.8-hotspot"`)
* Mobile only (`flutter config --no-enable-windows-desktop`)
* Windows Multi-Drive: Set `$env:PUB_CACHE="D:\projects\klampisdepo\.pub-cache"`

### Step-by-Step Mobile Build Execution:
```powershell
cd d:\projects\klampisdepo\mobile

# 1. Regenerate models & database schema
$env:PUB_CACHE="D:\projects\klampisdepo\.pub-cache"
dart run build_runner build --delete-conflicting-outputs

# 2. Run static analysis (must report 0 errors)
flutter analyze

# 3. Compile Debug APK
$env:PUB_CACHE="D:\projects\klampisdepo\.pub-cache"
flutter build apk --debug
# Output: mobile/build/app/outputs/flutter-apk/app-debug.apk

# 4. Compile Production Release APK
$env:PUB_CACHE="D:\projects\klampisdepo\.pub-cache"
flutter build apk --release
# Output: mobile/build/app/outputs/flutter-apk/app-release.apk
```

### Installing on Connected Android Device:
```powershell
adb install -r d:\projects\klampisdepo\mobile\build\app\outputs\flutter-apk\app-debug.apk
```

---

## 5. Mandatory Pre-Push Verification Checklist

Every time you are asked to commit, push, or deploy changes, run through this checklist:

### Backend Checks (`api/`):
- [ ] `go vet ./...` passes without issues.
- [ ] `go test ./...` passes all unit and integration tests.
- [ ] Any new models are registered in `db.AutoMigrate(...)`.

### Mobile Checks (`mobile/`):
- [ ] `dart run build_runner build --delete-conflicting-outputs` completes with 0 conflicts.
- [ ] `flutter analyze` reports 0 errors.
- [ ] `flutter build apk --debug` compiles cleanly.
- [ ] No hardcoded local URLs or expired tokens in codebase.
