/// Completes when the page is really on screen, and lets web/index.html fade
/// out the copy of the opening it was showing.
///
/// Flutter's own first-frame event comes when the frame is handed over to be
/// drawn, a few hundred milliseconds too early on a first visit.
library;

export 'first_frame_stub.dart'
    if (dart.library.js_interop) 'first_frame_web.dart';
