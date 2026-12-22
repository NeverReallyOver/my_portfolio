import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';

final priceFormat = NumberFormat('#,##0.00', 'en_IN');
final wholeFormat = NumberFormat('#,##0', 'en_IN');

class Quote {
  Quote(this.symbol, this.previousClose, this.price) : _anchor = price;

  final String symbol;
  final double previousClose;
  double price;
  final double _anchor;

  /// +1 up, -1 down, 0 unchanged in the last batch.
  int direction = 0;

  double get change => price - previousClose;
  double get changePct => change / previousClose * 100;
}

/// Simulated prices. Ticks arrive every 50 ms and listeners hear about them
/// once per 150 ms batch, the same pattern I use for live prices in Mynt.
class MarketFeed extends ChangeNotifier {
  static const _tickEvery = Duration(milliseconds: 50);
  static const _flushEvery = Duration(milliseconds: 150);

  final quotes = [
    Quote('NIFTY 50', 24850.40, 25036.92),
    Quote('BANKNIFTY', 52310.15, 53051.94),
    Quote('RELIANCE', 2948.30, 2967.52),
    Quote('TCS', 4102.75, 4138.91),
    Quote('INFY', 1851.20, 1842.70),
    Quote('HDFCBANK', 1702.60, 1723.59),
  ];
  final _random = Random(5);
  final _pending = <int, double>{};
  Timer? _ticker;
  Timer? _flusher;

  bool get running => _ticker != null;

  set running(bool value) {
    if (value == running) return;
    _ticker?.cancel();
    _flusher?.cancel();
    _ticker = value ? Timer.periodic(_tickEvery, (_) => _tick()) : null;
    _flusher = value ? Timer.periodic(_flushEvery, (_) => _flush()) : null;
  }

  // One simulated socket message: a single symbol moves by a few basis points.
  void _tick() {
    final i = _random.nextInt(quotes.length);
    final q = quotes[i];
    final from = _pending[i] ?? q.price;
    final pull = (q._anchor - from) / q._anchor * 0.05;
    _pending[i] = from * (1 + pull + (_random.nextDouble() - 0.5) * 0.0011);
  }

  void _flush() {
    for (final (i, q) in quotes.indexed) {
      final next = _pending[i] ?? q.price;
      q.direction = next.compareTo(q.price);
      q.price = next;
    }
    _pending.clear();
    notifyListeners();
  }

  @override
  void dispose() {
    running = false;
    super.dispose();
  }
}
