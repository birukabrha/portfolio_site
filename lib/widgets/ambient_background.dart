import 'package:flutter/material.dart';

import '../app/theme.dart';
import '../controllers/motion_controller.dart';
import '../controllers/portfolio_controller.dart';

/// Fixed backdrop behind the scrolling page: a faint grid plus soft colour
/// orbs on parallax layers that move at different rates while scrolling.
///
/// Performance: nothing here rebuilds per frame. Each layer is built once and
/// cached in a [RepaintBoundary]; scrolling only changes a translation.
/// Parallax is skipped entirely in reduced-motion / low-performance mode.
class AmbientBackground extends StatelessWidget {
  const AmbientBackground({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final w = size.width;
    final h = size.height;

    return IgnorePointer(
      child: Stack(
        children: [
          const Positioned.fill(
            child: RepaintBoundary(child: CustomPaint(painter: _GridPainter())),
          ),
          _ParallaxLayer(
            factor: 0.18,
            child: _Orb(
              color: AppColors.violet,
              diameter: w * 0.5,
              left: w * 0.58,
              top: -w * 0.1,
              opacity: 0.2,
            ),
          ),
          _ParallaxLayer(
            factor: 0.32,
            child: _Orb(
              color: AppColors.accent,
              diameter: w * 0.34,
              left: -w * 0.1,
              top: h * 0.5,
              opacity: 0.09,
            ),
          ),
          _ParallaxLayer(
            factor: 0.45,
            child: _Orb(
              color: AppColors.cyan,
              diameter: w * 0.4,
              left: w * 0.48,
              top: h * 1.3,
              opacity: 0.11,
            ),
          ),
        ],
      ),
    );
  }
}

/// Translates a cached layer by `-scrollOffset * factor`.
class _ParallaxLayer extends StatelessWidget {
  const _ParallaxLayer({required this.factor, required this.child});

  final double factor;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final sc = PortfolioController.to.scrollController;
    final motion = MotionController.to;
    final layer = RepaintBoundary(child: Stack(children: [child]));
    return Positioned.fill(
      child: AnimatedBuilder(
        animation: sc,
        child: layer,
        builder: (context, child) {
          final offset = sc.hasClients && motion.richEffects ? sc.offset : 0.0;
          return Transform.translate(
            offset: Offset(0, -offset * factor),
            child: child,
          );
        },
      ),
    );
  }
}

class _Orb extends StatelessWidget {
  const _Orb({
    required this.color,
    required this.diameter,
    required this.left,
    required this.top,
    required this.opacity,
  });

  final Color color;
  final double diameter;
  final double left;
  final double top;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: left,
      top: top,
      width: diameter,
      height: diameter,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              color.withValues(alpha: opacity),
              color.withValues(alpha: 0),
            ],
          ),
        ),
      ),
    );
  }
}

class _GridPainter extends CustomPainter {
  const _GridPainter();

  static const _cell = 64.0;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.025)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;
    final path = Path();
    for (double x = 0; x < size.width; x += _cell) {
      path
        ..moveTo(x, 0)
        ..lineTo(x, size.height);
    }
    for (double y = 0; y < size.height; y += _cell) {
      path
        ..moveTo(0, y)
        ..lineTo(size.width, y);
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_GridPainter old) => false;
}

/// Thin gradient bar at the very top showing reading progress. Listens to the
/// scroll controller directly, so only this tiny widget updates on scroll.
class ScrollProgressBar extends StatelessWidget {
  const ScrollProgressBar({super.key});

  @override
  Widget build(BuildContext context) {
    final page = PortfolioController.to;
    const bar = DecoratedBox(
      decoration: BoxDecoration(gradient: AppColors.heroGradient),
      child: SizedBox(height: 3, width: double.infinity),
    );
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: page.scrollController,
        child: bar,
        builder: (context, child) => Align(
          alignment: Alignment.centerLeft,
          child: FractionallySizedBox(
            widthFactor: page.scrollProgress,
            child: child,
          ),
        ),
      ),
    );
  }
}
