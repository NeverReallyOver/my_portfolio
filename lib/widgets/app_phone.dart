import 'package:flutter/material.dart';
import 'package:my_portfolio/market_feed.dart';
import 'package:my_portfolio/theme.dart';
import 'package:my_portfolio/widgets/common.dart';

enum AppScreen { helpdesk, calls, drones, mynt }

/// A phone running a small working version of one of my apps, rebuilt for this
/// page on sample data.
class AppPhone extends StatelessWidget {
  const AppPhone(this.screen, {super.key});

  static const size = Size(336, 672);

  final AppScreen screen;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size.width,
      height: size.height,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Palette.ink,
        borderRadius: BorderRadius.circular(48),
        boxShadow: [
          BoxShadow(
              color: Palette.ink.withValues(alpha: 0.3),
              blurRadius: 60,
              offset: const Offset(0, 32)),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(38),
        child: Material(
          color: Palette.white,
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 8),
              child: Row(children: [
                Text('9:41', style: Fonts.number(13.5, weight: 640)),
                const Spacer(),
                Container(
                    width: 76,
                    height: 22,
                    decoration: BoxDecoration(
                        color: Palette.ink,
                        borderRadius: BorderRadius.circular(12))),
                const Spacer(),
                const Icon(Icons.wifi, size: 15, color: Palette.ink),
                const SizedBox(width: 4),
                const Icon(Icons.battery_full, size: 15, color: Palette.ink),
              ]),
            ),
            Expanded(
              child: AnimatedSwitcher(
                duration: motion(context, 260),
                switchInCurve: kEaseOut,
                child: KeyedSubtree(
                  key: ValueKey(screen),
                  child: switch (screen) {
                    AppScreen.helpdesk => const _Helpdesk(),
                    AppScreen.calls => const _Calls(),
                    AppScreen.drones => const _Drones(),
                    AppScreen.mynt => const _Watchlist(),
                  },
                ),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

class _ScreenTitle extends StatelessWidget {
  const _ScreenTitle(this.title, [this.trailing]);

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
        child: Row(children: [
          Expanded(child: Text(title, style: Fonts.title(24))),
          if (trailing != null) trailing!,
        ]),
      );
}

/// The support team's queue, with a working filter.
class _Helpdesk extends StatefulWidget {
  const _Helpdesk();

  @override
  State<_Helpdesk> createState() => _HelpdeskState();
}

class _HelpdeskState extends State<_Helpdesk> {
  static const _tickets = [
    ('Can’t sign in after update', 'Accounts', '25 min', true),
    ('Refund not received', 'Payments', '3 h', true),
    ('Change registered number', 'Accounts', '5 h', true),
    ('Statement for last year', 'Reports', 'Tomorrow', false),
    ('Nominee update pending', 'Accounts', '2 days', false),
  ];
  bool _today = false;

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const _ScreenTitle('Tickets'),
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
        child: Choice<bool>(
          dense: true,
          options: const {false: 'All open', true: 'Due today'},
          value: _today,
          onChanged: (v) => setState(() => _today = v),
        ),
      ),
      for (final (title, team, due, today) in _tickets)
        if (!_today || today)
          Container(
            height: 78,
            margin: const EdgeInsets.symmetric(horizontal: 20),
            decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: Palette.line))),
            child: Row(children: [
              Container(
                width: 4,
                height: 38,
                decoration: BoxDecoration(
                    color: today ? Palette.coral : Palette.iceDeep,
                    borderRadius: BorderRadius.circular(2)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Fonts.label(
                            size: 15.5, color: Palette.ink, weight: 600)),
                    Text(team, style: Fonts.label(size: 13.5)),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Text(due,
                  style:
                      Fonts.label(size: 13.5, color: Palette.ink, weight: 560)),
            ]),
          ),
      const Spacer(),
      Container(
        height: 66,
        decoration: const BoxDecoration(
            border: Border(top: BorderSide(color: Palette.line))),
        child: Row(children: [
          for (final (icon, label, on) in const [
            (Icons.confirmation_number_outlined, 'Tickets', true),
            (Icons.check_circle_outline, 'Tasks', false),
            (Icons.menu_book_outlined, 'Articles', false),
            (Icons.bar_chart, 'Reports', false),
          ])
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon,
                      size: 21, color: on ? Palette.blue : Palette.muted),
                  Text(label,
                      style: Fonts.label(
                          size: 11.5,
                          color: on ? Palette.blue : Palette.muted,
                          weight: 560)),
                ],
              ),
            ),
        ]),
      ),
    ]);
  }
}

/// Calls matched to their recordings. Tapping one plays it through.
class _Calls extends StatefulWidget {
  const _Calls();

  @override
  State<_Calls> createState() => _CallsState();
}

class _CallsState extends State<_Calls> with SingleTickerProviderStateMixin {
  static const _calls = [
    ('14:02', 'Outgoing', '2 min 09 s'),
    ('12:18', 'Incoming', '1 min 55 s'),
    ('11:31', 'Outgoing', '6 min 40 s'),
    ('11:05', 'Outgoing', '48 s'),
    ('10:42', 'Incoming', '3 min 12 s'),
  ];

  late final AnimationController _play;
  int _open = 0;

  @override
  void initState() {
    super.initState();
    _play = AnimationController(
        vsync: this, duration: const Duration(seconds: 5), value: 0.38);
  }

  @override
  void dispose() {
    _play.dispose();
    super.dispose();
  }

  void _tap(int i) {
    setState(() => _open = i);
    if (MediaQuery.disableAnimationsOf(context)) {
      _play.value = 1;
    } else {
      _play.forward(from: 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _ScreenTitle(
          'Calls',
          Text('All synced',
              style: Fonts.label(color: Palette.up, weight: 600))),
      Container(
        margin: const EdgeInsets.fromLTRB(20, 0, 20, 10),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
            color: Palette.ice, borderRadius: BorderRadius.circular(16)),
        child: Row(children: [
          for (final (value, label) in const [
            ('5', 'calls today'),
            ('5', 'recordings matched')
          ])
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(value, style: Fonts.display(30)),
                    Text(label,
                        maxLines: 1,
                        style: Fonts.label(size: 12.5, color: Palette.ink)),
                  ]),
            ),
        ]),
      ),
      for (final (i, (time, way, length)) in _calls.indexed)
        Semantics(
          button: true,
          child: InkWell(
            onTap: () => _tap(i),
            child: AnimatedContainer(
              duration: motion(context, 300),
              curve: kEaseOut,
              height: i == _open ? 116 : 68,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              clipBehavior: Clip.hardEdge,
              decoration: const BoxDecoration(
                  color: Palette.white,
                  border: Border(bottom: BorderSide(color: Palette.line))),
              child: SingleChildScrollView(
                physics: const NeverScrollableScrollPhysics(),
                child: Column(children: [
                  SizedBox(
                    height: 67,
                    child: Row(children: [
                      Icon(
                          way == 'Outgoing'
                              ? Icons.call_made
                              : Icons.call_received,
                          size: 20,
                          color: Palette.blue),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(time, style: Fonts.number(16, weight: 620)),
                            Text(way, style: Fonts.label(size: 13.5)),
                          ],
                        ),
                      ),
                      Text(length,
                          style: Fonts.number(14, color: Palette.inkSoft)),
                    ]),
                  ),
                  if (i == _open)
                    SizedBox(
                      height: 34,
                      width: double.infinity,
                      child: CustomPaint(painter: _Wave(_play, i)),
                    ),
                ]),
              ),
            ),
          ),
        ),
    ]);
  }
}

class _Wave extends CustomPainter {
  _Wave(this.play, this.seed) : super(repaint: play);

  final Animation<double> play;
  final int seed;

  @override
  void paint(Canvas canvas, Size size) {
    const bars = 46;
    final step = size.width / bars;
    for (var i = 0; i < bars; i++) {
      final h = size.height *
          (0.18 +
              0.82 *
                  (((i * 53 + seed * 29) % 17) / 17) *
                  (((i * 7 + seed) % 5) / 5 * 0.6 + 0.4));
      canvas.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromCenter(
                  center: Offset(step * (i + 0.5), size.height / 2),
                  width: step * 0.5,
                  height: h),
              const Radius.circular(2)),
          Paint()
            ..color = i / bars < play.value ? Palette.blue : Palette.iceDeep);
    }
  }

  @override
  bool shouldRepaint(_Wave old) => old.seed != seed;
}

/// Booking a drone visit: place, service, day.
class _Drones extends StatefulWidget {
  const _Drones();

  @override
  State<_Drones> createState() => _DronesState();
}

class _DronesState extends State<_Drones> {
  static const _services = [
    (Icons.grass, 'Agriculture spraying', 'Priced per acre'),
    (Icons.map_outlined, 'Land survey', 'Priced per survey'),
  ];
  static const _days = [('Mon', '5'), ('Tue', '6'), ('Wed', '7'), ('Thu', '8')];

  int _service = 0;
  int _day = 1;
  bool _booked = false;

  void _change(VoidCallback change) => setState(() {
        change();
        _booked = false;
      });

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const _ScreenTitle('Book a drone'),
      SizedBox(
        height: 164,
        width: double.infinity,
        child: CustomPaint(
          painter: const _MapPainter(),
          child: Align(
            alignment: Alignment.bottomLeft,
            child: Container(
              margin: const EdgeInsets.all(12),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                  color: Palette.white,
                  borderRadius: BorderRadius.circular(10)),
              child: Text('Chennai 600 032',
                  style: Fonts.label(color: Palette.ink, weight: 580)),
            ),
          ),
        ),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
        child: Column(children: [
          for (final (i, (icon, name, price)) in _services.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _pick(
                selected: i == _service,
                onTap: () => _change(() => _service = i),
                child: Row(children: [
                  Icon(icon, size: 24, color: Palette.blue),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(name,
                              style: Fonts.label(
                                  size: 15.5, color: Palette.ink, weight: 600)),
                          Text(price, style: Fonts.label(size: 13)),
                        ]),
                  ),
                ]),
              ),
            ),
          const SizedBox(height: 6),
          Row(children: [
            for (final (i, (day, date)) in _days.indexed) ...[
              if (i > 0) const SizedBox(width: 8),
              Expanded(
                child: _pick(
                  selected: i == _day,
                  onTap: () => _change(() => _day = i),
                  child: Center(
                    child: Column(children: [
                      Text(day, style: Fonts.label(size: 13)),
                      Text(date, style: Fonts.number(18, weight: 640)),
                    ]),
                  ),
                ),
              ),
            ],
          ]),
          const SizedBox(height: 14),
          Semantics(
            button: true,
            child: Material(
              color: _booked ? Palette.up : Palette.blue,
              borderRadius: BorderRadius.circular(14),
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () => setState(() => _booked = true),
                child: SizedBox(
                  height: 52,
                  child: Center(
                    child: Text(
                        _booked
                            ? 'Booked for ${_days[_day].$1} ${_days[_day].$2}'
                            : 'Book visit',
                        style: Fonts.label(
                            size: 17, color: Palette.white, weight: 640)),
                  ),
                ),
              ),
            ),
          ),
        ]),
      ),
    ]);
  }

  Widget _pick(
      {required bool selected,
      required VoidCallback onTap,
      required Widget child}) {
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: AnimatedContainer(
          duration: motion(context, 200),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          decoration: BoxDecoration(
            color: selected ? Palette.ice : Palette.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
                color: selected ? Palette.blue : Palette.line, width: 1.5),
          ),
          child: child,
        ),
      ),
    );
  }
}

/// Fields, roads and a pin.
class _MapPainter extends CustomPainter {
  const _MapPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, Paint()..color = Palette.ice);
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.rotate(-0.32);
    final field = Paint();
    for (var x = -3; x < 3; x++) {
      for (var y = -3; y < 3; y++) {
        field.color = (x * 3 + y * 5) % 4 == 0
            ? const Color(0xFFBFE6CF)
            : (x + y) % 3 == 0
                ? Palette.white.withValues(alpha: 0.75)
                : const Color(0xFFD0D9FF);
        canvas.drawRRect(
            RRect.fromRectAndRadius(
                Rect.fromLTWH(x * 78.0 + 5, y * 58.0 + 4, 68, 50),
                const Radius.circular(7)),
            field);
      }
    }
    canvas.restore();
    final at = Offset(size.width * 0.56, size.height * 0.52);
    canvas.drawCircle(
        at, 40, Paint()..color = Palette.blue.withValues(alpha: 0.16));
    canvas.drawCircle(at, 13, Paint()..color = Palette.white);
    canvas.drawCircle(at, 8.5, Paint()..color = Palette.blue);
  }

  @override
  bool shouldRepaint(_MapPainter old) => false;
}

/// Mynt's watchlist. Prices only stream while it is on screen.
class _Watchlist extends StatefulWidget {
  const _Watchlist();

  @override
  State<_Watchlist> createState() => _WatchlistState();
}

class _WatchlistState extends State<_Watchlist> {
  final _feed = MarketFeed();
  ScrollPosition? _position;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _position?.removeListener(_check);
    _position = Scrollable.maybeOf(context)?.position;
    _position?.addListener(_check);
    WidgetsBinding.instance.addPostFrameCallback((_) => _check());
  }

  @override
  void dispose() {
    _position?.removeListener(_check);
    _feed.dispose();
    super.dispose();
  }

  void _check() {
    if (!mounted) return;
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return;
    final top = box.localToGlobal(Offset.zero).dy;
    _feed.running = !MediaQuery.disableAnimationsOf(context) &&
        top < MediaQuery.sizeOf(context).height &&
        top + box.size.height > 0;
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _feed,
      builder: (context, _) => Column(children: [
        const _ScreenTitle('Watchlist'),
        for (final q in _feed.quotes)
          AnimatedContainer(
            duration: motion(context, 380),
            height: 76,
            color: switch (q.direction) {
              > 0 => Palette.upSoft,
              < 0 => Palette.downSoft,
              _ => Palette.white,
            },
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(children: [
              Expanded(child: Text(q.symbol, style: Fonts.title(16))),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(priceFormat.format(q.price),
                      style: Fonts.number(17, weight: 620)),
                  Text(
                      '${q.change >= 0 ? '+' : '−'}${q.changePct.abs().toStringAsFixed(2)}%',
                      style: Fonts.number(14.5,
                          color: q.change >= 0 ? Palette.up : Palette.down)),
                ],
              ),
            ]),
          ),
      ]),
    );
  }
}
