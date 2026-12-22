{{flutter_js}}
{{flutter_build_config}}

// No service worker: it downloaded both the WebAssembly and the JavaScript
// build before starting. The drawing engine comes from this site, not a CDN.
_flutter.loader.load({
  config: { canvasKitBaseUrl: 'canvaskit/' },
});
