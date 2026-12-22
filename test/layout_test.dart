import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_portfolio/data/portfolio_data.dart';

import 'support.dart';

void main() {
  setUpAll(loadSiteFont);

  // Renders the whole page at phone, tablet and desktop widths. Any layout
  // overflow surfaces as a test failure.
  for (final width in [320.0, 375.0, 768.0, 1024.0, 1440.0, 1920.0]) {
    testWidgets('page lays out at ${width.toInt()} px', (tester) async {
      await pumpSite(tester, width);
      expect(headline(HeroCopy.headline), findsOneWidget);
      expect(headline(Apps.title), findsOneWidget);

      // Stops all the way down, so every pinned scene is laid out part-way.
      final page =
          tester.state<ScrollableState>(find.byType(Scrollable).first).position;
      for (var y = 0.0; y < page.maxScrollExtent; y += 450) {
        page.jumpTo(y);
        await tester.pump(const Duration(milliseconds: 100));
      }
      page.jumpTo(page.maxScrollExtent);
      await tester.pump(const Duration(seconds: 2));
      expect(headline(ContactCopy.title), findsOneWidget);
      await closeSite(tester);
    });
  }

  for (final size in const [
    Size(844, 390),
    Size(1366, 650),
    Size(820, 1180),
    Size(834, 1194)
  ]) {
    testWidgets('screen ${size.width.toInt()} x ${size.height.toInt()}',
        (tester) async {
      await pumpSite(tester, size.width, height: size.height);
      final page =
          tester.state<ScrollableState>(find.byType(Scrollable).first).position;
      for (var y = 0.0; y < page.maxScrollExtent; y += 300) {
        page.jumpTo(y);
        await tester.pump(const Duration(milliseconds: 100));
      }
      await closeSite(tester);
    });
  }
}
