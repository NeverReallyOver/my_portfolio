import 'dart:math';

import 'package:flutter/material.dart';

/// The drawing on each service card, in the order the services appear.
enum OfferArt { screens, signal, frames }

class OfferArtPainter extends CustomPainter {
  const OfferArtPainter(this.art, this.color, this.accent);

  final OfferArt art;
  final Color color;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.height < 40) return;
    switch (art) {
      case OfferArt.screens:
        _screens(canvas, size);
      case OfferArt.signal:
        _signal(canvas, size);
      case OfferArt.frames:
        _frames(canvas, size);
    }
  }

  /// One layout on a phone, a tablet and a desktop.
  void _screens(Canvas canvas, Size size) {
    // Total width of the three at height h is 2.584 h plus two gaps.
    final h = min(size.height, (size.width - 40) / 2.584);
    final base = size.height;
    var x = 0.0;
    for (final (aspect, scale) in [(0.5, 0.8), (0.76, 0.9), (1.5, 1.0)]) {
      final box =
          Rect.fromLTWH(x, base - h * scale, h * scale * aspect, h * scale);
      canvas.drawRRect(
          RRect.fromRectAndRadius(box.deflate(1.5), const Radius.circular(12)),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3
            ..color = color);
      final inside = box.deflate(14);
      RRect bar(
              double top, double width, double height) =>
          RRect.fromRectAndRadius(
              Rect.fromLTWH(inside.left, inside.top + inside.height * top,
                  inside.width * width, inside.height * height),
              const Radius.circular(5));
      canvas.drawRRect(bar(0, 1, 0.42), Paint()..color = accent);
      final line = Paint()..color = color.withValues(alpha: 0.5);
      canvas.drawRRect(bar(0.56, 0.9, 0.1), line);
      canvas.drawRRect(bar(0.76, 0.6, 0.1), line);
      x = box.right + 20;
    }
  }

  /// One source, reaching everything around it.
  void _signal(Canvas canvas, Size size) {
    final centre = Offset(26, size.height - 26);
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    final reach = size.width;
    for (var i = 1; i <= 6; i++) {
      canvas.drawCircle(
          centre,
          reach * i / 6,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3
            ..color = color.withValues(alpha: 1 - i * 0.12));
    }
    canvas.drawCircle(centre, 24, Paint()..color = color);
    for (final (ring, angle) in const [
      (2, 0.5),
      (3, 0.16),
      (4, 0.3),
      (5, 0.1)
    ]) {
      final at =
          centre + Offset.fromDirection(-angle * pi / 2, reach * ring / 6);
      canvas.drawCircle(at, 13, Paint()..color = accent);
    }
    canvas.restore();
  }

  /// Frame times: tall spikes that settle under the smooth line.
  void _frames(Canvas canvas, Size size) {
    const bars = 34;
    final step = size.width / bars;
    for (var i = 0; i < bars; i++) {
      final slow = i < 18;
      final wave = ((i * 37) % 11) / 11;
      final height =
          size.height * (slow ? 0.42 + 0.58 * wave : 0.13 + 0.05 * wave);
      canvas.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromLTWH(
                  i * step, size.height - height, step * 0.58, height),
              const Radius.circular(3)),
          Paint()..color = slow ? color : accent);
    }
  }

  @override
  bool shouldRepaint(OfferArtPainter old) =>
      old.art != art || old.color != color || old.accent != accent;
}
