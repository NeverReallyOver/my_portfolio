import 'package:flutter/material.dart';
import 'package:my_portfolio/data/portfolio_data.dart';
import 'package:my_portfolio/theme.dart';
import 'package:my_portfolio/widgets/common.dart';
import 'package:my_portfolio/widgets/scroll_scenes.dart';

/// One full-screen sentence that lights up word by word as you scroll.
class StatementSection extends StatelessWidget {
  const StatementSection({super.key});

  @override
  Widget build(BuildContext context) {
    if (!scenesOn(context)) {
      return Section(color: Palette.ink, child: _text(context, 1));
    }
    return ColoredBox(
      color: Palette.ink,
      child: PinnedScene(
        screens: 1.3,
        watchEntry: true,
        builder: (context, progress, enter) => Padding(
          padding:
              EdgeInsets.symmetric(horizontal: gutterOf(context), vertical: 80),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: kMaxContentWidth),
              // Starts lighting on the way in and finishes before it unpins.
              child: _text(context, (enter - 0.55) * 0.5 + progress * 0.95),
            ),
          ),
        ),
      ),
    );
  }

  Widget _text(BuildContext context, double lit) {
    final width = MediaQuery.sizeOf(context).width;
    final size = (width * 0.058).clamp(33.0, 76.0);
    final words = [
      for (final (text, strong) in Statement.parts)
        for (final word in text.split(' ')) (word, strong)
    ];
    return Text.rich(
      TextSpan(children: [
        for (final (i, (word, strong)) in words.indexed)
          TextSpan(
            text: i == words.length - 1 ? word : '$word ',
            style: TextStyle(
              color: Color.lerp(
                const Color(0xFF2A2F47),
                strong ? Palette.blueOnInk : Palette.white,
                (lit * (words.length + 5) - i).clamp(0.0, 5.0) / 5,
              ),
            ),
          ),
      ]),
      style: Fonts.display(size, color: Palette.white).copyWith(height: 1.16),
    );
  }
}
