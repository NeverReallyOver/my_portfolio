import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:my_portfolio/data/portfolio_data.dart';
import 'package:my_portfolio/market_feed.dart';
import 'package:my_portfolio/theme.dart';
import 'package:my_portfolio/widgets/common.dart';
import 'package:my_portfolio/widgets/scroll_scenes.dart';
import 'package:my_portfolio/widgets/top_bar.dart';

/// The performance case study. Every stuttered frame is a dot; scrolling
/// applies the fixes, and blue spreads over the dark as they go.
class StutterSection extends StatelessWidget {
  const StutterSection({super.key});

  @override
  Widget build(BuildContext context) {
    final phone = isMobile(context);
    return Column(children: [
      if (scenesOn(context))
        Recede(
            behind: Palette.white,
            child: PinnedScene(
              screens: 1.8,
              // Holds on 1,378 for a moment, and on 59 at the end.
              builder: (context, progress, _) =>
                  _scene(context, ((progress - 0.1) / 0.72).clamp(0.0, 1.0)),
            ))
      else
        SizedBox(height: 760, child: _scene(context, 1)),
      Section(
        color: Palette.white,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const SectionTitle(Stutter.detailTitle, intro: Stutter.intro),
          SizedBox(height: phone ? 40 : 64),
          TwoUp(
            gap: 96,
            left: const _Measures(),
            right: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('What I changed', style: Fonts.title(phone ? 25 : 32)),
                const SizedBox(height: 14),
                for (final (i, fix) in Stutter.fixes.indexed)
                  Rise(
                    delay: i * 70,
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      decoration: BoxDecoration(
                          border: Border(
                              top: BorderSide(
                                  color: i == 0
                                      ? Colors.transparent
                                      : Palette.line))),
                      child: Text(fix,
                          style: Fonts.body(size: 18, color: Palette.ink)),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Text(Stutter.note, style: Fonts.label()),
          ),
        ]),
      ),
    ]);
  }

  Widget _scene(BuildContext context, double t) {
    final size = MediaQuery.sizeOf(context);
    final number = min(size.width * 0.27, size.height * 0.34);
    final gutter = max(gutterOf(context), (size.width - kMaxContentWidth) / 2);
    return Semantics(
      label: '${Stutter.title}. ${Stutter.legend}',
      excludeSemantics: true,
      child: CustomPaint(
        painter: _Calm(t),
        child: Padding(
          padding: EdgeInsets.fromLTRB(gutter, kTopBarHeight + 28, gutter, 36),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(wholeFormat.format(_DotField.remaining(t)),
                style: Fonts.display(number, color: Palette.white).copyWith(
                    height: 0.95,
                    fontFeatures: const [FontFeature.tabularFigures()])),
            SizedBox(height: number * 0.04),
            Text(Stutter.count,
                style: Fonts.title(size.width < 720 ? 23 : 36,
                    color: Palette.white)),
            const SizedBox(height: 8),
            Text(
                scenesOn(context)
                    ? '${Stutter.legend} ${Stutter.hint}'
                    : Stutter.legend,
                style: Fonts.body(
                    size: size.width < 720 ? 16 : 18, color: Palette.white)),
            const SizedBox(height: 28),
            Expanded(
              child: SizedBox(
                width: double.infinity,
                child: CustomPaint(painter: _DotField(t)),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

/// Ink ground with blue spreading over it from the bottom right corner.
class _Calm extends CustomPainter {
  _Calm(this.t);

  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, Paint()..color = Palette.ink);
    if (t == 0) return;
    canvas.drawCircle(
        size.bottomRight(Offset.zero),
        Offset(size.width, size.height).distance * Curves.easeIn.transform(t),
        Paint()..color = Palette.blue);
  }

  @override
  bool shouldRepaint(_Calm old) => old.t != t;
}

class _DotField extends CustomPainter {
  _DotField(this.t);

  /// 0 before the fixes, 1 after them.
  final double t;

  /// When each dot goes, 0 to 1. The last [Stutter.after] in the order stay.
  static final List<double?> _leaves = () {
    final order = List.generate(Stutter.before, (i) => i)..shuffle(Random(4));
    final out = List<double?>.filled(Stutter.before, null);
    const going = Stutter.before - Stutter.after;
    for (var i = 0; i < going; i++) {
      out[order[i]] = i / going;
    }
    return out;
  }();

  static const _steps = 8;
  static const _fade = 0.12;

  static double _gone(double? leave, double t) =>
      leave == null ? 0 : ((t - leave * (1 - _fade)) / _fade).clamp(0.0, 1.0);

  /// How many dots have not finished leaving.
  static int remaining(double t) =>
      _leaves.where((leave) => _gone(leave, t) < 1).length;

  @override
  void paint(Canvas canvas, Size size) {
    const count = Stutter.before;
    final columns = sqrt(count * size.width / size.height).ceil();
    final rows = (count / columns).ceil();
    final cell = min(size.width / columns, size.height / rows);
    final gapX = (size.width - cell) / (columns - 1);
    final gapY = (size.height - cell) / (rows - 1);
    final radius = cell * 0.36;

    // Dots at the same stage of leaving share one draw call.
    final buckets = List.generate(_steps + 1, (_) => <Offset>[]);
    final ghosts = <Offset>[];
    for (var i = 0; i < count; i++) {
      final at = Offset(
          cell / 2 + (i % columns) * gapX, cell / 2 + (i ~/ columns) * gapY);
      final leave = _leaves[i];
      final gone = _gone(leave, t);
      if (gone > 0) ghosts.add(at);
      final stage = ((1 - gone) * _steps).round();
      if (stage > 0) buckets[stage].add(at);
    }
    final paint = Paint()..strokeCap = StrokeCap.round;
    canvas.drawPoints(
        ui.PointMode.points,
        ghosts,
        paint
          ..color = Palette.white.withValues(alpha: 0.2)
          ..strokeWidth = radius * 0.8);
    paint.color =
        Color.lerp(Palette.coral, Palette.white, Curves.easeIn.transform(t))!;
    for (var s = 1; s <= _steps; s++) {
      if (buckets[s].isEmpty) continue;
      canvas.drawPoints(ui.PointMode.points, buckets[s],
          paint..strokeWidth = radius * 2 * s / _steps);
    }
  }

  @override
  bool shouldRepaint(_DotField old) => old.t != t;
}

/// Before and after, drawn to scale. The bars grow when they come into view.
class _Measures extends StatefulWidget {
  const _Measures();

  @override
  State<_Measures> createState() => _MeasuresState();
}

class _MeasuresState extends State<_Measures>
    with SingleTickerProviderStateMixin {
  late final AnimationController _grow;

  @override
  void initState() {
    super.initState();
    _grow = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1500));
  }

  @override
  void dispose() {
    _grow.dispose();
    super.dispose();
  }

  static double _value(String text) => double.parse(text.split(' ').first);

  @override
  Widget build(BuildContext context) {
    return OnVisible(
      onVisible: () => MediaQuery.disableAnimationsOf(context)
          ? _grow.value = 1
          : _grow.forward(),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        for (final (i, (label, before, after)) in Stutter.measures.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 30),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(label, style: Fonts.title(21)),
              const SizedBox(height: 10),
              _bar(i, 'Before', before, 1, false),
              const SizedBox(height: 8),
              _bar(i, 'After', after, _value(after) / _value(before), true),
            ]),
          ),
      ]),
    );
  }

  Widget _bar(int i, String when, String value, double share, bool after) {
    // The after bar starts once its before bar is mostly drawn.
    final start = i * 0.1 + (after ? 0.25 : 0);
    final length = Interval(start, min(1, start + 0.45), curve: kEaseOut);
    final text = after ? Palette.blue : Palette.muted;
    return Row(children: [
      SizedBox(
          width: 62,
          child: Text(when,
              style: Fonts.label(size: 15, color: text, weight: 560))),
      Expanded(
        child: AnimatedBuilder(
          animation: _grow,
          builder: (_, child) => FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: share * length.transform(_grow.value),
              child: child),
          child: Container(
            height: 18,
            decoration: BoxDecoration(
                color: after ? Palette.blue : Palette.iceDeep,
                borderRadius: BorderRadius.circular(6)),
          ),
        ),
      ),
      SizedBox(
        width: 84,
        child: Text(value,
            textAlign: TextAlign.right,
            style: Fonts.number(18,
                weight: after ? 680 : 480,
                color: after ? Palette.ink : Palette.muted)),
      ),
    ]);
  }
}
