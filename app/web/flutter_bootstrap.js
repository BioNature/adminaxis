{{flutter_js}}
{{flutter_build_config}}

// Everything comes from the Control Plane itself (LAN, no CDN): CanvasKit is
// built in (--no-web-resources-cdn) and missing-glyph fonts are not fetched
// from Google (the panel bundles its own fonts; the server's CSP blocks
// outside addresses anyway).
_flutter.loader.load({
  config: {
    canvasKitBaseUrl: "canvaskit/",
    fontFallbackBaseUrl: "fonts-fallback/",
  },
});
