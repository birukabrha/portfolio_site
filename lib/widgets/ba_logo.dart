import 'dart:ui' show PathMetric;

import 'package:flutter/material.dart';

import '../app/theme.dart';
import '../controllers/motion_controller.dart';
import 'hover.dart';

/// The "BA" one-line monogram for Biruk Abrha, painted natively (no SVG
/// dependency) from the same geometry as `assets/brand/ba-logo-mark.svg`.
///
/// A single continuous stroke draws the B, runs along the baseline and
/// climbs into a Λ-shaped A; a lime dot stands in for the A's crossbar.
/// [progress] (0..1) draws the stroke on, so the logo can be animated.
class BaLogo extends StatelessWidget {
  const BaLogo({
    super.key,
    this.size = 40,
    this.progress = 1,
    this.color,
    this.tile = false,
  });

  final double size;

  /// 0 = nothing drawn, 1 = complete logo.
  final double progress;

  /// Solid colour instead of the brand gradient (e.g. mono versions).
  final Color? color;

  /// Draw on the dark rounded app-icon tile.
  final bool tile;

  @override
  Widget build(BuildContext context) {
    final logo = CustomPaint(
      size: Size.square(size),
      painter: _BaLogoPainter(progress: progress, color: color),
    );
    if (!tile) return logo;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(size * 0.234),
        border: Border.all(color: AppColors.border, width: size * 0.016),
      ),
      alignment: Alignment.center,
      child: CustomPaint(
        size: Size.square(size * 0.72),
        painter: _BaLogoPainter(progress: progress, color: color),
      ),
    );
  }
}

/// Logo that redraws its stroke when hovered.
class InteractiveBaLogo extends StatelessWidget {
  const InteractiveBaLogo({
    super.key,
    required this.id,
    this.size = 40,
    this.onTap,
  });

  final String id;
  final double size;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final motion = MotionController.to;
    return Semantics(
      label: 'Biruk Abrha logo',
      button: onTap != null,
      child: HoverBuilder(
        id: id,
        onTap: onTap,
        builder: (context, hovered) {
          final animate = hovered && !motion.reduceMotion.value;
          // A new key per hover restarts the draw-on from zero.
          return TweenAnimationBuilder<double>(
            key: ValueKey(animate),
            tween: Tween(begin: animate ? 0 : 1, end: 1),
            duration: const Duration(milliseconds: 900),
            curve: Curves.easeInOutCubic,
            builder: (_, t, _) => BaLogo(size: size, progress: t),
          );
        },
      ),
    );
  }
}

class _BaLogoPainter extends CustomPainter {
  _BaLogoPainter({required this.progress, this.color});

  final double progress;
  final Color? color;

  static const _viewBox = 512.0;
  static const _strokeWidth = 44.0;
  static const _dotCenter = Offset(362, 302);
  static const _dotRadius = 17.0;

  /// Same geometry as the SVG path in assets/brand/ba-logo-mark.svg.
  static final Path _path = Path()
    // Drawn left to right, so the draw-on animation "writes" BA:
    // B upper bowl → top bar → stem → shared baseline → up and down the A
    ..moveTo(135, 250)
    ..arcToPoint(
      const Offset(135, 136),
      radius: const Radius.circular(57),
      clockwise: false,
    )
    ..lineTo(78, 136)
    ..lineTo(78, 376)
    ..lineTo(290, 376)
    ..lineTo(362, 136)
    ..lineTo(434, 376)
    // B middle bar → lower bowl, closing onto the baseline
    ..moveTo(78, 250)
    ..lineTo(145, 250)
    ..arcToPoint(const Offset(145, 376), radius: const Radius.circular(63));

  static final List<PathMetric> _metrics = _path.computeMetrics().toList();
  static final double _totalLength = _metrics.fold(0.0, (a, m) => a + m.length);

  static const _gradient = LinearGradient(
    colors: [AppColors.accent, AppColors.cyan, AppColors.violet],
  );

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.shortestSide / _viewBox;
    canvas.save();
    canvas.scale(scale);

    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = _strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    if (color != null) {
      stroke.color = color!;
    } else {
      stroke.shader = _gradient.createShader(
        const Rect.fromLTWH(56, 114, 400, 284),
      );
    }

    // Stroke draws on over the first 85% of progress; the dot pops in after.
    final strokeT = (progress / 0.85).clamp(0.0, 1.0);
    if (strokeT >= 1) {
      canvas.drawPath(_path, stroke);
    } else if (strokeT > 0) {
      var remaining = _totalLength * strokeT;
      final partial = Path();
      for (final m in _metrics) {
        if (remaining <= 0) break;
        final len = remaining.clamp(0.0, m.length);
        partial.addPath(m.extractPath(0, len), Offset.zero);
        remaining -= m.length;
      }
      canvas.drawPath(partial, stroke);
    }

    final dotT = ((progress - 0.85) / 0.15).clamp(0.0, 1.0);
    if (dotT > 0) {
      final eased = Curves.easeOutBack.transform(dotT);
      canvas.drawCircle(
        _dotCenter,
        _dotRadius * eased,
        Paint()..color = color ?? AppColors.accent,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_BaLogoPainter old) =>
      old.progress != progress || old.color != color;
}
