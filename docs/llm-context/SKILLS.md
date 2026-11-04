# Klampis Depo - Engineering Skills & Runbooks Index

This repository provides single-source-of-truth documentation, build runbooks, exact command lines, and architectural best practices for **Klampis Depo** across the Go backend API, Flutter mobile client, and production VPS environment.

Refer to these guides directly to eliminate guesswork and trial-and-error:

---

## Skills Catalog

| Document | Purpose | Key Contents |
| :--- | :--- | :--- |
| [**`deploy_skills.md`**](skills/deploy_skills.md) | **Production Deployment Runbook** | Binary deployment over SSH, systemd API service, Docker MySQL backup, rollback, and health checks. |
| [**`api_reference.md`**](skills/api_reference.md) | **API & Architecture Reference** | Complete endpoint catalog, RBAC rules (`dev` > `owner` > `admin` > `cashier`), multi-store resolution, cashier shift setting, query parameters, and security policies. |
| [**`backend.md`**](skills/backend.md) | **Go / Gin / GORM Development** | Model-Service-Controller conventions, GORM concurrency row-locks, SQL injection prevention, safe type assertions, pagination, and transaction safety. |
| [**`build_mobile.md`**](skills/build_mobile.md) | **Mobile Build & Release Runbook** | Step-by-step release APK build, Gradle dependency management, JCenter workarounds, build definitions, and verification commands. |
| [**`mobile.md`**](skills/mobile.md) | **Flutter / Riverpod UI Patterns** | State management, Dio client interceptors, avoid dialog rebuild traps, custom private ConsumerWidgets, and Indonesian localization rules. |

---

## Quick Reference Commands

### 1. Production VPS API Deployment
From the repository root:
```powershell
.\deploy\scripts\deploy-backend.ps1
```
The script builds the Linux AMD64 binary locally, backs up MySQL, transfers the API, restarts its systemd service, and verifies the public health endpoint.

### 2. Fast Mobile Release APK Build
From `D:\projects\klampisdepo\mobile`:
```powershell
flutter analyze --no-fatal-infos
flutter build apk --release --dart-define=BUILD_DATE=13092026
# Output: D:\projects\klampisdepo\mobile\build\app\outputs\flutter-apk\app-release.apk
```

### 3. Production Database Inspection
```powershell
ssh root@202.10.40.209
docker exec -it tokokurameh-mysql sh -c 'mysql -u"$MYSQL_USER" -p "$MYSQL_DATABASE"'
```
Enter the database password at the prompt, then run queries such as `SELECT id, name, is_cash_session_enabled FROM stores;`.
