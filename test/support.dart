import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_portfolio/main.dart';
import 'package:my_portfolio/theme.dart';
import 'package:my_portfolio/widgets/scroll_scenes.dart';

/// Loads the real font, so overflow checks use the widths visitors see.
Future<void> loadSiteFont() async {
  final bytes = File('assets/fonts/AnekLatin-Variable.ttf').readAsBytesSync();
  await (FontLoader(Fonts.family)
        ..addFont(Future.value(ByteData.sublistView(bytes))))
      .load();
}

Future<void> pumpSite(WidgetTester tester, double width,
    {double height = 900}) async {
  tester.view.physicalSize = Size(width, height);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(const PortfolioApp());
  await tester.pump(const Duration(milliseconds: 400));
}

/// Unmounts the page so its timers stop before the test ends.
Future<void> closeSite(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 3));
}

/// Headlines split into words to animate, so look for the whole headline.
Finder headline(String text) =>
    find.byWidgetPredicate((w) => w is RevealText && w.text == text);

Future<void> reveal(WidgetTester tester, Finder finder) async {
  // Centred, so the fixed top bar never covers the target.
  await Scrollable.ensureVisible(tester.element(finder), alignment: 0.5);
  await tester.pump(const Duration(milliseconds: 400));
}

/// Lets a scroll to another screen, and the phone's turn after it, finish.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 20; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}
