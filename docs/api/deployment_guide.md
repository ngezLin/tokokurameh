# API deployment

The API runs as a Go binary under systemd on the production VPS. MySQL is installed natively; production does not use Docker Compose.

## Deploy

From the repository root, run:

```powershell
.\deploy\scripts\deploy-backend.ps1
```

The script builds the Linux API binary, backs up the production database, transfers the binary and systemd unit, restarts the service, and verifies the health endpoint. Use `-SkipBackup` only when a separate verified backup is available. The deployment script is the source of truth for the current deployment procedure.

## Database migration and rollback

The store activation migration adds `stores.is_active` with a default of `TRUE`, backfills null values, and removes obsolete subscription columns (`tier`, `subscription_status`, `subscription_expires_at`, `max_items`, `billing_cycle`, and `billing_note`) when present. Before deploying a binary containing this migration, verify a database backup and deploy as a coordinated single-instance restart.

After the migration has run, do not roll back to an older API binary that expects the removed columns. Prefer a forward fix; restoring a backup requires restoring the matching application version as well.

## Service checks

```bash
sudo systemctl status tokokurameh-api
sudo journalctl -u tokokurameh-api -n 100 --no-pager
curl -i http://127.0.0.1:8080/ping
```

The unit file is maintained at [`../../deploy/tokokurameh-api.service`](../../deploy/tokokurameh-api.service).
