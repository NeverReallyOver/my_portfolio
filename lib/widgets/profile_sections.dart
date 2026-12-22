import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:my_portfolio/data/portfolio_data.dart';
import 'package:my_portfolio/theme.dart';
import 'package:my_portfolio/widgets/common.dart';
import 'package:my_portfolio/widgets/offer_art.dart';
import 'package:my_portfolio/widgets/project_form.dart';
import 'package:my_portfolio/widgets/scroll_scenes.dart';
import 'package:my_portfolio/widgets/top_bar.dart';

class ServicesSection extends StatelessWidget {
  const ServicesSection({super.key});

  /// Ground, text, accent and button for each card.
  static const _colors = [
    (Palette.ink, Palette.white, Palette.blue, ButtonTone.primary),
    (Palette.blue, Palette.white, Palette.iceDeep, ButtonTone.white),
    (Palette.ice, Palette.ink, Palette.blue, ButtonTone.ink),
  ];

  @override
  Widget build(BuildContext context) {
    final phone = isMobile(context);
    final band = Fonts.display(phone ? 56 : 128);
    return ColoredBox(
      color: Palette.white,
      child: Column(children: [
        SizedBox(height: phone ? 72 : 112),
        Semantics(
          label: 'I work with ${toolbox.expand((row) => row).join(', ')}.',
          excludeSemantics: true,
          child: Column(children: [
            DriftingWords(toolbox[0], style: band),
            DriftingWords(toolbox[1],
                style: band.copyWith(color: Palette.blue), reverse: true),
          ]),
        ),
        Section(
          color: Palette.white,
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const SectionTitle(Freelance.title, intro: Freelance.intro),
            SizedBox(height: phone ? 36 : 64),
            StackedCards(
              cardHeight: phone ? 480 : 440,
              children: [
                for (final (i, offer) in Freelance.offers.indexed)
                  _OfferCard(offer, _colors[i], OfferArt.values[i]),
              ],
            ),
          ]),
        ),
      ]),
    );
  }
}

class _OfferCard extends StatelessWidget {
  const _OfferCard(this.offer, this.colors, this.art);

  final Offer offer;
  final (Color, Color, Color, ButtonTone) colors;
  final OfferArt art;

  @override
  Widget build(BuildContext context) {
    final phone = isMobile(context);
    final (ground, text, accent, tone) = colors;
    final title =
        Text(offer.title, style: Fonts.display(phone ? 38 : 68, color: text));
    final story =
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(offer.body, style: Fonts.body(size: phone ? 18 : 21, color: text)),
      const SizedBox(height: 10),
      Text(offer.proof, style: Fonts.body(size: 17, color: text)),
    ]);
    final ask = AppButton('Ask about this',
        tone: tone, onTap: () => showProjectForm(context, need: offer.need));
    return Container(
      padding: EdgeInsets.all(phone ? 26 : 52),
      decoration: BoxDecoration(
          color: ground, borderRadius: BorderRadius.circular(phone ? 24 : 36)),
      child: phone
          ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              title,
              const SizedBox(height: 18),
              story,
              const Spacer(),
              ask,
            ])
          : Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(
                flex: 6,
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      title,
                      const SizedBox(height: 28),
                      Expanded(
                        child: SizedBox(
                          width: double.infinity,
                          child: CustomPaint(
                              painter: OfferArtPainter(art, text, accent)),
                        ),
                      ),
                    ]),
              ),
              const SizedBox(width: 48),
              Expanded(
                flex: 5,
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [story, const Spacer(), ask]),
              ),
            ]),
    );
  }
}

class ExperienceSection extends StatelessWidget {
  const ExperienceSection({super.key});

  @override
  Widget build(BuildContext context) {
    final phone = isMobile(context);
    final journey = !phone && scenesOn(context, minHeight: 640);
    return ColoredBox(
      color: Palette.canvas,
      child: Column(children: [
        if (journey)
          PinnedScene(
              screens: 1.9,
              builder: (context, progress, _) =>
                  _Journey(((progress - 0.06) / 0.84).clamp(0.0, 1.0)))
        else
          Section(
            color: Palette.canvas,
            bottom: 24,
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const SectionTitle(Experience.title, intro: Experience.intro),
              const SizedBox(height: 40),
              for (final e in Experience.timeline) _entry(e),
            ]),
          ),
        Section(
          color: Palette.canvas,
          top: journey ? 40 : 24,
          child: LayoutBuilder(builder: (context, c) {
            final columns =
                c.maxWidth >= 1000 ? 4 : (c.maxWidth >= 620 ? 2 : 1);
            const gap = 40.0;
            final width = (c.maxWidth - gap * (columns - 1)) / columns;
            return Wrap(spacing: gap, runSpacing: 32, children: [
              for (final (i, (title, items)) in Experience.skills.indexed)
                SizedBox(
                  width: width,
                  child: Rise(
                    delay: (i % columns) * 90,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: Fonts.title(24)),
                        const SizedBox(height: 6),
                        Text(items, style: Fonts.body()),
                      ],
                    ),
                  ),
                ),
            ]);
          }),
        ),
      ]),
    );
  }

  Widget _entry(TimelineEntry e) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 34),
      child: SizedBox(
        width: double.infinity,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(e.when,
              style: Fonts.label(size: 16, color: Palette.blue, weight: 600)),
          const SizedBox(height: 4),
          Text(e.title, style: Fonts.title(24)),
          const SizedBox(height: 2),
          Text(e.place, style: Fonts.body(color: Palette.ink, weight: 520)),
          if (e.note.isNotEmpty) Text(e.note, style: Fonts.body()),
        ]),
      ),
    );
  }
}

/// The career as a road: scrolling moves it sideways, from 2022 to today, and
/// draws the line as far as the visitor has come.
class _Journey extends StatelessWidget {
  const _Journey(this.progress);

  final double progress;

  static const _step = 430.0;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final gutter = max(gutterOf(context), (size.width - kMaxContentWidth) / 2);
    final entries = Experience.timeline.reversed.toList();
    final from = gutter;
    final to = size.width - gutter - _step * entries.length;
    // On very wide screens everything fits, so only the line moves.
    final x = from + (min(from, to) - from) * progress;
    final reached = progress * (entries.length - 1);
    return Padding(
      padding: EdgeInsets.only(top: kTopBarHeight + size.height * 0.07),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: gutter),
          // Short laptop screens keep the room for the road itself.
          child: SectionTitle(Experience.title,
              intro: size.height < 780 ? null : Experience.intro),
        ),
        SizedBox(height: size.height * 0.08),
        Expanded(
          child: ClipRect(
            child: OverflowBox(
              alignment: Alignment.topLeft,
              minWidth: 0,
              maxWidth: double.infinity,
              child: Transform.translate(
                offset: Offset(x, 0),
                child: SizedBox(
                  width: _step * entries.length,
                  child: CustomPaint(
                    painter: _RoadPainter(reached, _step, entries.length),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (final (i, e) in entries.indexed)
                          _stop(e, (reached - i + 1).clamp(0.0, 1.0),
                              i == entries.length - 1),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ]),
    );
  }

  Widget _stop(TimelineEntry e, double near, bool now) {
    final lit = Curves.easeIn.transform(near);
    Color tone(Color on) => Color.lerp(Palette.muted, on, lit)!;
    return SizedBox(
      width: _step,
      child: Padding(
        padding: const EdgeInsets.only(top: 44, right: 48),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(e.when,
              style: Fonts.label(
                  size: 17, color: tone(Palette.blue), weight: 600)),
          const SizedBox(height: 8),
          Text(e.title,
              style: Fonts.title(now ? 36 : 28, color: tone(Palette.ink))),
          const SizedBox(height: 8),
          Text(e.place,
              style:
                  Fonts.body(size: 18, color: tone(Palette.ink), weight: 540)),
          if (e.note.isNotEmpty) Text(e.note, style: Fonts.body(size: 18)),
        ]),
      ),
    );
  }
}

class _RoadPainter extends CustomPainter {
  const _RoadPainter(this.reached, this.step, this.stops);

  final double reached;
  final double step;
  final int stops;

  @override
  void paint(Canvas canvas, Size size) {
    const y = 12.0;
    final paint = Paint()..strokeWidth = 4;
    final end = step * (stops - 1) + 12;
    canvas.drawLine(
        const Offset(12, y), Offset(end, y), paint..color = Palette.iceDeep);
    canvas.drawLine(const Offset(12, y), Offset(12 + reached * step, y),
        paint..color = Palette.blue);
    for (var i = 0; i < stops; i++) {
      final at = Offset(12 + i * step, y);
      final on = reached >= i - 0.01;
      canvas.drawCircle(at, on ? 11 : 8,
          Paint()..color = on ? Palette.blue : Palette.iceDeep);
      if (on) canvas.drawCircle(at, 4, Paint()..color = Palette.white);
    }
  }

  @override
  bool shouldRepaint(_RoadPainter old) => old.reached != reached;
}

class ContactSection extends StatelessWidget {
  const ContactSection({super.key});

  @override
  Widget build(BuildContext context) {
    final phone = isMobile(context);
    return Container(
        color: Palette.blue,
        constraints:
            BoxConstraints(minHeight: MediaQuery.sizeOf(context).height),
        child: Section(
          color: Palette.blue,
          bottom: 40,
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const SectionTitle(ContactCopy.title, color: Palette.white),
            SizedBox(height: phone ? 40 : 64),
            TwoUp(
              gap: 80,
              left: _path(
                'Hiring for a team',
                ContactCopy.hiring,
                [
                  AppButton('Download résumé',
                      tone: ButtonTone.outlineOnDark,
                      onTap: () => openUrl(Profile.resumePath)),
                  AppButton('View LinkedIn',
                      tone: ButtonTone.outlineOnDark,
                      onTap: () => openUrl(Profile.linkedinUrl)),
                ],
              ),
              right: _path(
                'Starting a project',
                ContactCopy.freelance,
                [
                  AppButton('Start a project',
                      tone: ButtonTone.white,
                      onTap: () => showProjectForm(context)),
                ],
              ),
            ),
            SizedBox(height: phone ? 56 : 88),
            const _EmailLine(),
            const SizedBox(height: 8),
            Wrap(spacing: 22, children: [
              TextLink(Profile.phone,
                  color: Palette.onDark,
                  onTap: () =>
                      openUrl('tel:${Profile.phone.replaceAll(' ', '')}')),
              TextLink('GitHub',
                  color: Palette.onDark,
                  onTap: () => openUrl(Profile.githubUrl)),
            ]),
            SizedBox(height: phone ? 56 : 96),
            Text(
                '${Profile.name}, Chennai, India. Built with Flutter. '
                'Set in Anek Latin by Ek Type.',
                style: Fonts.label(size: 15, color: Palette.ice)),
          ]),
        ));
  }

  Widget _path(String title, String body, List<Widget> actions) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: Fonts.title(30, color: Palette.white)),
      const SizedBox(height: 8),
      ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Text(body, style: Fonts.body(size: 18, color: Palette.onDark)),
      ),
      const SizedBox(height: 22),
      Wrap(spacing: 12, runSpacing: 12, children: actions),
    ]);
  }
}

/// The email address at full size, with a copy button for people whose browser
/// has no mail app set up.
class _EmailLine extends StatefulWidget {
  const _EmailLine();

  @override
  State<_EmailLine> createState() => _EmailLineState();
}

class _EmailLineState extends State<_EmailLine> {
  bool _copied = false;

  Future<void> _copy() async {
    await Clipboard.setData(const ClipboardData(text: Profile.email));
    if (!mounted) return;
    setState(() => _copied = true);
    await Future<void>.delayed(const Duration(seconds: 2));
    if (mounted) setState(() => _copied = false);
  }

  @override
  Widget build(BuildContext context) {
    final size = switch (screenSizeOf(context)) {
      ScreenSize.mobile => 22.0,
      ScreenSize.tablet => 42.0,
      ScreenSize.desktop =>
        (MediaQuery.sizeOf(context).width * 0.062).clamp(64.0, 96.0),
    };
    return Wrap(
      spacing: 24,
      runSpacing: 12,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Semantics(
          link: true,
          child: InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: () => openUrl('mailto:${Profile.email}'),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(Profile.email,
                  style: Fonts.display(size, color: Palette.white)),
            ),
          ),
        ),
        AppButton(_copied ? 'Copied' : 'Copy email',
            compact: true, tone: ButtonTone.outlineOnDark, onTap: _copy),
      ],
    );
  }
}
