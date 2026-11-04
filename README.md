# TokokuRameh

This repository contains the Go API backend, React frontend, and mobile Flutter POS for the TokokuRameh application.

---

## 🛠️ Tech Stack & Prerequisites

- **Backend**: Go (v1.24+), Gin, GORM, MySQL 8.0
- **Production Database**: MySQL 8.0 in Docker; Go API deployed as a Linux binary managed by systemd
- **Web Frontend**: React, Vite, Tailwind CSS, Nginx
- **Mobile POS**: Flutter (v3.x), Riverpod (released manually)

---

## 🚀 Local Development

1. **Install dependencies:**
   ```bash
   npm run install:all
   ```
2. **Setup environment variables:**
   - Create an `app/api/.env` file based on `app/api/.env.example`.

3. **Run the local full-stack stack:**
   ```bash
   npm start
   ```

---

## 🌿 Branch & Deployment Strategy

| Branch / Environment | Purpose                             | CI/CD Behavior                                                                          |
| :------------------- | :---------------------------------- | :-------------------------------------------------------------------------------------- |
| **Local Machine**    | Daily development and fast feedback | Run locally with local `.env` and Docker MySQL.                                         |
| **`develop`**        | Shared integration branch           | Triggers backend CI checks (`ci.yml`) on push & PR. Does **not** deploy.                |
| **`main`**           | Production release branch           | Accepts changes only via passing PR and CI checks; production deploy is run locally.     |
| **Production VPS**   | Live backend & web stack            | Runs the API under systemd and MySQL in Docker with persistent data.                      |

---

## ⚙️ GitHub Actions CI

### 1. CI Workflow (`.github/workflows/ci.yml`)

Runs on all pull requests targeting `develop` or `main`, and pushes to `develop`/`main`:

1. Sets up Go version matching `app/api/go.mod` (with dependency caching from `app/api/go.sum`).
2. Verifies Go modules (`go mod verify`).
3. Verifies code formatting (`gofmt -l`).
4. Runs static analysis (`go vet ./...`).
5. Executes automated tests with race detection (`go test -v -race ./...`).
6. Cross-compiles the production Linux AMD64 API binary.

## 🚀 Production Deployment

GitHub Actions validates backend and mobile changes but does not deploy. After merging tested changes, run the local Windows deployment script from the repository root:

```powershell
.\deploy\scripts\deploy-backend.ps1
```

It builds a Linux AMD64 Go binary locally, backs up the MySQL database in Docker, uploads the binary over SSH, restarts the `tokokurameh-api` systemd service, and verifies `/ping` over HTTPS. MySQL remains in Docker; the API listens only on `127.0.0.1:8080` behind Nginx.

---

## 🛡️ Recommended GitHub Branch Protection for `main`

1. **Require pull request before merging**: Enabled (no direct pushes to `main`).
2. **Require status checks to pass before merging**:
   - Enable `Backend CI (Lint, Test, Build)` as a required check.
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
