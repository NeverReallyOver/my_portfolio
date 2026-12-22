import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:my_portfolio/home_screen.dart';
import 'package:my_portfolio/reduced_motion.dart';
import 'package:my_portfolio/theme.dart';
import 'package:my_portfolio/widgets/common.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Flutter Web hides the page from screen readers until asked. Ask now.
  if (kIsWeb) SemanticsBinding.instance.ensureSemantics();
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks([Fonts.family],
        await rootBundle.loadString('assets/fonts/AnekLatin-OFL.txt'));
  });
  runApp(const PortfolioApp());
}

class PortfolioApp extends StatelessWidget {
  const PortfolioApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Janakiraman Velayutham, Flutter Developer',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      builder: (context, child) {
        final media = MediaQuery.of(context);
        return MediaQuery(
          data: media.copyWith(
              disableAnimations:
                  media.disableAnimations || prefersReducedMotion()),
          child: InputWatcher(child: child!),
        );
      },
      home: const HomeScreen(),
    );
  }
}
