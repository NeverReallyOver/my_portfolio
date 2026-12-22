/// Whether the visitor asked their system for less motion.
///
/// Flutter Web doesn't read this setting, so the browser is asked directly.
library;

export 'reduced_motion_stub.dart'
    if (dart.library.js_interop) 'reduced_motion_web.dart';
