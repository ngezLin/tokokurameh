# Klampis Depo

This repository contains the Go API backend, React frontend, and mobile Flutter POS for the UD. Klampis Depo application.

---

## 🛠️ Tech Stack & Prerequisites

- **Backend**: Go (v1.24+), Gin, GORM, MySQL 8.0, Docker & Docker Compose
- **Web Frontend**: React, Vite, Tailwind CSS, Nginx
- **Mobile POS**: Flutter (v3.x), Riverpod (released manually)

---

## 🚀 Local Development

1. **Install dependencies:**
   ```bash
   npm run install:all
   ```
2. **Setup environment variables:**
   - Create a `.env` file in the `api` directory based on `api/.env.example`.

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
| **`main`**           | Production release branch           | Accepts changes only via passing PR. Automatically deploys backend to VPS via `cd.yml`. |
| **Production VPS**   | Live backend & web stack            | Runs Docker Compose with production secrets and persistent volumes.                     |

---

## ⚙️ GitHub Actions CI/CD Architecture

### 1. CI Workflow (`.github/workflows/ci.yml`)

Runs on all pull requests targeting `develop` or `main`, and pushes to `develop`/`main`:

1. Sets up Go version matching `api/go.mod` (with dependency caching from `api/go.sum`).
2. Verifies Go modules (`go mod verify`).
3. Verifies code formatting (`gofmt -l`).
4. Runs static analysis (`go vet ./...`).
5. Executes automated tests with race detection (`go test -v -race ./...`).
6. Verifies backend build compilation (`go build -v ./...`).
7. Tests Docker image build (`docker build ./api`).

### 2. CD Workflow (`.github/workflows/cd.yml`)

Runs on push to `main` (after pull request approval and passing CI):

1. Re-validates backend build and Docker build.
2. Authenticates to VPS securely using `VPS_SSH_KEY` and host fingerprint verification via `VPS_KNOWN_HOSTS`.
3. Synchronizes API source code and `docker-compose.yml` via `rsync -avz --delete` (preserving VPS `.env` and upload directories).
4. Rebuilds and restarts only the backend service (`docker compose up -d --build --no-deps backend`).
5. Polls Docker container health check (`kd-backend` status `healthy`).
6. Verifies HTTP connectivity on `/ping`.
7. Dumps container logs on failure.

---

## 🔐 Required GitHub Secrets

Configure these secrets in GitHub (`Settings` -> `Secrets and variables` -> `Actions` under the `production` environment):

| Secret Name       | Description                         | Example                                   |
| :---------------- | :---------------------------------- | :---------------------------------------- |
| `VPS_HOST`        | Production VPS IP or hostname       | `202.10.40.209`                           |
| `VPS_USER`        | Deployment SSH user                 | `root`                                    |
| `VPS_SSH_KEY`     | Private SSH Key (ED25519 or RSA)    | `-----BEGIN OPENSSH PRIVATE KEY----- ...` |
| `VPS_KNOWN_HOSTS` | VPS SSH Host Key fingerprint string | Generated via `ssh-keyscan -H <VPS_HOST>` |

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
cd /var/www/klampisdepo

# 3. View failure logs
docker compose logs --tail=100 backend

# 4. Rollback to previous image tag (if available)
docker tag klampisdepo-backend:previous klampisdepo-backend:latest
docker compose up -d --no-deps backend

# 5. Verify health
docker inspect --format='{{json .State.Health.Status}}' kd-backend
curl -i http://localhost:8080/ping
```
