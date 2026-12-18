// Package webui serves the web panel (the Flutter web build) from the
// Control Plane binary itself: no separate web server and nothing loaded
// from outside the LAN.
//
// scripts/build-panel.sh builds the panel into dist/ before `go build`,
// most files already gzip-compressed (name.gz), which keeps the binary
// small; they are sent as they are. Without it (a plain `go build`, tests) the binary still works and the
// panel address shows a short page saying the panel is not included.
package webui

import (
	"bytes"
	"compress/gzip"
	"crypto/sha256"
	"embed"
	"encoding/hex"
	"io"
	"io/fs"
	"mime"
	"net/http"
	"path"
	"strings"
	"time"
)

//go:embed all:dist
var embedded embed.FS

// ContentSecurityPolicy allows only the panel's own files and API.
// CanvasKit (Flutter's renderer) is WebAssembly: 'wasm-unsafe-eval'.
// Flutter sets inline styles on its elements: style-src 'unsafe-inline'.
const ContentSecurityPolicy = "default-src 'self'; " +
	"script-src 'self' 'wasm-unsafe-eval'; " +
	"style-src 'self' 'unsafe-inline'; " +
	"img-src 'self' data: blob:; " +
	"font-src 'self' data:; " +
	"connect-src 'self'; " +
	"worker-src 'self' blob:; " +
	"object-src 'none'; base-uri 'self'; form-action 'self'; frame-ancestors 'none'"

type file struct {
	data  []byte
	gzip  bool // data is gzip-compressed
	ctype string
	etag  string
}

// Handler serves the panel. Paths without a file extension that are not
// files get index.html (the panel is a single page).
func Handler() http.Handler {
	return newHandler(embedded)
}

func newHandler(root fs.FS) http.Handler {
	files := map[string]*file{}
	sub, err := fs.Sub(root, "dist")
	if err == nil {
		_ = fs.WalkDir(sub, ".", func(p string, d fs.DirEntry, err error) error {
			if err != nil || d.IsDir() || strings.HasPrefix(path.Base(p), ".") {
				return nil
			}
			data, err := fs.ReadFile(sub, p)
			if err != nil {
				return nil
			}
			sum := sha256.Sum256(data)
			name, gz := strings.CutSuffix(p, ".gz")
			ctype := mime.TypeByExtension(path.Ext(name))
			if ctype == "" {
				ctype = "application/octet-stream"
				if !gz {
					ctype = http.DetectContentType(data)
				}
			}
			files["/"+name] = &file{data: data, gzip: gz, ctype: ctype, etag: `"` + hex.EncodeToString(sum[:12]) + `"`}
			return nil
		})
	}
	if files["/index.html"] == nil {
		files["/index.html"] = &file{data: []byte(notIncludedPage), ctype: "text/html; charset=utf-8", etag: `"none"`}
	}
	return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		h := w.Header()
		h.Set("Content-Security-Policy", ContentSecurityPolicy)
		h.Set("X-Content-Type-Options", "nosniff")
		h.Set("X-Frame-Options", "DENY")
		h.Set("Referrer-Policy", "no-referrer")
		if r.Method != http.MethodGet && r.Method != http.MethodHead {
			h.Set("Allow", "GET, HEAD")
			http.Error(w, "method not allowed", http.StatusMethodNotAllowed)
			return
		}
		p := path.Clean("/" + r.URL.Path)
		if p == "/" {
			p = "/index.html"
		}
		f := files[p]
		if f == nil {
			if path.Ext(p) != "" {
				http.NotFound(w, r)
				return
			}
			f = files["/index.html"]
		}
		// File names of the Flutter build do not change between versions,
		// so the browser always asks; the ETag makes that cheap.
		h.Set("Cache-Control", "no-cache")
		h.Set("ETag", f.etag)
		h.Set("Content-Type", f.ctype)
		h.Add("Vary", "Accept-Encoding")
		body := f.data
		if f.gzip {
			if acceptsGzip(r) {
				h.Set("Content-Encoding", "gzip")
			} else {
				// Every browser takes gzip; this is for simple tools.
				zr, err := gzip.NewReader(bytes.NewReader(f.data))
				if err != nil {
					http.Error(w, "damaged file", http.StatusInternalServerError)
					return
				}
				plain, err := io.ReadAll(zr)
				if err != nil {
					http.Error(w, "damaged file", http.StatusInternalServerError)
					return
				}
				body = plain
				h.Set("ETag", strings.TrimSuffix(f.etag, `"`)+`-plain"`)
			}
		}
		http.ServeContent(w, r, "", time.Time{}, bytes.NewReader(body))
	})
}

func acceptsGzip(r *http.Request) bool {
	for _, part := range strings.Split(r.Header.Get("Accept-Encoding"), ",") {
		if strings.TrimSpace(strings.SplitN(part, ";", 2)[0]) == "gzip" {
			return true
		}
	}
	return false
}

const notIncludedPage = `<!DOCTYPE html>
<html lang="pl"><head><meta charset="utf-8"><title>AdminAxis</title></head>
<body style="background:#040B1A;color:#E2E8F0;font-family:system-ui,sans-serif;padding:48px">
<p>Ta kompilacja AdminAxis nie zawiera panelu webowego. Działają konsola i API.</p>
</body></html>
`
