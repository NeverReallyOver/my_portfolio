import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_portfolio/widgets/app_phone.dart';
import 'package:my_portfolio/widgets/apps_section.dart';

import 'support.dart';

/// Finds [text] on the big phone, not on the ones in the hero.
Finder onPhone(String text) => find.descendant(
    of: find.descendant(
        of: find.byType(AppsSection), matching: find.byType(AppPhone)),
    matching: find.text(text));

Future<void> open(WidgetTester tester, String app) async {
  final button = find
      .descendant(of: find.byType(AppsSection), matching: find.text(app))
      .last;
  await reveal(tester, button);
  await tester.tap(button);
  await settle(tester);
}

void main() {
  setUpAll(loadSiteFont);

  for (final width in [375.0, 1440.0]) {
    testWidgets('every app fits the phone at ${width.toInt()} px',
        (tester) async {
      await pumpSite(tester, width);
      for (final (app, sign) in [
        ('Call tracker', 'recordings matched'),
        ('Drone booking', 'Book visit'),
        ('Mynt', 'HDFCBANK'),
        ('Helpdesk', 'Refund not received'),
      ]) {
        await open(tester, app);
        expect(onPhone(sign), findsOneWidget, reason: app);
      }
      await closeSite(tester);
    });
  }

  testWidgets('the helpdesk filters to tickets due today', (tester) async {
    await pumpSite(tester, 1440);
    await open(tester, 'Call tracker');
    await open(tester, 'Helpdesk');
    expect(onPhone('Nominee update pending'), findsOneWidget);
    await tester.tap(onPhone('Due today'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(onPhone('Nominee update pending'), findsNothing);
    expect(onPhone('Refund not received'), findsOneWidget);
    await closeSite(tester);
  });

  testWidgets('a drone visit can be booked and changed', (tester) async {
    await pumpSite(tester, 1440);
    await open(tester, 'Drone booking');
    await tester.tap(onPhone('Thu'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(onPhone('Book visit'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(onPhone('Booked for Thu 8'), findsOneWidget);
    await tester.tap(onPhone('Land survey'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(onPhone('Book visit'), findsOneWidget);
    await closeSite(tester);
  });

  testWidgets('a phone in the hero opens that app further down',
      (tester) async {
    await pumpSite(tester, 1440);
    await settle(tester);
    await tester.tapAt(
        tester.getTopLeft(find.byType(AppPhone).first) + const Offset(60, 200));
    await settle(tester);
    expect(onPhone('recordings matched'), findsOneWidget);
    await closeSite(tester);
  });

  testWidgets('prices hold still when motion is reduced', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await pumpSite(tester, 1440);
    await open(tester, 'Mynt');
    List<String?> texts() =>
        tester.widgetList<Text>(find.byType(Text)).map((t) => t.data).toList();
    final before = texts();
    await tester.pump(const Duration(seconds: 2));
    expect(texts(), before);
    await closeSite(tester);
  });

  testWidgets('clicking a link leaves no focus outline', (tester) async {
    await pumpSite(tester, 1440);
    final link = find.widgetWithText(TextButton, 'Work').first;
    await tester.tap(link);
    await settle(tester);
    final style = tester.widget<TextButton>(link).style!;
    expect(style.side!.resolve({WidgetState.focused}), BorderSide.none);
    await closeSite(tester);
  });
}
