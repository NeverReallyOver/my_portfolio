import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:my_portfolio/widgets/common.dart';

/// Scroll-driven building blocks. All of them read the page's scroll position
/// at paint time, so nothing lags a frame behind the wheel.

/// Whether the page may pin and scrub scenes. Off for reduced motion and for
/// screens too short to hold a scene.
bool scenesOn(BuildContext context, {double minHeight = 560}) =>
    !MediaQuery.disableAnimationsOf(context) &&
    MediaQuery.sizeOf(context).height >= minHeight;

double? _topOf(BuildContext context) {
  final box = context.findRenderObject() as RenderBox?;
  if (box == null || !box.attached || !box.hasSize) return null;
  // Measure where things sit on the page, not where a receding card has
  // moved them to; otherwise a scene inside one would run backwards.
  _RenderRecede.measuring = true;
  try {
    return box.localToGlobal(Offset.zero).dy;
  } finally {
    _RenderRecede.measuring = false;
  }
}

/// Tells a scene to repaint when scrolling changes its picture, and stays quiet
/// while it is off screen or at rest. [value] sums up everything the picture
/// depends on.
class _SceneTicker extends ChangeNotifier {
  _SceneTicker(this.position, this.value);

  final ScrollPosition? position;
  final Object? Function() value;
  Object? _last;

  void _check() {
    final next = value();
    if (next == _last) return;
    _last = next;
    notifyListeners();
  }

  @override
  void addListener(VoidCallback listener) {
    if (!hasListeners) position?.addListener(_check);
    super.addListener(listener);
  }

  @override
  void removeListener(VoidCallback listener) {
    super.removeListener(listener);
    if (!hasListeners) position?.removeListener(_check);
  }
}

/// Holds its child still for [screens] extra viewport heights of scrolling,
/// and reports how far through that stretch the visitor is.
class PinnedScene extends StatefulWidget {
  const PinnedScene(
      {super.key,
      required this.screens,
      required this.builder,
      this.watchEntry = false});

  final double screens;

  /// Whether the scene also changes while it scrolls into view.
  final bool watchEntry;

  /// [progress] runs 0 to 1 while pinned; [enter] runs 0 to 1 as the scene
  /// scrolls into view before it pins, if [watchEntry] is set.
  final Widget Function(BuildContext context, double progress, double enter)
      builder;

  @override
  State<PinnedScene> createState() => PinnedSceneState();
}

class PinnedSceneState extends State<PinnedScene> {
  ScrollPosition? _position;
  double _progress = 0;
  double _enter = 0;

  double get _viewport => MediaQuery.sizeOf(context).height;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _position?.removeListener(_update);
    _position = Scrollable.maybeOf(context)?.position;
    _position?.addListener(_update);
    WidgetsBinding.instance.addPostFrameCallback((_) => _update());
  }

  @override
  void dispose() {
    _position?.removeListener(_update);
    super.dispose();
  }

  void _update() {
    if (!mounted) return;
    final top = _topOf(context);
    if (top == null) return;
    final progress = (-top / (_viewport * widget.screens)).clamp(0.0, 1.0);
    final enter =
        widget.watchEntry ? (1 - top / _viewport).clamp(0.0, 1.0) : 0.0;
    if (progress == _progress && enter == _enter) return;
    setState(() {
      _progress = progress;
      _enter = enter;
    });
  }

  /// Scrolls the page to [progress] within this scene.
  void scrollTo(double progress) {
    final top = _topOf(context);
    final position = _position;
    if (top == null || position == null) return;
    position.animateTo(
        position.pixels + top + progress * _viewport * widget.screens,
        duration: const Duration(milliseconds: 650),
        curve: Curves.easeInOutCubic);
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return SizedBox(
      height: size.height * (1 + widget.screens),
      width: double.infinity,
      child: Flow(
        delegate: _PinDelegate(_position, () => _topOf(context), size.height),
        children: [
          RepaintBoundary(child: widget.builder(context, _progress, _enter))
        ],
      ),
    );
  }
}

class _PinDelegate extends FlowDelegate {
  _PinDelegate(this.position, this.top, this.viewport)
      : super(repaint: _SceneTicker(position, () => max(0.0, -(top() ?? 0))));

  final ScrollPosition? position;
  final double? Function() top;
  final double viewport;

  @override
  BoxConstraints getConstraintsForChild(int i, BoxConstraints constraints) =>
      BoxConstraints.tight(Size(constraints.maxWidth, viewport));

  @override
  void paintChildren(FlowPaintingContext context) {
    final y = (-(top() ?? 0)).clamp(0.0, context.size.height - viewport);
    context.paintChild(0, transform: Matrix4.translationValues(0, y, 0));
  }

  @override
  bool shouldRepaint(_PinDelegate old) =>
      old.position != position || old.viewport != viewport;
}

/// Cards that stick near the top of the screen and pile up as you scroll.
class StackedCards extends StatefulWidget {
  const StackedCards(
      {super.key,
      required this.cardHeight,
      required this.children,
      this.gap = 28,
      this.stickAt = 104,
      this.peek = 20});

  final double cardHeight;
  final double gap;

  /// Distance from the top of the screen where the first card sticks.
  final double stickAt;

  /// How much of each covered card stays visible.
  final double peek;
  final List<Widget> children;

  @override
  State<StackedCards> createState() => _StackedCardsState();
}

class _StackedCardsState extends State<StackedCards> {
  @override
  Widget build(BuildContext context) {
    final n = widget.children.length;
    final fits = scenesOn(context) &&
        widget.cardHeight + widget.stickAt + widget.peek * n <
            MediaQuery.sizeOf(context).height;
    return SizedBox(
      height: widget.cardHeight * n + widget.gap * (n - 1),
      child: Flow(
        delegate: _StackDelegate(Scrollable.maybeOf(context)?.position,
            () => _topOf(context), widget, fits),
        children: [
          for (final card in widget.children) RepaintBoundary(child: card)
        ],
      ),
    );
  }
}

class _StackDelegate extends FlowDelegate {
  _StackDelegate(this.position, this.top, this.cards, this.stick)
      : super(
            repaint: _SceneTicker(
                position,
                () => !stick
                    ? null
                    : (-(top() ?? 0) + cards.stickAt).clamp(
                        0.0,
                        (cards.cardHeight + cards.gap) *
                            cards.children.length)));

  final ScrollPosition? position;
  final double? Function() top;
  final StackedCards cards;
  final bool stick;

  @override
  BoxConstraints getConstraintsForChild(int i, BoxConstraints constraints) =>
      BoxConstraints.tight(Size(constraints.maxWidth, cards.cardHeight));

  @override
  void paintChildren(FlowPaintingContext context) {
    final step = cards.cardHeight + cards.gap;
    final last = context.childCount - 1;
    final scrolled = -(top() ?? 0) + cards.stickAt;
    double yOf(int i) {
      final rest = i * step;
      if (!stick) return rest;
      final limit = last * step - (last - i) * cards.peek;
      return (scrolled + i * cards.peek).clamp(rest, limit);
    }

    for (var i = 0; i <= last; i++) {
      // A card shrinks slightly as the next one covers it.
      final covered = i == last
          ? 0.0
          : (1 - (yOf(i + 1) - yOf(i) - cards.peek) / (step - cards.peek))
              .clamp(0.0, 1.0);
      final scale = stick ? 1 - 0.045 * covered : 1.0;
      context.paintChild(i,
          transform: Matrix4.identity()
            ..translateByDouble(
                context.size.width * (1 - scale) / 2, yOf(i), 0, 1)
            ..scaleByDouble(scale, scale, 1, 1));
    }
  }

  @override
  bool shouldRepaint(_StackDelegate old) =>
      old.position != position || old.cards != cards || old.stick != stick;
}

/// Holds its child in place at the end of its scroll and lets it sink back,
/// like a card, while the next section slides up over it.
class Recede extends StatelessWidget {
  const Recede({super.key, required this.behind, required this.child});

  /// Seen around the edges as the child shrinks.
  final Color behind;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final position = Scrollable.maybeOf(context)?.position;
    if (!scenesOn(context) || position == null) return child;
    return _RecedeBox(position, MediaQuery.sizeOf(context).height, behind,
        child: child);
  }
}

class _RecedeBox extends SingleChildRenderObjectWidget {
  const _RecedeBox(this.position, this.viewport, this.behind, {super.child});

  final ScrollPosition position;
  final double viewport;
  final Color behind;

  @override
  _RenderRecede createRenderObject(BuildContext context) =>
      _RenderRecede(position, viewport, behind);

  @override
  void updateRenderObject(BuildContext context, _RenderRecede box) => box
    ..position = position
    ..viewport = viewport
    ..behind = behind
    ..markNeedsPaint();
}

class _RenderRecede extends RenderProxyBox {
  _RenderRecede(this._position, this.viewport, this.behind);

  static bool measuring = false;

  ScrollPosition _position;
  double viewport;
  Color behind;
  double _painted = 0;

  void _check() {
    if (hasSize && _past != _painted) markNeedsPaint();
  }

  set position(ScrollPosition value) {
    if (value == _position) return;
    if (attached) {
      _position.removeListener(_check);
      value.addListener(_check);
    }
    _position = value;
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _position.addListener(_check);
  }

  @override
  void detach() {
    _position.removeListener(_check);
    super.detach();
  }

  @override
  bool get isRepaintBoundary => true;

  /// How far past its own end the page has scrolled.
  double get _past =>
      (min(0.0, viewport - size.height) - localToGlobal(Offset.zero).dy)
          .clamp(0.0, _span);

  /// The part of the child on screen as it starts to recede.
  double get _span => min(size.height, viewport);

  Matrix4 _transform(double past) {
    final t = past / _span;
    final scale = 1 - 0.12 * t;
    // Shrinks around the middle of what is on screen.
    final centre = Offset(size.width / 2, size.height - _span / 2);
    return Matrix4.identity()
      ..translateByDouble(centre.dx, centre.dy + past * 0.94, 0, 1)
      ..scaleByDouble(scale, scale, 1, 1)
      ..translateByDouble(-centre.dx, -centre.dy, 0, 1);
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final past = _painted = _past;
    if (past == 0) {
      super.paint(context, offset);
      return;
    }
    if (past >= _span) return;
    context.canvas.drawRect(
        Rect.fromLTWH(offset.dx, offset.dy + size.height - _span, size.width,
            _span + past),
        Paint()..color = behind);
    final card = Rect.fromLTWH(0, size.height - _span, size.width, _span);
    final radius = Radius.circular(40 * (past / _span * 4).clamp(0.0, 1.0));
    context.pushTransform(
        needsCompositing,
        offset,
        _transform(past),
        (context, offset) => context.pushClipRRect(needsCompositing, offset,
            card, RRect.fromRectAndRadius(card, radius), super.paint));
  }

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) {
    if (measuring) return;
    final past = _past;
    if (past > 0) transform.multiply(_transform(past));
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    final past = _past;
    if (past == 0) return super.hitTestChildren(result, position: position);
    return result.addWithPaintTransform(
        transform: _transform(past),
        position: position,
        hitTest: (result, position) =>
            super.hitTestChildren(result, position: position));
  }
}

/// A section that arrives as a rounded card and grows to fill the page.
class ExpandingSection extends StatelessWidget {
  const ExpandingSection(
      {super.key, required this.behind, required this.child});

  /// Colour of the section above, seen around the card while it grows.
  final Color behind;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!scenesOn(context)) return child;
    return RepaintBoundary(
      child: ColoredBox(
        color: behind,
        child: Builder(
          builder: (inner) => ClipRRect(
            clipper: _GrowClip(Scrollable.maybeOf(context)?.position,
                () => _topOf(inner), MediaQuery.sizeOf(context)),
            child: RepaintBoundary(child: child),
          ),
        ),
      ),
    );
  }
}

class _GrowClip extends CustomClipper<RRect> {
  _GrowClip(this.position, this.top, this.viewport)
      : super(
            reclip:
                _SceneTicker(position, () => _entered(top(), viewport.height)));

  /// 0 as the section's top edge reaches the bottom of the screen, 1 once it
  /// has grown to full width.
  static double _entered(double? top, double height) =>
      ((1 - (top ?? 0) / height) / 0.8).clamp(0.0, 1.0);

  final ScrollPosition? position;
  final double? Function() top;
  final Size viewport;

  @override
  RRect getClip(Size size) {
    final t = Curves.easeOut.transform(_entered(top(), viewport.height));
    final inset = viewport.width * 0.09 * (1 - t);
    return RRect.fromRectAndCorners(
      Rect.fromLTRB(inset, 0, size.width - inset, size.height),
      topLeft: Radius.circular(64 * (1 - t)),
      topRight: Radius.circular(64 * (1 - t)),
    );
  }

  @override
  bool shouldReclip(_GrowClip old) =>
      old.position != position || old.viewport != viewport;
}

/// A headline whose words rise into place once, when it first appears.
class RevealText extends StatefulWidget {
  const RevealText(this.text,
      {super.key, required this.style, this.revealed = false});

  final String text;
  final TextStyle style;

  /// Starts with the words already in place.
  final bool revealed;

  @override
  State<RevealText> createState() => _RevealTextState();
}

class _RevealTextState extends State<RevealText>
    with SingleTickerProviderStateMixin {
  static const _wordMs = 800, _staggerMs = 70;

  late final _lines =
      widget.text.split('\n').map((line) => line.split(' ')).toList();
  late final _count = _lines.fold(0, (sum, line) => sum + line.length);
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
        vsync: this,
        value: widget.revealed ? 1 : 0,
        duration: Duration(milliseconds: _wordMs + _staggerMs * _count));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) {
      return Text(widget.text, style: widget.style);
    }
    final size = widget.style.fontSize!;
    final total = _controller.duration!.inMilliseconds;
    var index = 0;
    Widget word(String text) {
      final start = index++ * _staggerMs / total;
      final rise = CurvedAnimation(
          parent: _controller,
          curve: Interval(start, start + _wordMs / total, curve: kEaseOut));
      // Extra room inside the mask keeps descenders from being cut off.
      return ClipRect(
        child: Padding(
          padding: EdgeInsets.only(top: size * 0.06, bottom: size * 0.2),
          child: AnimatedBuilder(
            animation: rise,
            builder: (_, child) => FractionalTranslation(
                translation: Offset(0, 1.35 * (1 - rise.value)), child: child),
            child: Text(text, style: widget.style),
          ),
        ),
      );
    }

    return OnVisible(
      onVisible: _controller.forward,
      child: Semantics(
        label: widget.text.replaceAll('\n', ' '),
        excludeSemantics: true,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final line in _lines)
              Wrap(
                spacing: size * 0.25,
                runSpacing: -size * 0.24,
                children: [for (final w in line) word(w)],
              ),
          ],
        ),
      ),
    );
  }
}

/// Huge words that slide sideways as the page scrolls.
class DriftingWords extends StatelessWidget {
  const DriftingWords(this.words,
      {super.key, required this.style, this.reverse = false});

  final List<String> words;
  final TextStyle style;
  final bool reverse;

  @override
  Widget build(BuildContext context) {
    final line = [...words, ...words].join('   ');
    return SizedBox(
      height: style.fontSize! * 1.25,
      width: double.infinity,
      child: ClipRect(
        child: Builder(
          builder: (inner) => Flow(
            delegate: _DriftDelegate(
                scenesOn(context)
                    ? Scrollable.maybeOf(context)?.position
                    : null,
                () => _topOf(inner),
                MediaQuery.sizeOf(context).height,
                reverse),
            children: [
              RepaintBoundary(
                  child:
                      Text(line, softWrap: false, maxLines: 1, style: style)),
            ],
          ),
        ),
      ),
    );
  }
}

class _DriftDelegate extends FlowDelegate {
  _DriftDelegate(this.position, this.top, this.viewport, this.reverse)
      : super(
            repaint: _SceneTicker(
                position, () => (top() ?? 0).clamp(-viewport * 0.5, viewport)));

  final ScrollPosition? position;
  final double? Function() top;
  final double viewport;
  final bool reverse;

  @override
  BoxConstraints getConstraintsForChild(int i, BoxConstraints constraints) =>
      const BoxConstraints();

  @override
  void paintChildren(FlowPaintingContext context) {
    final t = position == null ? 0.5 : (top() ?? 0) / viewport;
    final room = context.getChildSize(0)!.width - context.size.width;
    final base = -room / 2;
    final shift = (t - 0.5) * viewport * 0.9 * (reverse ? -1 : 1);
    context.paintChild(0,
        transform: Matrix4.translationValues(
            (base + shift).clamp(-room.abs(), 0), 0, 0));
  }

  @override
  bool shouldRepaint(_DriftDelegate old) =>
      old.position != position || old.viewport != viewport;
}
