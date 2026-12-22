import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support.dart';

void main() {
  setUpAll(loadSiteFont);

  testWidgets('project form validates before sending', (tester) async {
    await pumpSite(tester, 1440);
    await tester.tap(find.text('Start a project').last);
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('What are you building?'), findsOneWidget);

    final send = find.text('Send message');
    await reveal(tester, send);
    await tester.tap(send);
    await tester.pump();
    expect(find.text('Please add your name'), findsOneWidget);
    expect(find.text('Please add your email'), findsOneWidget);
    expect(find.text('Please add a little more detail'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(1), 'not-an-email');
    await reveal(tester, send);
    await tester.tap(send);
    await tester.pump();
    expect(find.text('That email doesn’t look right'), findsOneWidget);
    await closeSite(tester);
  });

  testWidgets('a service opens the form with that need selected',
      (tester) async {
    await pumpSite(tester, 375);
    final ask = find.text('Ask about this').last;
    await reveal(tester, ask);
    await tester.tap(ask);
    await tester.pump(const Duration(milliseconds: 500));
    final chip = tester
        .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'Speed up an app'));
    expect(chip.selected, isTrue);
    await closeSite(tester);
  });
}
