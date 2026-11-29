# Production Build & Deployment Runbook - Tokoku Rameh

This runbook covers deploying the Go API as a Linux service with MySQL installed natively on the VPS. Local development may still use Docker Compose.

## 1. Production VPS

| Property | Value |
| :--- | :--- |
| **Production domain** | `https://api.klampisdepo.com` |
| **SSH target** | `root@202.10.40.209` |
| **Deployment root** | `/var/www/tokokurameh` |
| **API service** | `tokokurameh-api` (systemd, listens on `127.0.0.1:8080`) |
| **Database** | Native MySQL 8.0 (`mysql` systemd service, bound to `127.0.0.1:3306`) |

Keep the production `.env` on the VPS, root-owned with mode `0600`; do not commit or copy it to the developer machine. The systemd manager reads the database credentials and JWT secret from that file. The service binds the API to `127.0.0.1:8080`.

## 2. Deploy from Windows

From the repository root, run:

```powershell
.\deploy\scripts\deploy-backend.ps1
```

The script:

1. Cross-compiles `app/api` into a Linux AMD64 binary locally.
2. Creates a timestamped backup using native MySQL and downloads it into a restricted local `Documents\TokokuRamehBackups` directory, verifying SHA-256.
3. Transfers the binary and systemd unit over SSH.
4. Preserves `/var/www/tokokurameh/uploads`, restarts the API service, and rolls back to the previous binary if the local health check fails.
5. Verifies the local `/ping` endpoint and `https://api.klampisdepo.com/ping`.

To skip the automatic backup only when a separate, verified backup already exists:

```powershell
.\deploy\scripts\deploy-backend.ps1 -SkipBackup
```

The first deployment creates a restricted `tokokurameh` system user, installs the systemd service, and preserves the previous binary as `bin/tokokurameh-api.previous`. The script does not restart MySQL or use Docker.

## 3. VPS Operations

```bash
sudo systemctl status tokokurameh-api
sudo journalctl -u tokokurameh-api -n 100 --no-pager
curl -i http://127.0.0.1:8080/ping
curl -i https://api.klampisdepo.com/ping
sudo nginx -t
sudo certbot renew --dry-run
```

Rollback to the prior binary:

```bash
cd /var/www/tokokurameh
sudo cp -p bin/tokokurameh-api.previous bin/tokokurameh-api
sudo systemctl restart tokokurameh-api
```

MySQL data lives under `/var/lib/mysql` and the API uploads live in `/var/www/tokokurameh/uploads`. Both should be backed up before an OS reinstall.

## 4. CI and Deployment

GitHub Actions runs backend and mobile validation on changes, but does not deploy to production. Production deployment is performed explicitly from the trusted local development machine using the script above.

## 5. Mobile Client APK

From `app/mobile`:

```powershell
flutter analyze --no-fatal-infos
flutter build apk --release --dart-define="BUILD_DATE=$(Get-Date -Format ddMMyyyy)"
```

The release APK is written to `build\app\outputs\flutter-apk\app-release.apk`.

## 6. Database Diagnostics

Connect to the VPS, then enter the application database password at the prompt:

```bash
mysql --host=127.0.0.1 --user=tokokurameh_app --password --database=tokokurameh_db
```

For example, after connecting to MySQL:

```sql
SELECT id, name, is_cash_session_enabled FROM stores;
SELECT id, username, role, store_id FROM users;
SELECT COUNT(*) AS items FROM items;
SELECT COUNT(*) AS transactions FROM transactions;
```
