import 'dart:js_interop';

@JS('window.matchMedia')
external _MediaQueryList _matchMedia(String query);

extension type _MediaQueryList(JSObject _) implements JSObject {
  external bool get matches;
}

bool prefersReducedMotion() =>
    _matchMedia('(prefers-reduced-motion: reduce)').matches;
