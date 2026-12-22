import 'package:flutter/material.dart';
import 'package:my_portfolio/data/portfolio_data.dart';
import 'package:my_portfolio/theme.dart';
import 'package:my_portfolio/widgets/common.dart';

/// What I do on Mynt, beyond the screen shown on the phone.
class MyntSection extends StatelessWidget {
  const MyntSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Section(
      color: Palette.canvas,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const SectionTitle(Mynt.title, intro: Mynt.summary),
        const SizedBox(height: 14),
        Wrap(spacing: 26, children: [
          TextLink('Mynt on Google Play', onTap: () => openUrl(Mynt.playUrl)),
          TextLink('Mynt on the web', onTap: () => openUrl(Mynt.webUrl)),
        ]),
        SizedBox(height: isMobile(context) ? 32 : 56),
        LayoutBuilder(builder: (context, c) {
          final columns = c.maxWidth >= 760 ? 2 : 1;
          const gap = 64.0;
          final width = (c.maxWidth - gap * (columns - 1)) / columns;
          return Wrap(spacing: gap, runSpacing: 26, children: [
            for (final (i, (title, body)) in Mynt.more.indexed)
              SizedBox(
                width: width,
                child: Rise(
                    delay: (i % columns) * 90,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                            width: 104,
                            child: Text(title,
                                style: Fonts.body(
                                    color: Palette.ink, weight: 640))),
                        Expanded(child: Text(body, style: Fonts.body())),
                      ],
                    )),
              ),
          ]);
        }),
      ]),
    );
  }
}
