import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/motion_controller.dart';

/// Scroll-triggered entrance: fades + slides its child in the first time it
/// enters the viewport. Stateless — visibility lives in [MotionController].
///
/// [id] must be unique on the page.
class Reveal extends StatelessWidget {
  const Reveal({
    super.key,
    required this.id,
    required this.child,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 750),
    this.offset = const Offset(0, 36),
    this.scaleFrom = 1,
    this.curve = Curves.easeOutCubic,
  });

  final String id;
  final Widget child;
  final Duration delay;
  final Duration duration;

  /// Pixel offset the child starts from.
  final Offset offset;
  final double scaleFrom;
  final Curve curve;

  @override
  Widget build(BuildContext context) {
    final motion = MotionController.to;
    motion.registerReveal(id, context);

    return Obx(() {
      final reduced = motion.reduceMotion.value;
      final shown = reduced || motion.revealedOf(id).value;
      final total = duration + delay;
      final start = total.inMicroseconds == 0
          ? 0.0
          : delay.inMicroseconds / total.inMicroseconds;

      return TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: shown ? 1 : 0),
        duration: reduced ? Duration.zero : total,
        curve: Interval(start, 1, curve: curve),
        child: child,
        builder: (context, t, child) => _EntranceTransform(
          t: t,
          offset: offset,
          scaleFrom: scaleFrom,
          child: child!,
        ),
      );
    });
  }
}

/// Plays once when first built (hero choreography, newly-filtered cards,
/// detail pages). Use [delay] to stagger siblings.
class EnterOnMount extends StatelessWidget {
  const EnterOnMount({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 800),
    this.offset = const Offset(0, 28),
    this.scaleFrom = 1,
    this.curve = Curves.fastEaseInToSlowEaseOut,
  });

  final Widget child;
  final Duration delay;
  final Duration duration;
  final Offset offset;
  final double scaleFrom;
  final Curve curve;

  @override
  Widget build(BuildContext context) {
    final reduced = MotionController.to.reduceMotion.value;
    if (reduced) return child;
    final total = duration + delay;
    final start = delay.inMicroseconds / total.inMicroseconds;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: total,
      curve: Interval(start, 1, curve: curve),
      child: child,
      builder: (context, t, child) => _EntranceTransform(
        t: t,
        offset: offset,
        scaleFrom: scaleFrom,
        child: child!,
      ),
    );
  }
}

class _EntranceTransform extends StatelessWidget {
  const _EntranceTransform({
    required this.t,
    required this.offset,
    required this.scaleFrom,
    required this.child,
  });

  final double t;
  final Offset offset;
  final double scaleFrom;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (t >= 1) return child;
    final inv = 1 - t;
    Widget result = Transform.translate(offset: offset * inv, child: child);
    if (scaleFrom != 1) {
      result = Transform.scale(
        scale: scaleFrom + (1 - scaleFrom) * t,
        child: result,
      );
    }
    return Opacity(opacity: t.clamp(0.0, 1.0), child: result);
  }
}
