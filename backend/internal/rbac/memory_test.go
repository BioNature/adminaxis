package rbac

import (
	"errors"
	"testing"
	"time"
)

var timeZero time.Time

func TestMemoryAndCache(t *testing.T) {
	ctx := t.Context()
	c := NewCache(NewMemory())
	if err := c.Create(ctx, Role{Name: "AAViewer", Permissions: []string{UsersView}}); err != nil {
		t.Fatal(err)
	}
	if err := c.Create(ctx, Role{Name: "aaviewer"}); !errors.Is(err, ErrExists) {
		t.Fatalf("duplicate name (other case): %v", err)
	}
	rs, _ := c.List(ctx)
	if len(rs) != 3 || rs[0].Name != AdminRole || rs[1].Name != UserRole || rs[2].Name != "AAViewer" {
		t.Fatalf("List = %+v", rs)
	}
	rs[2].Permissions[0] = "changed" // callers get copies
	if err := c.Update(ctx, "AAVIEWER", Role{Name: "AAReader", Permissions: []string{UsersView}}); err != nil {
		t.Fatal(err)
	}
	if err := c.Update(ctx, "AAReader", Role{Name: "AAAdmin"}); !errors.Is(err, ErrExists) {
		t.Fatalf("rename onto AAAdmin: %v", err)
	}
	rs, _ = c.List(ctx)
	if r, ok := Find(rs, "aareader"); !ok || r.Permissions[0] != UsersView {
		t.Fatalf("after rename: %+v", rs)
	}
	if err := c.Delete(ctx, "AAReader"); err != nil {
		t.Fatal(err)
	}
	if err := c.Delete(ctx, "AAReader"); !errors.Is(err, ErrNotFound) {
		t.Fatalf("second delete: %v", err)
	}
	if rs, _ = c.List(ctx); len(rs) != 2 {
		t.Fatalf("List after delete = %+v", rs)
	}
}
