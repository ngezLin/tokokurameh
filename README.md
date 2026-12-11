# TokokuRameh

This repository contains the Go API backend, staff web POS, and Flutter mobile POS for TokokuRameh. The public Klampis Depo landing page is maintained separately at [ngezLin/klampisdepo](https://github.com/ngezLin/klampisdepo).

---

## 🛠️ Tech Stack & Prerequisites

- **Backend**: Go 1.26.12, Gin, GORM, MySQL 8.0
- **Production Database**: MySQL 8.0 installed natively on the VPS; Go API deployed as a Linux binary managed by systemd
- **Web POS**: Next.js, React, Tailwind CSS (`app/web`)
- **Mobile POS**: Flutter (v3.x), Riverpod (released manually)

---

## 🚀 Local Development

1. **Install dependencies:**
   ```bash
   npm run install:all
   ```
2. **Setup environment variables:**
   - Create an `app/api/.env` file based on `app/api/.env.example`.

3. **Run the API and web POS locally:**
   ```bash
   npm start
   ```

---

## 🌿 Branch & Deployment Strategy

| Branch / Environment | Purpose                             | CI/CD Behavior                                                                          |
| :------------------- | :---------------------------------- | :-------------------------------------------------------------------------------------- |
| **Local Machine**    | Daily development and fast feedback | Run locally with local `.env` and Docker MySQL.                                         |
| **`develop`**        | Shared integration branch           | Runs backend and mobile CI on push & PR. Does **not** deploy.                            |
| **`main`**           | Production release branch           | Accepts changes only via passing PR and CI checks; production deploy is run locally.    |
| **Production VPS**   | Live API and web POS                | Runs native MySQL and the API under systemd; the web POS is deployed separately.            |

---

## ⚙️ GitHub Actions CI

### GitHub Actions Workflows

Two workflows run on pushes and pull requests targeting `develop` or `main`. Each validates its own component:

- **Backend** (`.github/workflows/backend-ci.yml`): verifies Go modules and formatting, runs `go vet` and race-enabled tests, and builds the Linux AMD64 API binary.
- **Mobile** (`.github/workflows/mobile-ci.yml`): verifies generated code and formatting, runs Flutter analysis and tests, then builds a debug APK. The APK is available as a downloadable workflow artifact.

Neither workflow deploys to the VPS or requires production SSH credentials.

## 🚀 Production Deployment

GitHub Actions validates and builds but does not deploy. After merging tested changes, run the relevant local Windows script from the repository root:

```powershell
.\deploy\scripts\deploy-backend.ps1
```

This builds the Linux AMD64 Go binary locally, backs up native MySQL and downloads a hash-verified copy to `Documents\TokokuRamehBackups`, uploads the binary over SSH, restarts the `tokokurameh-api` systemd service, and verifies `/ping` over HTTPS. MySQL and the API listen only on localhost behind Nginx.

The manual store activation model and its startup migration are documented in [docs/store-activation-and-migration.md](./docs/store-activation-and-migration.md). Review the migration and rollback notes before deploying the new API binary.

To build and upload the Android release APK, run:

```powershell
.\deploy\scripts\build-upload-apk.ps1
```

---

## 🛡️ Recommended GitHub Branch Protection for `main`

1. **Require pull request before merging**: Enabled (no direct pushes to `main`).
2. **Require status checks to pass before merging**:
   - Enable `Backend CI (Lint, Test, Build)` as a required check.
   - Enable `Mobile CI (Format, Analyze, Test, Build)` as a required check.
3. **Require branches to be up to date before merging**: Enabled.
4. **Do not allow force pushes / Do not allow deletions**: Enabled.

---

## 🔄 Production Rollback Runbook

If a deployment encounters runtime issues on the VPS, rollback can be performed via SSH:

```bash
# 1. SSH into the VPS
ssh -i <your-ssh-key> <user>@<vps-ip>

# 2. Navigate to project root
cd /var/www/tokokurameh

# 3. View failure logs
sudo journalctl -u tokokurameh-api -n 100 --no-pager

# 4. Restore the previous binary
sudo cp -p bin/tokokurameh-api.previous bin/tokokurameh-api
sudo systemctl restart tokokurameh-api

# 5. Verify health
curl -i http://localhost:8080/ping
```
