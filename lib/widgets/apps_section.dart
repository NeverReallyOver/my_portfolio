import 'dart:math';

import 'package:flutter/material.dart';
import 'package:my_portfolio/data/portfolio_data.dart';
import 'package:my_portfolio/theme.dart';
import 'package:my_portfolio/widgets/common.dart';
import 'package:my_portfolio/widgets/app_phone.dart';
import 'package:my_portfolio/widgets/scroll_scenes.dart';
import 'package:my_portfolio/widgets/top_bar.dart';

class AppsSection extends StatefulWidget {
  const AppsSection({super.key});

  @override
  State<AppsSection> createState() => AppsSectionState();
}

class AppsSectionState extends State<AppsSection>
    with SingleTickerProviderStateMixin {
  AppScreen _screen = AppScreen.helpdesk;

  static final _features = {
    for (final (i, app) in Apps.all.indexed) AppScreen.values[i]: app
  };

  /// The page colour behind each screen while the phone is pinned.
  static const _grounds = [
    Palette.canvas,
    Palette.ice,
    Palette.iceDeep,
    Palette.blue,
  ];

  /// The giant word that passes behind the phone with each screen.
  static const _words = ['Support', 'Calls', 'Drones', 'Mynt'];

  final _scene = GlobalKey<PinnedSceneState>();
  final _phoneKey = GlobalKey();
  late final AnimationController _turn;

  @override
  void initState() {
    super.initState();
    _turn = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 700), value: 1);
  }

  @override
  void dispose() {
    _turn.dispose();
    super.dispose();
  }

  /// Brings one app up, from anywhere on the page.
  void show(AppScreen screen) {
    final phone = _phoneKey.currentContext;
    if (_scene.currentState == null && phone != null) {
      Scrollable.ensureVisible(phone,
          alignment: 0.4,
          duration: motion(context, 700),
          curve: Curves.easeInOutCubic);
    }
    _select(screen);
  }

  /// Shows a screen; when the phone is pinned, moves the page to match.
  void _select(AppScreen screen) {
    final scene = _scene.currentState;
    if (scene == null) {
      setState(() => _screen = screen);
    } else {
      scene.scrollTo((screen.index + 0.5) / _features.length);
    }
  }

  void _follow(double progress) {
    final count = _features.length;
    final next =
        AppScreen.values[(progress * count).floor().clamp(0, count - 1)];
    if (next == _screen) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || next == _screen) return;
      setState(() => _screen = next);
      _turn.forward(from: 0);
    });
  }

  @override
  Widget build(BuildContext context) {
    final phone = isMobile(context);
    final pinned = !phone && scenesOn(context, minHeight: 640);
    final note = Text(Apps.note, style: Fonts.label());
    // One ground behind the whole section, so no seam shows between parts.
    return ColoredBox(
        color: Palette.canvas,
        child: Column(children: [
          Section(
            color: Palette.canvas,
            bottom: pinned ? 24 : (phone ? 40 : 64),
            child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SectionTitle(Apps.title, intro: Apps.intro),
                ]),
          ),
          if (pinned)
            PinnedScene(
              key: _scene,
              screens: 3.4,
              builder: (context, progress, _) {
                _follow(progress);
                return _pinned(context, progress);
              },
            )
          else
            Section(
              color: Palette.canvas,
              top: 0,
              bottom: 0,
              child: TwoUp(
                leftFlex: 7,
                rightFlex: 5,
                gap: 56,
                stackGap: 32,
                breakpoint: 680,
                left: _featureList(phone),
                right: SizedBox(
                  width: double.infinity,
                  child: Column(children: [
                    FittedBox(
                        key: _phoneKey, fit: BoxFit.scaleDown, child: _phone()),
                    const SizedBox(height: 22),
                    note,
                  ]),
                ),
              ),
            ),
        ]));
  }

  Widget _pinned(BuildContext context, double progress) {
    final size = MediaQuery.sizeOf(context);
    final at = progress * _grounds.length;
    final i = at.floor().clamp(0, _grounds.length - 1);
    // Each screen keeps its colour, then changes just before the next one.
    final change = i == _grounds.length - 1
        ? 0.0
        : ((at - i - 0.84) / 0.16).clamp(0.0, 1.0);
    final onBlue = i == _grounds.length - 1 ? 1.0 : (i == 2 ? change : 0.0);
    final ground = Color.lerp(_grounds[i], _grounds[min(i + 1, 3)], change)!;
    final ink = Color.lerp(Palette.ink, Palette.white, onBlue)!;
    final wide = size.width >= 1080;
    return ColoredBox(
      color: ground,
      child: Stack(children: [
        if (wide)
          for (final (n, word) in _words.indexed)
            _giantWord(size, word, at - n),
        Positioned.fill(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
                gutterOf(context), kTopBarHeight + 32, gutterOf(context), 40),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: kMaxContentWidth),
                child: wide
                    ? _stage(context, at - i, ink)
                    : _sideBySide(context, ink),
              ),
            ),
          ),
        ),
      ]),
    );
  }

  /// [at] is 0 as this word's screen begins and 1 as it ends.
  Widget _giantWord(Size size, String word, double at) {
    if (at <= 0 || (at >= 1 && word != _words.last)) return const SizedBox();
    // Slides in from the right, drifts while its screen is up, leaves left
    // before the next word starts.
    final drift = (0.5 - at) * 0.2;
    final enter = 1 - Curves.easeOutCubic.transform((at / 0.26).clamp(0, 1));
    final leave = word == _words.last
        ? 0.0
        : Curves.easeInCubic.transform(((at - 0.76) / 0.24).clamp(0, 1));
    return Positioned(
      left: 0,
      right: 0,
      bottom: size.height * 0.02,
      child: ExcludeSemantics(
        child: Transform.translate(
          offset: Offset(size.width * (drift + enter * 1.3 - leave * 1.3), 0),
          child: Center(
            child: Text(word,
                softWrap: false,
                style: Fonts.display(min(size.width * 0.27, size.height * 0.46),
                    color: Palette.white
                        .withValues(alpha: word == _words.last ? 0.16 : 0.8))),
          ),
        ),
      ),
    );
  }

  /// Phone in the middle, the story on its left and the four screens on its
  /// right.
  Widget _stage(BuildContext context, double local, Color ink) {
    final (title, body, stack) = _features[_screen]!;
    return Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Expanded(
        child: Padding(
          padding: const EdgeInsets.only(top: 48, right: 40),
          child: AnimatedSwitcher(
            duration: motion(context, 500),
            switchInCurve: kEaseOut,
            switchOutCurve: const Threshold(0.7),
            layoutBuilder: (current, previous) =>
                Stack(children: [...previous, if (current != null) current]),
            transitionBuilder: (child, animation) => FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: Tween(begin: const Offset(0, 0.12), end: Offset.zero)
                    .animate(animation),
                child: child,
              ),
            ),
            child: Column(
              key: ValueKey(_screen),
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Fonts.display(60, color: ink)),
                const SizedBox(height: 18),
                Text(body, style: Fonts.body(size: 19, color: ink)),
                const SizedBox(height: 14),
                Text(stack, style: Fonts.label(size: 15.5, color: ink)),
              ],
            ),
          ),
        ),
      ),
      Center(child: _turningPhone()),
      Expanded(
        child: Padding(
          padding: const EdgeInsets.only(top: 52, left: 72),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            for (final MapEntry(:key, value: f) in _features.entries)
              _indexItem(
                  key,
                  f.$1,
                  ink,
                  key.index < _screen.index
                      ? 1
                      : key == _screen
                          ? local
                          : 0),
            const Spacer(),
            Text(Apps.note, style: Fonts.label(size: 15, color: ink)),
          ]),
        ),
      ),
    ]);
  }

  Widget _indexItem(AppScreen key, String label, Color ink, double filled) {
    final selected = key == _screen;
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        onTap: () => _select(key),
        borderRadius: BorderRadius.circular(8),
        overlayColor: const WidgetStatePropertyAll(Colors.transparent),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(label,
                style: Fonts.title(22,
                    color: ink.withValues(alpha: selected ? 1 : 0.72))),
            const SizedBox(height: 10),
            // Fills as you scroll through this screen.
            Stack(children: [
              Container(height: 3, color: ink.withValues(alpha: 0.16)),
              FractionallySizedBox(
                  widthFactor: filled.clamp(0.0, 1.0),
                  child: Container(height: 3, color: ink)),
            ]),
          ]),
        ),
      ),
    );
  }

  Widget _sideBySide(BuildContext context, Color ink) {
    final width =
        (MediaQuery.sizeOf(context).width - gutterOf(context) * 2 - 56) *
            7 /
            12;
    return Row(children: [
      Expanded(
        flex: 7,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: SizedBox(
            width: width,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _featureList(false, ink),
                const SizedBox(height: 14),
                Padding(
                  padding: const EdgeInsets.only(left: 24),
                  child: Text(Apps.note, style: Fonts.label(color: ink)),
                ),
              ],
            ),
          ),
        ),
      ),
      const SizedBox(width: 56),
      Expanded(flex: 5, child: Center(child: _turningPhone())),
    ]);
  }

  Widget _turningPhone() => FittedBox(
        fit: BoxFit.contain,
        child: AnimatedBuilder(
          animation: _turn,
          builder: (_, child) {
            // Leans into each change of screen, then settles.
            final lean = sin(pi * kEaseOut.transform(_turn.value)) * 0.42;
            return Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.0011)
                ..rotateY(lean)
                ..rotateZ(lean * 0.08),
              child: child,
            );
          },
          child: _phone(),
        ),
      );

  AppPhone? _demo;

  /// The same widget until the app changes, so scrolling never rebuilds it.
  Widget _phone() {
    if (_demo?.screen != _screen) _demo = AppPhone(_screen);
    return RepaintBoundary(child: _demo);
  }

  Widget _featureList(bool phone, [Color ink = Palette.ink]) {
    if (phone) {
      return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final MapEntry(:key, value: f) in _features.entries)
            _chip(key, f.$1),
        ]),
        const SizedBox(height: 18),
        // Fixed height, so switching screens doesn't move the phone.
        SizedBox(
            height: 190,
            child: Text(_features[_screen]!.$2, style: Fonts.body())),
      ]);
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      for (final MapEntry(:key, value: f) in _features.entries)
        Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: Semantics(
            button: true,
            selected: key == _screen,
            child: Material(
              color: key == _screen ? Palette.white : Colors.transparent,
              borderRadius: BorderRadius.circular(18),
              child: InkWell(
                borderRadius: BorderRadius.circular(18),
                hoverColor: key == _screen
                    ? Palette.white
                    : Palette.white.withValues(alpha: 0.4),
                onTap: () => _select(key),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                          width: double.infinity,
                          child: Text(f.$1,
                              style: Fonts.title(34,
                                  color: key == _screen ? Palette.ink : ink))),
                      _story(f.$2, key == _screen),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
    ]);
  }

  Widget _story(String text, bool open) {
    final story = open
        ? Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(text, style: Fonts.body(size: 18, color: Palette.ink)),
          )
        : const SizedBox(width: double.infinity);
    // AnimatedSize can't run with no duration, so reduced motion skips it.
    if (MediaQuery.disableAnimationsOf(context)) return story;
    return AnimatedSize(
      duration: const Duration(milliseconds: 300),
      curve: kEaseOut,
      alignment: Alignment.topLeft,
      child: story,
    );
  }

  Widget _chip(AppScreen key, String label) {
    final selected = key == _screen;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? Palette.ink : Palette.white,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => _select(key),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
            child: Text(label,
                style: Fonts.label(
                    size: 16,
                    color: selected ? Palette.white : Palette.ink,
                    weight: 580)),
          ),
        ),
      ),
    );
  }
}
