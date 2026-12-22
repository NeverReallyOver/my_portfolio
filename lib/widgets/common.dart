import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:my_portfolio/theme.dart';
import 'package:my_portfolio/widgets/scroll_scenes.dart';
import 'package:url_launcher/url_launcher.dart';

const double kMaxContentWidth = 1240;

/// Exponential ease-out, used for every state change on the page.
const Curve kEaseOut = Cubic(0.16, 1, 0.3, 1);

enum ScreenSize { mobile, tablet, desktop }

ScreenSize screenSizeOf(BuildContext context) {
  final width = MediaQuery.sizeOf(context).width;
  if (width < 720) return ScreenSize.mobile;
  if (width < 1080) return ScreenSize.tablet;
  return ScreenSize.desktop;
}

bool isMobile(BuildContext context) =>
    screenSizeOf(context) == ScreenSize.mobile;

double gutterOf(BuildContext context) => switch (screenSizeOf(context)) {
      ScreenSize.mobile => 20,
      ScreenSize.tablet => 36,
      ScreenSize.desktop => 56,
    };

Duration motion(BuildContext context, int milliseconds) =>
    MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : Duration(milliseconds: milliseconds);

/// False once the Tab key is used, true again when a mouse or finger moves.
/// It starts true because, with screen reader support on, a browser click can
/// reach Flutter as a plain "tap" with no pointer event before it.
bool _pointing = true;

/// Focus outlines are for keyboard users; a click shouldn't leave one behind.
bool showsFocus(Set<WidgetState> states) =>
    !_pointing && states.contains(WidgetState.focused);

/// Wraps the app and notices which of the two the visitor is using.
class InputWatcher extends StatefulWidget {
  const InputWatcher({super.key, required this.child});

  final Widget child;

  @override
  State<InputWatcher> createState() => _InputWatcherState();
}

class _InputWatcherState extends State<InputWatcher> {
  SemanticsHandle? _semantics;

  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_onKey);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_onKey);
    _semantics?.dispose();
    super.dispose();
  }

  bool _onKey(KeyEvent event) {
    if (event.logicalKey == LogicalKeyboardKey.tab) {
      _pointing = false;
      // Someone moving by keyboard may also use a screen reader. Keeping its
      // hidden copy of the page in step costs too much to do for everyone.
      if (kIsWeb) _semantics ??= SemanticsBinding.instance.ensureSemantics();
    }
    return false;
  }

  @override
  Widget build(BuildContext context) => Listener(
        behavior: HitTestBehavior.translucent,
        onPointerDown: (_) => _pointing = true,
        onPointerHover: (_) => _pointing = true,
        child: widget.child,
      );
}

Future<void> openUrl(String url) async {
  await launchUrl(Uri.parse(url),
      webOnlyWindowName: url.startsWith('mailto:') || url.startsWith('tel:')
          ? '_self'
          : '_blank');
}

/// A full-bleed band of colour with content centred inside it.
class Section extends StatelessWidget {
  const Section({
    super.key,
    required this.color,
    required this.child,
    this.top,
    this.bottom,
  });

  final Color color;
  final Widget child;
  final double? top;
  final double? bottom;

  @override
  Widget build(BuildContext context) {
    final space = isMobile(context) ? 84.0 : 136.0;
    final gutter = gutterOf(context);
    return Container(
      width: double.infinity,
      color: color,
      alignment: Alignment.topCenter,
      padding:
          EdgeInsets.fromLTRB(gutter, top ?? space, gutter, bottom ?? space),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: kMaxContentWidth),
        child: SizedBox(width: double.infinity, child: child),
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.title,
      {super.key, this.intro, this.color = Palette.ink, this.introColor});

  final String title;
  final String? intro;
  final Color color;
  final Color? introColor;

  @override
  Widget build(BuildContext context) {
    final size = switch (screenSizeOf(context)) {
      ScreenSize.mobile => 38.0,
      ScreenSize.tablet => 56.0,
      ScreenSize.desktop => 76.0,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1080),
          child: Semantics(
              header: true,
              child:
                  RevealText(title, style: Fonts.display(size, color: color))),
        ),
        if (intro != null) ...[
          SizedBox(height: isMobile(context) ? 16 : 22),
          Rise(
            delay: 200,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Text(intro!,
                  style: Fonts.body(
                      size: isMobile(context) ? 17 : 20,
                      color: introColor ?? Palette.inkSoft)),
            ),
          ),
        ],
      ],
    );
  }
}

/// Two columns on wide screens, stacked below [breakpoint].
class TwoUp extends StatelessWidget {
  const TwoUp({
    super.key,
    required this.left,
    required this.right,
    this.leftFlex = 1,
    this.rightFlex = 1,
    this.gap = 72,
    this.stackGap = 44,
    this.breakpoint = 860,
    this.align = CrossAxisAlignment.start,
  });

  final Widget left;
  final Widget right;
  final int leftFlex;
  final int rightFlex;
  final double gap;
  final double stackGap;
  final double breakpoint;
  final CrossAxisAlignment align;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, c) {
      if (c.maxWidth < breakpoint) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [left, SizedBox(height: stackGap), right],
        );
      }
      return Row(
        crossAxisAlignment: align,
        children: [
          Expanded(flex: leftFlex, child: left),
          SizedBox(width: gap),
          Expanded(flex: rightFlex, child: right),
        ],
      );
    });
  }
}

enum ButtonTone { primary, white, ink, outlineOnDark, outlineOnLight }

class AppButton extends StatelessWidget {
  const AppButton(this.label,
      {super.key,
      required this.onTap,
      this.tone = ButtonTone.primary,
      this.compact = false});

  final String label;
  final VoidCallback? onTap;
  final ButtonTone tone;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final (background, hover, text, border) = switch (tone) {
      ButtonTone.primary => (
          Palette.blue,
          Palette.blueDeep,
          Palette.white,
          null
        ),
      ButtonTone.white => (Palette.white, Palette.ice, Palette.ink, null),
      ButtonTone.ink => (Palette.ink, Palette.inkRaised, Palette.white, null),
      ButtonTone.outlineOnDark => (
          Colors.transparent,
          Palette.white.withValues(alpha: 0.16),
          Palette.white,
          Palette.white.withValues(alpha: 0.6)
        ),
      ButtonTone.outlineOnLight => (
          Colors.transparent,
          Palette.line,
          Palette.ink,
          Palette.muted
        ),
    };
    final focus = tone == ButtonTone.outlineOnDark || tone == ButtonTone.ink
        ? Palette.blueOnInk
        : Palette.ink;
    return TextButton(
      onPressed: onTap,
      style: ButtonStyle(
        animationDuration: motion(context, 160),
        padding: WidgetStatePropertyAll(compact
            ? const EdgeInsets.symmetric(horizontal: 18, vertical: 14)
            : const EdgeInsets.symmetric(horizontal: 24, vertical: 20)),
        minimumSize: const WidgetStatePropertyAll(Size(48, 48)),
        shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
        side: WidgetStateProperty.resolveWith((s) => showsFocus(s)
            ? BorderSide(color: focus, width: 2.5)
            : border == null
                ? BorderSide.none
                : BorderSide(color: border, width: 1.2)),
        backgroundColor: WidgetStateProperty.resolveWith((s) =>
            s.contains(WidgetState.hovered) || s.contains(WidgetState.pressed)
                ? hover
                : background),
        overlayColor: const WidgetStatePropertyAll(Colors.transparent),
        foregroundColor: WidgetStatePropertyAll(text),
      ),
      child: Text(label,
          textAlign: TextAlign.center,
          style:
              Fonts.label(size: compact ? 15.5 : 17, color: text, weight: 620)),
    );
  }
}

/// Underlined text link.
class TextLink extends StatelessWidget {
  const TextLink(this.label,
      {super.key,
      required this.onTap,
      this.color = Palette.ink,
      this.size = 17});

  final String label;
  final VoidCallback onTap;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      link: true,
      child: TextButton(
        onPressed: onTap,
        style: ButtonStyle(
          padding:
              const WidgetStatePropertyAll(EdgeInsets.symmetric(vertical: 10)),
          minimumSize: const WidgetStatePropertyAll(Size(44, 44)),
          overlayColor: const WidgetStatePropertyAll(Colors.transparent),
          side: WidgetStateProperty.resolveWith((s) => showsFocus(s)
              ? BorderSide(color: color, width: 2)
              : BorderSide.none),
          shape: WidgetStatePropertyAll(
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(6))),
          textStyle: WidgetStateProperty.resolveWith(
              (s) => Fonts.label(size: size, weight: 600).copyWith(
                    decoration: TextDecoration.underline,
                    decorationThickness:
                        s.contains(WidgetState.hovered) ? 2.4 : 1.2,
                  )),
          foregroundColor: WidgetStatePropertyAll(color),
        ),
        child: Text(label),
      ),
    );
  }
}

/// A small set of exclusive choices, such as Before / After.
class Choice<T> extends StatelessWidget {
  const Choice({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
    this.dark = false,
    this.dense = false,
  });

  final Map<T, String> options;
  final T value;
  final ValueChanged<T> onChanged;
  final bool dark;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: dark ? Palette.ink : Palette.canvas,
        borderRadius: BorderRadius.circular(dense ? 10 : 14),
      ),
      child: Wrap(
        children: [
          for (final MapEntry(:key, value: label) in options.entries)
            _segment(context, key, label),
        ],
      ),
    );
  }

  Widget _segment(BuildContext context, T key, String label) {
    final selected = key == value;
    final fill = dark ? Palette.inkRaised : Palette.ink;
    final text = selected
        ? Palette.white
        : (dark ? Palette.onDarkSoft : Palette.inkSoft);
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? fill : Colors.transparent,
        borderRadius: BorderRadius.circular(dense ? 7 : 10),
        child: InkWell(
          onTap: () => onChanged(key),
          borderRadius: BorderRadius.circular(dense ? 7 : 10),
          child: Padding(
            padding: dense
                ? const EdgeInsets.symmetric(horizontal: 11, vertical: 7)
                : const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Text(label,
                style: Fonts.label(
                    size: dense ? 13 : 16, color: text, weight: 580)),
          ),
        ),
      ),
    );
  }
}

/// Calls [onVisible] once, after most of the child has scrolled into view,
/// or straight away if the visitor has jumped past it.
class OnVisible extends StatefulWidget {
  const OnVisible({super.key, required this.onVisible, required this.child});

  final VoidCallback onVisible;
  final Widget child;

  @override
  State<OnVisible> createState() => _OnVisibleState();
}

class _OnVisibleState extends State<OnVisible> {
  ScrollPosition? _position;
  bool _done = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _position?.removeListener(_check);
    _position = Scrollable.maybeOf(context)?.position;
    if (_done) return;
    _position?.addListener(_check);
    WidgetsBinding.instance.addPostFrameCallback((_) => _check());
  }

  @override
  void dispose() {
    _position?.removeListener(_check);
    super.dispose();
  }

  void _check() {
    if (_done || !mounted) return;
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return;
    final top = box.localToGlobal(Offset.zero).dy;
    final viewport = MediaQuery.sizeOf(context).height;
    if (top + box.size.height * 0.75 < viewport) {
      _done = true;
      _position?.removeListener(_check);
      widget.onVisible();
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Fades its child up into place once, when it first scrolls into view.
class Rise extends StatefulWidget {
  const Rise({super.key, required this.child, this.delay = 0});

  final Widget child;

  /// Milliseconds to wait, for staggering neighbours.
  final int delay;

  @override
  State<Rise> createState() => _RiseState();
}

class _RiseState extends State<Rise> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final CurvedAnimation _curve;

  @override
  void initState() {
    super.initState();
    final total = 800 + widget.delay;
    _controller = AnimationController(
        vsync: this, duration: Duration(milliseconds: total));
    _curve = CurvedAnimation(
        parent: _controller,
        curve: Interval(widget.delay / total, 1, curve: kEaseOut));
  }

  @override
  void dispose() {
    _curve.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return widget.child;
    return OnVisible(
      onVisible: _controller.forward,
      child: FadeTransition(
        opacity: _curve,
        alwaysIncludeSemantics: true,
        child: AnimatedBuilder(
          animation: _curve,
          builder: (_, child) => Transform.translate(
              offset: Offset(0, 36 * (1 - _curve.value)), child: child),
          child: widget.child,
        ),
      ),
    );
  }
}
