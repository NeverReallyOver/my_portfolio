import 'package:flutter/material.dart';
import 'package:my_portfolio/data/portfolio_data.dart';
import 'package:my_portfolio/theme.dart';
import 'package:my_portfolio/widgets/common.dart';

const double kTopBarHeight = 72;

class TopBar extends StatelessWidget {
  const TopBar({
    super.key,
    required this.overHero,
    required this.sections,
    required this.onNavigate,
    required this.onStartProject,
  });

  /// True while the hero is behind the bar, so it sits flat on the page.
  final bool overHero;
  final List<String> sections;
  final ValueChanged<String> onNavigate;
  final VoidCallback onStartProject;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 960;
    final phone = isMobile(context);
    const text = Palette.ink;
    final gutter = gutterOf(context);
    // Over the hero it is part of the page; after that it floats as a white bar.
    return Center(
      heightFactor: 1,
      child: AnimatedContainer(
        duration: motion(context, 420),
        curve: kEaseOut,
        height: kTopBarHeight - (overHero ? 0 : 8),
        constraints: const BoxConstraints(maxWidth: kMaxContentWidth + 40),
        margin: overHero
            ? EdgeInsets.symmetric(horizontal: gutter - 20)
            : EdgeInsets.fromLTRB(
                phone ? 10 : gutter - 20, 10, phone ? 10 : gutter - 20, 0),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: overHero ? Palette.white.withValues(alpha: 0) : Palette.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
                color: Palette.ink.withValues(alpha: overHero ? 0 : 0.16),
                blurRadius: 30,
                offset: const Offset(0, 10)),
          ],
        ),
        child: Row(
          children: [
            _NavItem(
              phone ? Profile.shortName : Profile.name,
              color: text,
              strong: true,
              onTap: () => onNavigate('top'),
            ),
            const Spacer(),
            if (wide)
              for (final s in sections)
                _NavItem(s, color: text, onTap: () => onNavigate(s)),
            if (!phone) ...[
              const SizedBox(width: 16),
              AppButton('Start a project',
                  compact: true, onTap: onStartProject),
            ],
            if (!wide) ...[
              const SizedBox(width: 4),
              PopupMenuButton<String>(
                tooltip: 'Open menu',
                color: Palette.white,
                offset: const Offset(0, 54),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
                onSelected: (s) =>
                    s == 'project' ? onStartProject() : onNavigate(s),
                itemBuilder: (_) => [
                  for (final s in sections) _menuItem(s, s),
                  if (phone) _menuItem('project', 'Start a project'),
                ],
                child: SizedBox(
                  height: 48,
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: Text('Menu',
                          style:
                              Fonts.label(size: 17, color: text, weight: 600)),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  PopupMenuItem<String> _menuItem(String value, String label) => PopupMenuItem(
        value: value,
        height: 52,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Text(label,
              style: Fonts.label(size: 17, color: Palette.ink, weight: 560)),
        ),
      );
}

class _NavItem extends StatelessWidget {
  const _NavItem(this.label,
      {required this.color, required this.onTap, this.strong = false});

  final String label;
  final Color color;
  final VoidCallback onTap;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onTap,
      style: ButtonStyle(
        minimumSize: const WidgetStatePropertyAll(Size(44, 48)),
        padding: WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: strong ? 4 : 14)),
        overlayColor: const WidgetStatePropertyAll(Colors.transparent),
        foregroundColor: WidgetStatePropertyAll(color),
        side: WidgetStateProperty.resolveWith((s) => showsFocus(s)
            ? BorderSide(color: color, width: 2)
            : BorderSide.none),
        shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
        textStyle: WidgetStateProperty.resolveWith((s) =>
            (strong ? Fonts.title(18) : Fonts.label(size: 16.5, weight: 540))
                .copyWith(
                    decoration: !strong && s.contains(WidgetState.hovered)
                        ? TextDecoration.underline
                        : TextDecoration.none)),
      ),
      child: Text(label),
    );
  }
}
