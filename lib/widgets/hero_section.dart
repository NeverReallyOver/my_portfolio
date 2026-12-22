import 'dart:math';

import 'package:flutter/material.dart';
import 'package:my_portfolio/data/portfolio_data.dart';
import 'package:my_portfolio/theme.dart';
import 'package:my_portfolio/widgets/app_phone.dart';
import 'package:my_portfolio/widgets/common.dart';
import 'package:my_portfolio/widgets/scroll_scenes.dart';
import 'package:my_portfolio/widgets/top_bar.dart';

/// The headline beside three of my apps, on phones that rise into a fan.
class HeroSection extends StatefulWidget {
  const HeroSection(
      {super.key, required this.onSeeWork, required this.onSeeApp});

  final VoidCallback onSeeWork;
  final ValueChanged<AppScreen> onSeeApp;

  @override
  State<HeroSection> createState() => _HeroSectionState();
}

class _HeroSectionState extends State<HeroSection>
    with SingleTickerProviderStateMixin {
  late final AnimationController _opening;
  late final CurvedAnimation _copy;

  /// Where the pointer is, from -1 to 1 on each axis. The phones lean to it.
  final _pointer = ValueNotifier(Offset.zero);

  @override
  void initState() {
    super.initState();
    _opening = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1900));
    _copy = CurvedAnimation(
        parent: _opening, curve: const Interval(0.3, 0.75, curve: kEaseOut));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _opening.value = 1;
    } else if (_opening.isDismissed) {
      _opening.forward();
    }
  }

  @override
  void dispose() {
    _copy.dispose();
    _opening.dispose();
    _pointer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final screen = screenSizeOf(context);
    final gutter = gutterOf(context);
    if (screen != ScreenSize.desktop) return _stacked(size, gutter);

    final height = size.height.clamp(640.0, 1500.0);
    // The words stop short of the first phone, which starts at 53%.
    final margin = max(gutter, (size.width - kMaxContentWidth) / 2);
    final room = size.width * 0.53 - margin - 24;
    final headline = min(size.width * 0.064, height * 0.115).clamp(56.0, 108.0);
    return MouseRegion(
      onHover: (e) {
        if (MediaQuery.disableAnimationsOf(context)) return;
        _pointer.value = Offset(e.localPosition.dx / size.width * 2 - 1,
            e.localPosition.dy / height * 2 - 1);
      },
      child: Container(
        color: Palette.white,
        height: height,
        child: Stack(clipBehavior: Clip.hardEdge, children: [
          Positioned(
            left: size.width * 0.545,
            right: 0,
            top: height * 0.2,
            bottom: 0,
            child:
                _panel(const BorderRadius.only(topLeft: Radius.circular(56))),
          ),
          Positioned(
            left: size.width * 0.52,
            right: size.width >= 1500 ? size.width * 0.03 : 0,
            top: kTopBarHeight + 24,
            bottom: 0,
            child: _phones(),
          ),
          Positioned.fill(
            child: Center(
              child: Padding(
                padding: EdgeInsets.fromLTRB(gutter, kTopBarHeight, gutter, 0),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: kMaxContentWidth),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: SizedBox(width: room, child: _words(headline)),
                  ),
                ),
              ),
            ),
          ),
        ]),
      ),
    );
  }

  Widget _stacked(Size size, double gutter) {
    final phone = size.width < 720;
    final stage = phone ? 400.0 : 620.0;
    return ColoredBox(
      color: Palette.white,
      child: Column(children: [
        Padding(
          padding: EdgeInsets.fromLTRB(
              gutter, kTopBarHeight + (phone ? 32 : 56), gutter, 36),
          child: SizedBox(
              width: double.infinity,
              child: _words(phone
                  ? (size.width * 0.112).clamp(34.0, 60.0)
                  : size.width * 0.09)),
        ),
        SizedBox(
          height: stage,
          child: Stack(clipBehavior: Clip.hardEdge, children: [
            Positioned.fill(
              top: phone ? 72 : 110,
              child: _panel(
                  BorderRadius.vertical(top: Radius.circular(phone ? 32 : 48))),
            ),
            Positioned.fill(child: _phones()),
          ]),
        ),
      ]),
    );
  }

  Widget _panel(BorderRadius radius) => AnimatedBuilder(
        animation: _opening,
        builder: (_, child) => FractionalTranslation(
            translation: Offset(
                0,
                1 -
                    const Interval(0, 0.5, curve: kEaseOut)
                        .transform(_opening.value)),
            child: child),
        child: DecoratedBox(
          decoration: BoxDecoration(color: Palette.blue, borderRadius: radius),
        ),
      );

  Widget _words(double headline) {
    final phone = isMobile(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: RevealText(HeroCopy.headline, style: Fonts.display(headline)),
        ),
        SizedBox(height: phone ? 12 : 18),
        _settle(ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500),
          child: Text(HeroCopy.intro, style: Fonts.body(size: phone ? 17 : 20)),
        )),
        SizedBox(height: phone ? 24 : 32),
        _settle(Wrap(spacing: 12, runSpacing: 12, children: [
          AppButton('See my work', onTap: widget.onSeeWork),
          AppButton('Download résumé',
              tone: ButtonTone.outlineOnLight,
              onTap: () => openUrl(Profile.resumePath)),
        ])),
      ],
    );
  }

  /// Drawn at one size and fitted to the width; the bottom may run off the
  /// hero.
  Widget _phones() {
    const canvas = Size(760, 700);
    return LayoutBuilder(builder: (context, c) {
      // Fits the width, but never shows less than two thirds of a phone.
      final scale =
          min(c.maxWidth / canvas.width, c.maxHeight / (canvas.height * 0.66));
      return OverflowBox(
        alignment: Alignment.topCenter,
        maxWidth: canvas.width * scale,
        minWidth: canvas.width * scale,
        maxHeight: canvas.height * scale,
        minHeight: canvas.height * scale,
        child: Transform.translate(
          // Sits low when there is height to spare.
          offset:
              Offset(0, max(0, (c.maxHeight - canvas.height * scale) * 0.6)),
          child: FittedBox(
            child: SizedBox.fromSize(
              size: canvas,
              child: Stack(clipBehavior: Clip.none, children: [
                _phone(AppScreen.calls, 26, 104, -0.13, 0.84, 0.35, 1, scale),
                _phone(AppScreen.drones, 398, 104, 0.13, 0.84, 0.35, 2, scale),
                _phone(AppScreen.helpdesk, 212, 14, 0, 1, 1, 0, scale),
              ]),
            ),
          ),
        ),
      );
    });
  }

  Widget _phone(AppScreen screen, double left, double top, double angle,
      double scale, double depth, int order, double drawnAt) {
    final rise = Interval(0.12 + order * 0.1, 0.72 + order * 0.1,
        curve: const Cubic(0.16, 1, 0.3, 1));
    return Positioned(
      left: left,
      top: top,
      child: ValueListenableBuilder<Offset>(
        valueListenable: _pointer,
        builder: (_, pointer, child) => TweenAnimationBuilder<Offset>(
          tween: Tween(end: pointer),
          duration: const Duration(milliseconds: 700),
          curve: Curves.easeOutCubic,
          builder: (_, lean, child) => Transform.translate(
              offset: lean * (depth * -16),
              child: Transform(
                alignment: Alignment.center,
                transform: Matrix4.identity()
                  ..setEntry(3, 2, 0.0008)
                  ..rotateY(lean.dx * 0.09)
                  ..rotateX(-lean.dy * 0.06),
                child: child,
              )),
          child: child,
        ),
        child: AnimatedBuilder(
          animation: _opening,
          builder: (_, child) {
            final t = rise.transform(_opening.value);
            return Transform.translate(
              offset: Offset(0, 760 * (1 - t)),
              child: Transform.rotate(
                  angle: angle * t,
                  child: Transform.scale(scale: scale, child: child)),
            );
          },
          child: Semantics(
            button: true,
            label: 'See the app: ${Apps.all[screen.index].$1}',
            excludeSemantics: true,
            onTap: () => widget.onSeeApp(screen),
            child: MouseRegion(
              cursor: SystemMouseCursors.click,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => widget.onSeeApp(screen),
                child: ExcludeFocus(
                  child: IgnorePointer(
                    child: _PhonePicture(screen, drawnAt),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _settle(Widget child) => FadeTransition(
        opacity: _copy,
        child: SlideTransition(
          position: Tween(begin: const Offset(0, 0.25), end: Offset.zero)
              .animate(_copy),
          child: child,
        ),
      );
}

/// A phone and its shadow, drawn once and then moved as a single picture.
/// Redrawing three tilted screens of text on every frame is too much for
/// machines without a good graphics card.
class _PhonePicture extends StatefulWidget {
  const _PhonePicture(this.screen, this.scale);

  final AppScreen screen;

  /// How large the hero draws the phone, so the picture is sharp at that size.
  final double scale;

  @override
  State<_PhonePicture> createState() => _PhonePictureState();
}

class _PhonePictureState extends State<_PhonePicture> {
  static const _shadowRoom = 100.0;
  final _snapshot = SnapshotController(allowSnapshotting: true);

  @override
  void dispose() {
    _snapshot.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    // Drawn a little larger than shown, in steps, so tilting stays crisp and
    // resizing the window doesn't redraw it at every pixel.
    final detail = (media.devicePixelRatio * widget.scale * 1.3 * 4).ceil() / 4;
    return SizedBox.fromSize(
      size: AppPhone.size,
      child: OverflowBox(
        maxWidth: AppPhone.size.width + _shadowRoom * 2,
        maxHeight: AppPhone.size.height + _shadowRoom * 2,
        child: MediaQuery(
          data: media.copyWith(devicePixelRatio: detail.clamp(1.0, 3.0)),
          child: SnapshotWidget(
            controller: _snapshot,
            child: Padding(
              padding: const EdgeInsets.all(_shadowRoom),
              child: AppPhone(widget.screen),
            ),
          ),
        ),
      ),
    );
  }
}
