import 'package:flutter/material.dart';
import 'package:my_portfolio/data/portfolio_data.dart';
import 'package:my_portfolio/theme.dart';
import 'package:my_portfolio/widgets/common.dart';

class OtherWorkSection extends StatelessWidget {
  const OtherWorkSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Section(
      color: Palette.ink,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const SectionTitle('More things I’ve built', color: Palette.white),
        SizedBox(height: isMobile(context) ? 28 : 48),
        for (final p in moreProjects) Rise(child: _ProjectRow(p)),
      ]),
    );
  }
}

/// Shows a real screenshot at full size, with zoom.
void _openImage(BuildContext context, String image) {
  showDialog<void>(
    context: context,
    barrierColor: Palette.ink.withValues(alpha: 0.94),
    builder: (context) => Stack(children: [
      Positioned.fill(
        child: InteractiveViewer(
          maxScale: 6,
          child: Center(child: Image.asset(image, fit: BoxFit.contain)),
        ),
      ),
      Positioned(
        top: 16,
        right: 16,
        child: AppButton('Close',
            tone: ButtonTone.white,
            compact: true,
            onTap: () => Navigator.of(context).pop()),
      ),
    ]),
  );
}

class _ProjectRow extends StatefulWidget {
  const _ProjectRow(this.project);

  final Project project;

  @override
  State<_ProjectRow> createState() => _ProjectRowState();
}

class _ProjectRowState extends State<_ProjectRow> {
  bool _over = false;

  @override
  Widget build(BuildContext context) {
    final project = widget.project;
    final url = project.url;
    final image = project.image;
    final link = url != null
        ? TextLink('View code',
            size: 16, color: Palette.white, onTap: () => openUrl(url))
        : image != null
            ? TextLink('View screen',
                size: 16,
                color: Palette.white,
                onTap: () => _openImage(context, image))
            : null;
    final name =
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(project.title,
          style:
              Fonts.title(isMobile(context) ? 26 : 36, color: Palette.white)),
      const SizedBox(height: 2),
      Text(project.kind,
          style: Fonts.label(size: 15.5, color: Palette.onDarkSoft)),
    ]);
    final body =
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(project.body, style: Fonts.body(color: Palette.onDark)),
      const SizedBox(height: 4),
      Text(project.stack,
          style: Fonts.label(size: 15.5, color: Palette.onDark)),
    ]);
    // Blue sweeps in from the left under the pointer.
    return MouseRegion(
      onEnter: (_) => setState(() => _over = true),
      onExit: (_) => setState(() => _over = false),
      child: Container(
        decoration: const BoxDecoration(
            border:
                Border(top: BorderSide(color: Color(0xFF343A55), width: 1.5))),
        child: Stack(children: [
          Positioned.fill(
            child: AnimatedFractionallySizedBox(
              duration: motion(context, 420),
              curve: kEaseOut,
              alignment: Alignment.centerLeft,
              widthFactor: _over ? 1 : 0,
              child: const ColoredBox(color: Palette.blue),
            ),
          ),
          AnimatedPadding(
            duration: motion(context, 420),
            curve: kEaseOut,
            padding:
                EdgeInsets.fromLTRB(_over ? 24 : 0, 30, _over ? 0 : 24, 30),
            child: _content(name, body, link),
          ),
        ]),
      ),
    );
  }

  Widget _content(Widget name, Widget body, Widget? link) {
    return LayoutBuilder(builder: (context, c) {
      if (c.maxWidth < 760) {
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          name,
          const SizedBox(height: 10),
          SizedBox(width: double.infinity, child: body),
          if (link != null) link,
        ]);
      }
      return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(flex: 4, child: name),
        const SizedBox(width: 32),
        Expanded(flex: 7, child: body),
        SizedBox(
            width: 140,
            child: Align(alignment: Alignment.topCenter, child: link)),
      ]);
    });
  }
}
