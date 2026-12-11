# Store activation and migration

## Store access

All stores use the same POS features. A store is active by default. Inactive stores receive HTTP 403 (`STORE_INACTIVE`) from authenticated operational API routes. The existing `dev` system-administrator role can access the store-management routes while a store is inactive.

System administrators can toggle activation from **Store Management** in the mobile app or call:

```http
PUT /stores/{store_id}/activation
Authorization: Bearer <dev access token>
Content-Type: application/json

{"is_active": false}
```

Only the existing `dev` role is authorized. The store ID is taken from the route for this administrative action. Store profile endpoints use explicit profile DTOs and ignore `is_active`; owners and cashiers cannot activate or deactivate a store.

## Database migration

The migration runs during API startup using the existing GORM migration flow and is compatible with the project's MySQL 8.0 deployment:

1. Add `stores.is_active` as `NOT NULL DEFAULT TRUE` when absent.
2. Backfill any NULL activation values to `TRUE`.
3. Drop only the obsolete store columns `tier`, `subscription_status`, `subscription_expires_at`, `max_items`, `billing_cycle`, and `billing_note` when present.

The migration does not drop or recreate tables, and does not change store IDs or POS operational records. The legacy subscription-log table is intentionally retained. Before deploying, take and verify a MySQL backup. Deploy the new API as a coordinated single-instance restart; do not run old and new API binaries concurrently because the new startup migration removes columns expected by the old binary. Do not roll back to the old binary after this schema migration; use a forward fix or restore the verified database backup with the matching application version.

After startup, verify the migration using a database account with appropriate read access:

```sql
SELECT COUNT(*) AS inactive_stores FROM stores WHERE is_active = FALSE;
SHOW COLUMNS FROM stores;
```

Confirm the six obsolete subscription columns are absent and that the inactive-store count matches the intended manual activations. Newly migrated existing stores should remain active.

## Out-of-scope web client

The requested code scope was `app/api` and `app/mobile`; `app/web` was not changed. Repository search found that the web client still links to `/subscription`, calls `/subscription/status`, and branches receipt branding on `store.tier`. Reconcile or retire those web references before deploying the API change if that client is still in use; the removed endpoint and tier fields are no longer supported.

## Security and toolchain notes

- The API CORS policy uses exact production origins (`https://klampisdepo.com`, `https://www.klampisdepo.com`, and `https://tokokurameh.vercel.app`) plus exact local development origins. Arbitrary Vercel previews are rejected. Credentials are disabled; the frontend uses an explicitly allowed `Authorization` bearer header and no cookie-based authentication was found.
- Build and validate the API with Go 1.26.12. The C8 fixes update `golang.org/x/net` to v0.64.0, `github.com/quic-go/quic-go` to v0.59.1, and `golang.org/x/text` to v0.44.0. The x/net version requires x/text v0.44.0 or later.
- Final `govulncheck ./...` reports zero reachable vulnerabilities. Verbose output still reports GO-2026-7038 in the Go 1.26.12 standard library (`encoding/json`), fixed in Go 1.27.5; the scanner did not find a reachable call path. This remaining module-level finding is not included in the requested C8 reachable-finding set.
