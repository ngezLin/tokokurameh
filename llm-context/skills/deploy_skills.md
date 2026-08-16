# Deployment Skills & VPS Runbook

This guide outlines the server environments, build commands, and execution runbooks for deploying the **Klampis Depo** API backend service onto the production VPS.

---

## 1. Environment Details

* **Production VPS IP Address**: `202.10.40.209` (Running Linux AMD64)
* **Production API Domain**: `https://api.klampisdepo.com`
* **Deployment Root**: `/var/www/klampisdepo`
* **Container Runtime**: Docker Compose (`kd-backend`, `kd-mysql`, `kd-frontend`, `kd-certbot`)
* **SSH Key**: Managed securely in GitHub Secrets (`VPS_SSH_KEY` / `VPS_KNOWN_HOSTS`) or via local SSH client.

---

## 2. Automated GitHub Actions Flow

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

## 3. Manual Runbook & Emergency Rollback Commands

If manual intervention or an emergency rollback is required:

### Step 1: Connect to VPS
```bash
ssh -i <your-ssh-key> root@202.10.40.209
```

### Step 2: Navigate to Project Directory
```bash
cd /var/www/klampisdepo
```

### Step 3: Rebuild or Restart Backend Service
```bash
docker compose up -d --build --no-deps backend
```

### Step 4: Verify Container Health & Service Logs
```bash
# Check container status
docker ps --filter "name=kd-backend"

# Check healthcheck output
docker inspect --format='{{json .State.Health.Status}}' kd-backend

# View live backend logs
docker compose logs -f --tail=50 backend
```

### Step 5: Rollback to Previous Image (if necessary)
```bash
docker tag klampisdepo-backend:previous klampisdepo-backend:latest
docker compose up -d --no-deps backend
```
