import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:flutter/widgets.dart';

void whenShown(void Function() start) {
  final binding = WidgetsBinding.instance;
  Future.any([
    binding.waitUntilFirstFrameRasterized,
    // In case the browser never reports the frame.
    Future<void>.delayed(const Duration(seconds: 2)),
  ]).then((_) {
    if (globalContext.has('appShown')) {
      globalContext.callMethod('appShown'.toJS);
    }
    start();
  });
}
