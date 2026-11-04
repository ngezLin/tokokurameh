# API Architecture & Endpoint Reference - Klampis Depo

This document is the authoritative reference for the **Tokoku Rameh** Go backend API (`tokokurameh-api`). It covers architecture, role-based access control, multi-store resolution, database schemas, and all available HTTP endpoints.

---

## 1. Technical Foundation

* **Runtime:** Go 1.24 (Gin Web Framework)
* **ORM:** GORM with MySQL 8.0 driver
* **Base Directory:** `api/`
* **Default Port:** `8080` (Proxied in production via Nginx at `https://api.klampisdepo.com`)
* **Authentication:** JWT Bearer tokens (`Authorization: Bearer <token>`)

---

## 2. Multi-Store Architecture

### Scoping Model
All core operational data is isolated per store:
* `items` (`store_id`)
* `categories` (`store_id`)
* `transactions` (`store_id`)
* `cash_sessions` (`store_id`)
* `attendances` (`store_id`)
* `inventory_logs` (`store_id`)
* `po_bills` (`store_id`)
* `users` (`store_id`, nullable for global accounts)

### Store ID Resolution (`common.ResolveStoreID`)
When handling requests, the backend determines the active `store_id` in this exact priority order:
1. **User JWT Store Claim** (`claims.StoreID`): If the user is assigned to a specific store (e.g., cashier), this strictly enforces their store.
2. **Query Parameter** (`?store_id=<id>`): Used when global roles (owner/dev) inspect a specific store.
3. **HTTP Header** (`X-Store-ID: <id>`): Sent by mobile/web clients when switching store contexts.
4. **Default Fallback**: Store ID `1` (`Klampis Depo`).

### Cash Session ("Require Cashier Shift")
* Stored per-store in column `stores.is_cash_session_enabled` (`BOOLEAN`).
* Read via `GET /stores/current` or `GET /stores/:id`.
* Toggled via `PUT /stores/current` or `PUT /stores/:id` with body `{"is_cash_session_enabled": boolean}`.
* When disabled (`false`), cashiers can process sales without opening/closing cash drawer shifts.

---

## 3. Role-Based Access Control (RBAC)

| Role | Hierarchy Level | Capabilities |
| :--- | :--- | :--- |
| **`dev`** | Superuser (Top) | Full system access. Can create/assign any role (including other `dev` accounts). Access all maintenance and health endpoints. |
| **`owner`** | Store Owner | Manages all business operations. Can create `admin`, `cashier`, or other `owner` accounts. Can create and configure stores. Can have global access or be assigned to a specific store. |
| **`admin`** | Store Manager | Manages inventory, categories, PO bills, cash drawer reports, and staff attendance. Cannot create owner/dev accounts. |
| **`cashier`** | POS Operator | Strictly assigned to 1 store. Can perform POS sales, open/close shifts, and view store items. Restricted from administrative and owner dashboards. |

---

## 4. API Endpoints Catalog

### Authentication
* `POST /login`
  * **Access:** Public (Rate-limited: 5 requests/min per IP)
  * **Payload:** `{"username": "...", "password": "..."}`
  * **Response:**
    ```json
    {
      "message": "Login successful",
      "token": "eyJhbGciOi...",
      "role": "owner",
      "store_id": 1
    }
    ```

### Store Management
* `GET /stores/` - List all active stores (Authenticated)
* `GET /stores/current` - Get active store metadata & settings (Authenticated)
* `PUT /stores/current` - Update current store settings (e.g. `is_cash_session_enabled`) (`owner`, `dev`)
* `GET /stores/:id` - Get store details by ID (Authenticated)
* `POST /stores/` - Create a new store (`owner`, `dev`)
  * **Payload:** `{"name": "...", "address": "...", "phone": "...", "is_cash_session_enabled": true}`
* `PUT /stores/:id` - Update existing store (`owner`, `dev`)
* `DELETE /stores/:id` - Soft-delete store (`owner`, `dev`)

### Staff & User Management
* `GET /users/` - List staff users (`owner`, `dev`)
  * **Query Params:** `?search=...&role=admin,cashier`
* `POST /users/` - Create a new user (`owner`, `dev`)
  * **Payload:** `{"username": "...", "password": "...", "role": "cashier", "store_id": 1}`
  * *Note: Only `dev` can create accounts with role `dev`.*
* `PUT /users/:id` - Update staff role, password, or store assignment (`owner`, `dev`)
  * *Note: Pass `"store_id": 0` or omit to unassign user to Global Access.*
* `DELETE /users/:id` - Delete user account (`owner`, `dev`)

### Items & Inventory
* `GET /items` - List store inventory (Authenticated)
  * **Query Params:**
    * `page`, `page_size` (max 100)
    * `search` (item name / barcode)
    * `category_id` (filter by category)
    * `missing_buy_price=true` (filters items where `buy_price IS NULL OR buy_price <= 0`)
    * `low_stock=true` (filters items with stock <= low stock threshold)
* `POST /items` - Create item (`owner`, `admin`, `dev`)
* `PUT /items/:id` - Update item details & prices (`owner`, `admin`, `dev`)
* `DELETE /items/:id` - Soft-delete item (`owner`, `admin`, `dev`)
* `GET /public/items` - Public listing for catalog/landing page (Unauthenticated)

### Categories
* `GET /categories` - List categories for active store (Authenticated)
* `POST /categories` - Create category (`owner`, `admin`, `dev`)
* `PUT /categories/:id` - Update category (`owner`, `admin`, `dev`)
* `DELETE /categories/:id` - Delete category (`owner`, `admin`, `dev`)

### Transactions & Point of Sale (POS)
* `GET /transactions` - List transactions with filters (`cashier`, `admin`, `owner`, `dev`)
  * **Query Params:** `page`, `page_size`, `status`, `start_date`, `end_date`, `payment_type`
* `GET /transactions/:id` - Transaction details with items
* `POST /transactions` - Create completed sale or draft (`cashier`, `admin`, `owner`, `dev`)
  * Uses MySQL row-level locking (`FOR UPDATE`) for concurrency-safe stock decrement.
* `PUT /transactions/:id/refund` - Refund transaction (`admin`, `owner`, `dev`)

### Cash Drawer Sessions (Shifts)
* `GET /cash-sessions/current` - Get active cash session for current user & store
* `POST /cash-sessions/open` - Open cashier shift with starting cash amount
* `POST /cash-sessions/close` - Close cashier shift with actual cash count and discrepancy calculation
* `GET /cash-sessions/history` - Historical shift log (`admin`, `owner`, `dev`)

### PO Bills (Purchase Orders)
* `GET /po-bills` - List supplier purchase bills (`admin`, `owner`, `dev`)
* `POST /po-bills` - Create supplier bill with line items
* `PUT /po-bills/:id/pay` - Mark bill as paid

### Dashboard & Analytics
* `GET /dashboard` - Aggregated omzet, net profit, transaction count, and sales charts (`owner`, `dev`)
  * **Query Params:** `period=today|week|month|year|custom`, `start_date`, `end_date`

### System Health & Maintenance
* `GET /ping` - Health check (Returns `{"status": "ok"}`)
* `GET /health` - Server uptime, database status, and memory stats (`dev` only)
* `GET /logs` - Tail recent server log entries (`dev` only)

---

## 5. Security & Performance Rules

1. **Password Protection**: `User.Password` is tagged with `json:"-"` to strictly prevent plaintext or bcrypt hash leakage in JSON payloads.
2. **Anti-Bot Filtering**: Global middleware blocks automated vulnerability scanners hitting `/.env`, `/wp-admin`, etc., returning `403 Forbidden`.
3. **Connection Pooling**: Limited to 5 idle / 25 open connections with 30-minute max lifetime to prevent connection exhaustion.
4. **Base64 Media Handling**: Uploaded images are written directly to disk (`api/uploads/`) and served as public static assets, never stored as raw Base64 in MySQL.
5. **Parameterized Queries**: All database operations use GORM's parameter binding (`?`) to prevent SQL injection.
