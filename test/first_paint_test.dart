import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:my_portfolio/data/portfolio_data.dart';

void main() {
  test('the page shown while loading says what the app says', () {
    final page = File('web/index.html').readAsStringSync();
    for (final text in [
      HeroCopy.headline,
      HeroCopy.intro,
      Profile.name,
      Profile.shortName,
      Profile.resumePath,
    ]) {
      expect(page, contains(text));
    }
  });
}
