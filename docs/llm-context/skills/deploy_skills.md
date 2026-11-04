# Production Build & Deployment Runbook - Tokoku Rameh

This runbook covers deploying the Go API as a Linux service while MySQL remains in Docker.

## 1. Production VPS

| Property | Value |
| :--- | :--- |
| **Production domain** | `https://api.klampisdepo.com` |
| **SSH target** | `root@202.10.40.209` |
| **Deployment root** | `/var/www/tokokurameh` |
| **API service** | `tokokurameh-api` (systemd, listens on `127.0.0.1:8080`) |
| **MySQL container** | `tokokurameh-mysql` (MySQL 8.0, persistent Docker volume) |

Keep the production `.env` on the VPS and do not commit or copy it to the developer machine. The service reads its database credentials and JWT secret from that file; it overrides `DB_HOST=127.0.0.1`, `DB_PORT=3306`, `PORT=8080`, and `HOST=127.0.0.1`.

## 2. Deploy from Windows

From the repository root, run:

```powershell
.\deploy\scripts\deploy-backend.ps1
```

The script:

1. Cross-compiles `app/api` into a Linux AMD64 binary locally.
2. Creates a timestamped database backup using the running MySQL container.
3. Transfers the binary and systemd unit over SSH.
4. Preserves existing uploads, migrates them from the old API container if the host uploads directory is empty, then restarts the API service.
5. Verifies the local `/ping` endpoint and `https://api.klampisdepo.com/ping`.

To skip the automatic backup only when a separate, verified backup already exists:

```powershell
.\deploy\scripts\deploy-backend.ps1 -SkipBackup
```

The first deployment creates a restricted `tokokurameh` system user, installs the systemd service, and preserves the previous binary as `bin/tokokurameh-api.previous`. It does not stop or recreate MySQL.

## 3. VPS Operations

```bash
sudo systemctl status tokokurameh-api
sudo journalctl -u tokokurameh-api -n 100 --no-pager
curl -i http://127.0.0.1:8080/ping
curl -i https://api.klampisdepo.com/ping
```

Rollback to the prior binary:

```bash
cd /var/www/tokokurameh
sudo cp -p bin/tokokurameh-api.previous bin/tokokurameh-api
sudo systemctl restart tokokurameh-api
```

The API is managed by systemd, not Docker Compose. MySQL remains Docker-managed; do not remove its `db_data` volume. The API's uploaded files live in `/var/www/tokokurameh/uploads`.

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

Connect to the VPS, then enter the database password at the prompt:

```bash
docker exec -it tokokurameh-mysql sh -c 'mysql -u"$MYSQL_USER" -p "$MYSQL_DATABASE"'
```

For example, after connecting to MySQL:

```sql
SELECT id, name, is_cash_session_enabled FROM stores;
SELECT id, username, role, store_id FROM users;
SELECT COUNT(*) AS items FROM items;
SELECT COUNT(*) AS transactions FROM transactions;
```
