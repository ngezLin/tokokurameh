package routes_test

import (
	"bytes"
	"encoding/json"
	"fmt"
	"net/http"
	"net/http/httptest"
	"os"
	"testing"
	"time"

	"tokokurameh-api/src/config"
	"tokokurameh-api/src/models"
	"tokokurameh-api/src/routes"
	"tokokurameh-api/src/utils"

	"github.com/gin-gonic/gin"
	"gorm.io/driver/mysql"
	"gorm.io/gorm"
	"gorm.io/gorm/logger"
	"gorm.io/gorm/schema"
)

// These tests exercise the owner-facing /users endpoints to guarantee:
//  1. developer accounts never appear in (or are reachable from) a customer's
//     role-management surface, and
//  2. an owner can never see or mutate staff belonging to another store.
//
// They need a MySQL instance because the production schema relies on ENUM
// columns. Set TEST_MYSQL_DSN, e.g.
//
//	TEST_MYSQL_DSN="root:pass@tcp(127.0.0.1:3306)/kd_test?charset=utf8mb4&parseTime=True&loc=Local"
//
// The database named in the DSN must already exist; tables are created and
// dropped per test.

type userResponse struct {
	ID       uint    `json:"id"`
	Username string  `json:"username"`
	Password string  `json:"password"`
	Role     string  `json:"role"`
	StoreID  *uint   `json:"store_id"`
	Store    *storeR `json:"store"`
	Error    string  `json:"error"`
	Code     string  `json:"code"`
}

type storeR struct {
	ID uint `json:"id"`
}

func resolveDB(t *testing.T) *gorm.DB {
	t.Helper()
	dsn := os.Getenv("TEST_MYSQL_DSN")
	if dsn == "" {
		t.Skip("TEST_MYSQL_DSN not set; skipping DB-backed user authorization tests")
	}

	db, err := gorm.Open(mysql.Open(dsn), &gorm.Config{
		Logger: logger.Default.LogMode(logger.Silent),
		NamingStrategy: schema.NamingStrategy{
			SingularTable: false,
		},
	})
	if err != nil {
		t.Fatalf("failed to connect to test database: %v", err)
	}

	if err := db.Migrator().DropTable(&models.Store{}, &models.User{}); err != nil {
		t.Fatalf("failed to reset tables: %v", err)
	}
	if err := db.AutoMigrate(
		&models.Store{},
		&models.User{},
		&models.Category{},
		&models.Item{},
	); err != nil {
		t.Fatalf("failed to migrate: %v", err)
	}
	// Match production role ENUM.
	if err := db.Exec("ALTER TABLE users MODIFY COLUMN role ENUM('admin','cashier','owner','dev') DEFAULT 'cashier'").Error; err != nil {
		t.Fatalf("failed to set role enum: %v", err)
	}
	db.Exec("ALTER TABLE users AUTO_INCREMENT = 1")

	config.DB = db
	return db
}

func setupUserRouter(t *testing.T) *gin.Engine {
	t.Helper()
	gin.SetMode(gin.TestMode)
	router := gin.New()
	routes.RegisterRoutes(router)
	return router
}

func seedFixture(t *testing.T) (store1, store2 models.Store, dev, owner1, cashier1, cashier2 models.User) {
	t.Helper()
	db := resolveDB(t)

	store1 = models.Store{Name: "Store One"}
	store2 = models.Store{Name: "Store Two"}
	if err := db.Create(&store1).Error; err != nil {
		t.Fatalf("create store1: %v", err)
	}
	if err := db.Create(&store2).Error; err != nil {
		t.Fatalf("create store2: %v", err)
	}

	// Dev account deliberately shares store1 to reproduce the "leak" fixture:
	// even if a dev row is attached to a store, it must stay invisible.
	dev = models.User{Username: "dev_secret", Password: "internal_dev_password_hash", Role: "dev", StoreID: nil}
	owner1 = models.User{Username: "owner1", Password: "x", Role: "owner", StoreID: &store1.ID}
	cashier1 = models.User{Username: "cashier1", Password: "x", Role: "cashier", StoreID: &store1.ID}
	cashier2 = models.User{Username: "cashier2", Password: "x", Role: "cashier", StoreID: &store2.ID}
	for _, u := range []*models.User{&dev, &owner1, &cashier1, &cashier2} {
		if err := db.Create(u).Error; err != nil {
			t.Fatalf("create user: %v", err)
		}
	}
	return
}

func doRequest(t *testing.T, router *gin.Engine, method, path string, body interface{}) *httptest.ResponseRecorder {
	t.Helper()

	var payload []byte
	if body != nil {
		b, err := json.Marshal(body)
		if err != nil {
			t.Fatalf("marshal body: %v", err)
		}
		payload = b
	}

	req, err := http.NewRequest(method, path, bytes.NewReader(payload))
	if err != nil {
		t.Fatalf("new request: %v", err)
	}
	req.Header.Set("Content-Type", "application/json")
	token := bearerToken(t, method, path)
	if token != "" {
		req.Header.Set("Authorization", "Bearer "+token)
	}

	rec := httptest.NewRecorder()
	router.ServeHTTP(rec, req)
	return rec
}

// bearerToken is set per test via the package-level tokenFor hook.
var tokenFor func(method, path string) string

func bearerToken(t *testing.T, method, path string) string {
	t.Helper()
	if tokenFor == nil {
		return ""
	}
	return tokenFor(method, path)
}

// withToken scopes a signed JWT to the next request performed by the test.
func withToken(userID uint, username, role string, storeID *uint) {
	tokenFor = func(_, _ string) string {
		tok, err := utils.GenerateToken(userID, username, role, storeID)
		if err != nil {
			panic(err)
		}
		return tok
	}
}

func noToken() {
	tokenFor = func(_, _ string) string { return "" }
}

func decodeUsers(t *testing.T, rec *httptest.ResponseRecorder) []userResponse {
	t.Helper()
	var users []userResponse
	if err := json.Unmarshal(rec.Body.Bytes(), &users); err != nil {
		t.Fatalf("decode users (status %d, body %s): %v", rec.Code, rec.Body.String(), err)
	}
	return users
}

// --- Visibility -------------------------------------------------------------

func TestOwnerStaffListHidesDevAccounts(t *testing.T) {
	store1, _, dev, owner1, cashier1, _ := seedFixture(t)
	router := setupUserRouter(t)

	withToken(owner1.ID, owner1.Username, "owner", owner1.StoreID)
	rec := doRequest(t, router, http.MethodGet, "/users/", nil)

	if rec.Code != http.StatusOK {
		t.Fatalf("expected 200, got %d (%s)", rec.Code, rec.Body.String())
	}

	body := rec.Body.String()
	if bytes.Contains([]byte(body), []byte(dev.Username)) {
		t.Fatalf("developer username leaked in owner staff list: %s", body)
	}
	if bytes.Contains([]byte(body), []byte(dev.Password)) {
		t.Fatalf("credentials leaked in owner staff list: %s", body)
	}

	users := decodeUsers(t, rec)
	if len(users) != 2 {
		t.Fatalf("expected 2 staff for store, got %d: %s", len(users), body)
	}
	for _, u := range users {
		if u.Role == "dev" {
			t.Fatalf("dev account returned to owner: %+v", u)
		}
		if u.StoreID == nil || *u.StoreID != store1.ID {
			t.Fatalf("user from another store returned to owner: %+v", u)
		}
		if u.Username != cashier1.Username && u.Username != owner1.Username {
			t.Fatalf("unexpected user in store list: %+v", u)
		}
	}
}

// --- Store isolation --------------------------------------------------------

func TestStoreActivationGuardsOperationsAndAllowsDevManagement(t *testing.T) {
	store1, _, dev, owner1, cashier1, _ := seedFixture(t)
	router := setupUserRouter(t)
	activationPath := fmt.Sprintf("/stores/%d/activation", store1.ID)

	withToken(owner1.ID, owner1.Username, "owner", owner1.StoreID)
	rec := doRequest(t, router, http.MethodGet, "/items/", nil)
	if rec.Code != http.StatusOK {
		t.Fatalf("active store should access items, got %d (%s)", rec.Code, rec.Body.String())
	}

	rec = doRequest(t, router, http.MethodPut, activationPath, map[string]bool{"is_active": false})
	if rec.Code != http.StatusForbidden {
		t.Fatalf("owner must not deactivate store, got %d (%s)", rec.Code, rec.Body.String())
	}

	withToken(cashier1.ID, cashier1.Username, "cashier", cashier1.StoreID)
	rec = doRequest(t, router, http.MethodPut, activationPath, map[string]bool{"is_active": false})
	if rec.Code != http.StatusForbidden {
		t.Fatalf("cashier must not deactivate store, got %d (%s)", rec.Code, rec.Body.String())
	}

	withToken(dev.ID, dev.Username, "dev", dev.StoreID)
	rec = doRequest(t, router, http.MethodPut, activationPath, map[string]bool{"is_active": false})
	if rec.Code != http.StatusOK {
		t.Fatalf("dev should deactivate store, got %d (%s)", rec.Code, rec.Body.String())
	}
	rec = doRequest(t, router, http.MethodGet, "/stores/", nil)
	if rec.Code != http.StatusOK {
		t.Fatalf("dev should manage stores while one is inactive, got %d (%s)", rec.Code, rec.Body.String())
	}

	withToken(owner1.ID, owner1.Username, "owner", owner1.StoreID)
	rec = doRequest(t, router, http.MethodGet, "/items/", nil)
	if rec.Code != http.StatusForbidden {
		t.Fatalf("inactive store should not access items, got %d (%s)", rec.Code, rec.Body.String())
	}
	rec = doRequest(t, router, http.MethodPut, "/stores/current", map[string]bool{"is_active": true})
	if rec.Code != http.StatusOK {
		t.Fatalf("owner profile update should remain available, got %d (%s)", rec.Code, rec.Body.String())
	}
	var inactiveStore models.Store
	if err := config.DB.First(&inactiveStore, store1.ID).Error; err != nil {
		t.Fatalf("reload inactive store: %v", err)
	}
	if inactiveStore.IsActive {
		t.Fatal("owner reactivated the store via profile update")
	}

	withToken(dev.ID, dev.Username, "dev", dev.StoreID)
	rec = doRequest(t, router, http.MethodPut, activationPath, map[string]bool{"is_active": true})
	if rec.Code != http.StatusOK {
		t.Fatalf("dev should reactivate store, got %d (%s)", rec.Code, rec.Body.String())
	}

	withToken(owner1.ID, owner1.Username, "owner", owner1.StoreID)
	rec = doRequest(t, router, http.MethodGet, "/items/", nil)
	if rec.Code != http.StatusOK {
		t.Fatalf("reactivated store should access items, got %d (%s)", rec.Code, rec.Body.String())
	}
}

func TestOwnerCannotSeeOtherStoreStaff(t *testing.T) {
	_, _, _, owner1, _, cashier2 := seedFixture(t)
	router := setupUserRouter(t)

	withToken(owner1.ID, owner1.Username, "owner", owner1.StoreID)
	rec := doRequest(t, router, http.MethodGet, "/users/?store_id=999", nil)
	if rec.Code != http.StatusOK {
		t.Fatalf("expected 200, got %d", rec.Code)
	}
	for _, u := range decodeUsers(t, rec) {
		if u.Username == cashier2.Username {
			t.Fatalf("owner leaked staff from another store: %+v", u)
		}
	}
}

func TestOwnerCannotUpdateOrDeleteOtherStoreStaff(t *testing.T) {
	_, _, _, owner1, _, cashier2 := seedFixture(t)
	router := setupUserRouter(t)
	withToken(owner1.ID, owner1.Username, "owner", owner1.StoreID)

	rec := doRequest(t, router, http.MethodPut, fmt.Sprintf("/users/%d", cashier2.ID),
		map[string]string{"username": "hijacked"})
	if rec.Code != http.StatusForbidden {
		t.Fatalf("expected 403 updating other-store staff, got %d (%s)", rec.Code, rec.Body.String())
	}

	time.Sleep(1100 * time.Millisecond) // debounce window
	rec = doRequest(t, router, http.MethodDelete, fmt.Sprintf("/users/%d", cashier2.ID), nil)
	if rec.Code != http.StatusForbidden {
		t.Fatalf("expected 403 deleting other-store staff, got %d (%s)", rec.Code, rec.Body.String())
	}

	var still models.User
	if err := config.DB.First(&still, cashier2.ID).Error; err != nil {
		t.Fatalf("other-store staff was deleted: %v", err)
	}
	if still.Username != "cashier2" {
		t.Fatalf("other-store staff was modified: %+v", still)
	}
}

func TestOwnerCannotReassignStaffToAnotherStore(t *testing.T) {
	store1, store2, _, owner1, cashier1, _ := seedFixture(t)
	router := setupUserRouter(t)
	withToken(owner1.ID, owner1.Username, "owner", owner1.StoreID)

	rec := doRequest(t, router, http.MethodPut, fmt.Sprintf("/users/%d", cashier1.ID),
		map[string]interface{}{"store_id": store2.ID})
	if rec.Code != http.StatusForbidden {
		t.Fatalf("expected 403 moving staff to another store, got %d (%s)", rec.Code, rec.Body.String())
	}

	var u models.User
	config.DB.First(&u, cashier1.ID)
	if u.StoreID == nil || *u.StoreID != store1.ID {
		t.Fatalf("staff was moved out of its store: %+v", u)
	}
}

func TestOwnerCannotCreateStaffInAnotherStore(t *testing.T) {
	_, store2, _, owner1, _, _ := seedFixture(t)
	router := setupUserRouter(t)
	withToken(owner1.ID, owner1.Username, "owner", owner1.StoreID)

	rec := doRequest(t, router, http.MethodPost, "/users/", map[string]interface{}{
		"username": "intruder",
		"password": "pass1234",
		"role":     "cashier",
		"store_id": store2.ID,
	})
	if rec.Code != http.StatusForbidden {
		t.Fatalf("expected 403 creating staff in another store, got %d (%s)", rec.Code, rec.Body.String())
	}
}

// --- Privilege escalation ---------------------------------------------------

func TestOwnerCannotCreateOrPromoteToDev(t *testing.T) {
	_, _, _, owner1, cashier1, _ := seedFixture(t)
	router := setupUserRouter(t)
	withToken(owner1.ID, owner1.Username, "owner", owner1.StoreID)

	rec := doRequest(t, router, http.MethodPost, "/users/", map[string]interface{}{
		"username": "evil_dev",
		"password": "pass1234",
		"role":     "dev",
	})
	if rec.Code != http.StatusForbidden {
		t.Fatalf("expected 403 creating dev account, got %d (%s)", rec.Code, rec.Body.String())
	}

	time.Sleep(1100 * time.Millisecond)

	rec = doRequest(t, router, http.MethodPut, fmt.Sprintf("/users/%d", cashier1.ID),
		map[string]string{"role": "dev"})
	if rec.Code != http.StatusForbidden {
		t.Fatalf("expected 403 promoting to dev, got %d (%s)", rec.Code, rec.Body.String())
	}
}

func TestOwnerCannotTouchDevAccountByID(t *testing.T) {
	_, _, dev, owner1, _, _ := seedFixture(t)
	router := setupUserRouter(t)
	withToken(owner1.ID, owner1.Username, "owner", owner1.StoreID)

	// The dev row is "global" (no store). Even knowing the ID must not help.
	rec := doRequest(t, router, http.MethodPut, fmt.Sprintf("/users/%d", dev.ID),
		map[string]string{"username": "pwned"})
	if rec.Code != http.StatusForbidden {
		t.Fatalf("expected 403 updating dev account, got %d (%s)", rec.Code, rec.Body.String())
	}

	time.Sleep(1100 * time.Millisecond)

	rec = doRequest(t, router, http.MethodDelete, fmt.Sprintf("/users/%d", dev.ID), nil)
	if rec.Code != http.StatusForbidden {
		t.Fatalf("expected 403 deleting dev account, got %d (%s)", rec.Code, rec.Body.String())
	}

	var still models.User
	if err := config.DB.First(&still, dev.ID).Error; err != nil {
		t.Fatalf("dev account was deleted: %v", err)
	}
	if still.Username != dev.Username {
		t.Fatalf("dev account was modified: %+v", still)
	}
}

// --- Tenant context ---------------------------------------------------------

func TestOwnerWithoutStoreCannotListUsers(t *testing.T) {
	_, _, _, owner1, _, _ := seedFixture(t)
	router := setupUserRouter(t)

	// Token without a store claim (e.g. stale/forged scope).
	withToken(owner1.ID, owner1.Username, "owner", nil)
	rec := doRequest(t, router, http.MethodGet, "/users/", nil)
	if rec.Code != http.StatusForbidden {
		t.Fatalf("expected 403 without store context, got %d (%s)", rec.Code, rec.Body.String())
	}
}

func TestOwnerTokenUsesCurrentStoreAssignment(t *testing.T) {
	_, store2, _, owner1, cashier1, cashier2 := seedFixture(t)
	router := setupUserRouter(t)

	// A still-valid token for the old store must not preserve access after the
	// owner's current store assignment changes.
	withToken(owner1.ID, owner1.Username, "owner", owner1.StoreID)
	if err := config.DB.Model(&models.User{}).
		Where("id = ?", owner1.ID).
		Update("store_id", store2.ID).Error; err != nil {
		t.Fatalf("update owner's store: %v", err)
	}

	rec := doRequest(t, router, http.MethodGet, "/users/?store_id=1", nil)
	if rec.Code != http.StatusOK {
		t.Fatalf("expected 200, got %d (%s)", rec.Code, rec.Body.String())
	}

	users := decodeUsers(t, rec)
	if len(users) != 2 {
		t.Fatalf("expected only current-store staff, got %d: %s", len(users), rec.Body.String())
	}
	for _, u := range users {
		if u.StoreID == nil || *u.StoreID != store2.ID {
			t.Fatalf("owner token retained access to previous store: %+v", u)
		}
		if u.Username == cashier1.Username {
			t.Fatalf("owner can still see staff from previous store: %+v", u)
		}
	}
	if users[0].Username != cashier2.Username && users[1].Username != cashier2.Username {
		t.Fatalf("current store staff missing from response: %s", rec.Body.String())
	}
}

func TestStaleDevTokenDoesNotRetainDeveloperAccess(t *testing.T) {
	store1, _, dev, _, _, cashier2 := seedFixture(t)
	router := setupUserRouter(t)

	// The role in a signed token can outlive a developer account's demotion.
	// Authorization must use the current database role and store assignment.
	if err := config.DB.Model(&models.User{}).
		Where("id = ?", dev.ID).
		Updates(map[string]interface{}{"role": "owner", "store_id": store1.ID}).Error; err != nil {
		t.Fatalf("demote developer account: %v", err)
	}
	withToken(dev.ID, dev.Username, "dev", nil)

	rec := doRequest(t, router, http.MethodGet, "/users/?store_id=2", nil)
	if rec.Code != http.StatusOK {
		t.Fatalf("expected 200, got %d (%s)", rec.Code, rec.Body.String())
	}
	for _, u := range decodeUsers(t, rec) {
		if u.StoreID == nil || *u.StoreID != store1.ID {
			t.Fatalf("stale developer token accessed another store: %+v", u)
		}
		if u.Username == cashier2.Username || u.Role == "dev" {
			t.Fatalf("stale developer access exposed unrelated/internal account: %+v", u)
		}
	}
}

func TestUnauthenticatedUserAccessIsRejected(t *testing.T) {
	seedFixture(t)
	router := setupUserRouter(t)
	noToken()

	for _, tc := range []struct{ method, path string }{
		{http.MethodGet, "/users/"},
		{http.MethodPost, "/users/"},
		{http.MethodPut, "/users/1"},
		{http.MethodDelete, "/users/1"},
	} {
		rec := doRequest(t, router, tc.method, tc.path, nil)
		if rec.Code != http.StatusUnauthorized {
			t.Errorf("%s %s: expected 401, got %d", tc.method, tc.path, rec.Code)
		}
	}
}

func TestNonOwnerRolesCannotAccessUserManagement(t *testing.T) {
	_, _, _, _, cashier1, _ := seedFixture(t)
	router := setupUserRouter(t)
	withToken(cashier1.ID, cashier1.Username, "cashier", cashier1.StoreID)

	rec := doRequest(t, router, http.MethodGet, "/users/", nil)
	if rec.Code != http.StatusForbidden {
		t.Fatalf("expected 403 for cashier, got %d (%s)", rec.Code, rec.Body.String())
	}
}

// --- Legitimate functionality preserved -------------------------------------

func TestOwnerCanCreateUpdateAndDeleteOwnStoreStaff(t *testing.T) {
	store1, _, dev, owner1, cashier1, _ := seedFixture(t)
	router := setupUserRouter(t)
	withToken(owner1.ID, owner1.Username, "owner", owner1.StoreID)

	// Create
	rec := doRequest(t, router, http.MethodPost, "/users/", map[string]interface{}{
		"username": "newstaff",
		"password": "pass1234",
		"role":     "cashier",
	})
	if rec.Code != http.StatusCreated {
		t.Fatalf("expected 201 creating staff, got %d (%s)", rec.Code, rec.Body.String())
	}
	var created userResponse
	json.Unmarshal(rec.Body.Bytes(), &created)
	if created.StoreID == nil || *created.StoreID != store1.ID {
		t.Fatalf("created staff not pinned to owner store: %+v", created)
	}
	if created.Password != "" {
		t.Fatalf("password leaked in create response")
	}

	time.Sleep(1100 * time.Millisecond)

	// Update
	rec = doRequest(t, router, http.MethodPut, fmt.Sprintf("/users/%d", cashier1.ID),
		map[string]string{"username": "cashier1_renamed"})
	if rec.Code != http.StatusOK {
		t.Fatalf("expected 200 updating own staff, got %d (%s)", rec.Code, rec.Body.String())
	}

	time.Sleep(1100 * time.Millisecond)

	// Delete
	rec = doRequest(t, router, http.MethodDelete, fmt.Sprintf("/users/%d", cashier1.ID), nil)
	if rec.Code != http.StatusOK {
		t.Fatalf("expected 200 deleting own staff, got %d (%s)", rec.Code, rec.Body.String())
	}
	var gone models.User
	if err := config.DB.First(&gone, cashier1.ID).Error; err == nil {
		t.Fatalf("staff was not deleted")
	}

	// Dev account untouched.
	var still models.User
	if err := config.DB.First(&still, dev.ID).Error; err != nil {
		t.Fatalf("dev account should still exist: %v", err)
	}
}

func TestDevAccountsDoNotBlockOwnerStaffCreation(t *testing.T) {
	store1, _, _, owner1, _, _ := seedFixture(t)

	// Dev rows attached to a store must not interfere with ordinary staff management.
	for i := 0; i < 4; i++ {
		sid := store1.ID
		config.DB.Create(&models.User{
			Username: fmt.Sprintf("dev%d", i),
			Password: "x",
			Role:     "dev",
			StoreID:  &sid,
		})
	}

	router := setupUserRouter(t)
	withToken(owner1.ID, owner1.Username, "owner", owner1.StoreID)

	rec := doRequest(t, router, http.MethodPost, "/users/", map[string]interface{}{
		"username": "c4",
		"password": "pass1234",
		"role":     "cashier",
	})
	if rec.Code != http.StatusCreated {
		t.Fatalf("owner should be able to create staff; expected 201, got %d (%s)", rec.Code, rec.Body.String())
	}
}
