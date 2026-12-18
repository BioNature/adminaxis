package webui

import (
	"bytes"
	"compress/gzip"
	"io"
	"net/http"
	"net/http/httptest"
	"strings"
	"testing"
	"testing/fstest"
)

func get(t *testing.T, h http.Handler, method, path string, hdr map[string]string) *http.Response {
	t.Helper()
	req := httptest.NewRequest(method, path, nil)
	for k, v := range hdr {
		req.Header.Set(k, v)
	}
	rec := httptest.NewRecorder()
	h.ServeHTTP(rec, req)
	return rec.Result()
}

func body(t *testing.T, r *http.Response) string {
	t.Helper()
	var rd io.Reader = r.Body
	if r.Header.Get("Content-Encoding") == "gzip" {
		zr, err := gzip.NewReader(r.Body)
		if err != nil {
			t.Fatal(err)
		}
		rd = zr
	}
	b, err := io.ReadAll(rd)
	if err != nil {
		t.Fatal(err)
	}
	return string(b)
}

func TestHandler(t *testing.T) {
	js := strings.Repeat("console.log('panel');\n", 200)
	var gz bytes.Buffer
	zw := gzip.NewWriter(&gz)
	_, _ = zw.Write([]byte(js))
	_ = zw.Close()
	h := newHandler(fstest.MapFS{
		"dist/index.html":        {Data: []byte("<html>panel</html>")},
		"dist/main.dart.js.gz":   {Data: gz.Bytes()},
		"dist/assets/NOTICES":    {Data: []byte("licences")},
		"dist/canvaskit/ck.wasm": {Data: []byte("\x00asm")},
		"dist/.last_build_id":    {Data: []byte("x")},
	})

	r := get(t, h, http.MethodGet, "/", nil)
	if r.StatusCode != 200 || body(t, r) != "<html>panel</html>" {
		t.Fatalf("GET / = %d", r.StatusCode)
	}
	if csp := r.Header.Get("Content-Security-Policy"); !strings.Contains(csp, "default-src 'self'") || !strings.Contains(csp, "frame-ancestors 'none'") {
		t.Fatalf("CSP = %q", csp)
	}
	if r.Header.Get("X-Content-Type-Options") != "nosniff" || r.Header.Get("Server") != "" {
		t.Fatalf("headers = %v", r.Header)
	}
	etag := r.Header.Get("ETag")
	if r := get(t, h, http.MethodGet, "/", map[string]string{"If-None-Match": etag}); r.StatusCode != http.StatusNotModified {
		t.Fatalf("revalidation = %d, want 304", r.StatusCode)
	}
	// The panel is one page: other paths without an extension get it too.
	if r := get(t, h, http.MethodGet, "/moje-konto", nil); r.StatusCode != 200 || body(t, r) != "<html>panel</html>" {
		t.Fatalf("GET /moje-konto = %d", r.StatusCode)
	}
	if r := get(t, h, http.MethodGet, "/assets/NOTICES", nil); body(t, r) != "licences" {
		t.Fatal("extensionless file not served")
	}
	r = get(t, h, http.MethodGet, "/main.dart.js", map[string]string{"Accept-Encoding": "gzip, br"})
	if r.Header.Get("Content-Encoding") != "gzip" || body(t, r) != js || !strings.HasPrefix(r.Header.Get("Content-Type"), "text/javascript") {
		t.Fatalf("gzip js: %v", r.Header)
	}
	// Without gzip support the server unpacks it.
	r = get(t, h, http.MethodGet, "/main.dart.js", nil)
	if r.Header.Get("Content-Encoding") != "" || body(t, r) != js {
		t.Fatalf("plain js: %v", r.Header)
	}
	if r := get(t, h, http.MethodGet, "/main.dart.js.gz", nil); r.StatusCode != http.StatusNotFound {
		t.Fatalf("GET /main.dart.js.gz = %d, want 404", r.StatusCode)
	}
	if r := get(t, h, http.MethodGet, "/canvaskit/ck.wasm", nil); r.Header.Get("Content-Type") != "application/wasm" {
		t.Fatalf("wasm type = %q", r.Header.Get("Content-Type"))
	}
	for _, p := range []string{"/missing.js", "/.last_build_id", "/../dist/index.html.bak"} {
		if r := get(t, h, http.MethodGet, p, nil); r.StatusCode != http.StatusNotFound {
			t.Fatalf("GET %s = %d, want 404", p, r.StatusCode)
		}
	}
	if r := get(t, h, http.MethodPost, "/", nil); r.StatusCode != http.StatusMethodNotAllowed {
		t.Fatalf("POST / = %d", r.StatusCode)
	}
}

func TestHandlerWithoutPanel(t *testing.T) {
	h := newHandler(fstest.MapFS{"dist/.gitkeep": {}})
	r := get(t, h, http.MethodGet, "/", nil)
	if r.StatusCode != 200 || !strings.Contains(body(t, r), "nie zawiera panelu") {
		t.Fatalf("GET / without panel = %d", r.StatusCode)
	}
}
