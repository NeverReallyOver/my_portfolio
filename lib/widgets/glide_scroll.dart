import 'dart:math';

import 'package:flutter/gestures.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/widgets.dart';

/// Makes a mouse wheel glide, the way browsers scroll ordinary pages. Flutter
/// jumps a whole notch at a time instead, which reads as stutter. Trackpads
/// already send fine steps, so they are left alone.
class GlideController extends ScrollController {
  /// Set from the last scroll event, before the page acts on it.
  bool gliding = false;

  void onPointerSignal(PointerSignalEvent event, {required bool still}) {
    if (event is PointerScrollEvent) {
      gliding = !still && event.kind == PointerDeviceKind.mouse;
    }
  }

  @override
  ScrollPosition createScrollPosition(ScrollPhysics physics,
          ScrollContext context, ScrollPosition? oldPosition) =>
      _GlidePosition(this,
          physics: physics, context: context, oldPosition: oldPosition);
}

class _GlidePosition extends ScrollPositionWithSingleContext {
  _GlidePosition(this.controller,
      {required super.physics, required super.context, super.oldPosition});

  final GlideController controller;

  /// Settles in about a quarter of a second, without overshooting.
  static final _spring =
      SpringDescription.withDampingRatio(mass: 1, stiffness: 380);

  double _target = 0;
  ScrollActivity? _glide;

  @override
  void pointerScroll(double delta) {
    if (delta == 0 || !controller.gliding) {
      super.pointerScroll(delta);
      return;
    }
    // Another notch mid-glide moves the finish line and keeps the speed.
    final moving = _glide != null && activity == _glide;
    final from = moving ? _target : pixels;
    _target = min(max(from + delta, minScrollExtent), maxScrollExtent);
    if ((_target - pixels).abs() < 0.5) return;
    final simulation = SpringSimulation(
        _spring, pixels, _target, moving ? activity!.velocity : 0,
        snapToEnd: true);
    final glide =
        BallisticScrollActivity(this, simulation, context.vsync, false);
    beginActivity(glide);
    _glide = glide;
  }
}
