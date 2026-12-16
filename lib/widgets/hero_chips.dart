import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../app/theme.dart';
import '../controllers/motion_controller.dart';
import 'phone_frame.dart';
import 'reveal.dart';

/// The chips orbiting the hero phone, as a standalone layer so the flying
/// phone overlay can paint them *above* the phone.
class HeroChips extends StatelessWidget {
  const HeroChips({super.key, required this.phoneWidth, this.scroll});

  final double phoneWidth;

  /// When given, the chips fade out as the page scrolls.
  final ScrollController? scroll;

  /// Hero phone width per layout (the hero reserves a slot this size).
  static const double desktopPhoneWidth = 270;
  static const double tabletPhoneWidth = 240;

  static Size sizeFor(double phoneWidth) =>
      Size(phoneWidth * 1.9, phoneWidth / PhoneFrame.aspect + 60);

  /// Fully gone after scrolling 30% of the viewport.
  static double fadeFor(ScrollController scroll) {
    if (!scroll.hasClients || !scroll.position.hasViewportDimension) return 1;
    final vh = scroll.position.viewportDimension;
    return (1 - scroll.offset / (vh * 0.3)).clamp(0.0, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    final motion = MotionController.to;
    final scroll = this.scroll;
    return EnterOnMount(
      delay: const Duration(milliseconds: 450),
      duration: const Duration(milliseconds: 1200),
      scaleFrom: 0.88,
      offset: const Offset(40, 20),
      child: SizedBox.fromSize(
        size: sizeFor(phoneWidth),
        child: AnimatedBuilder(
          animation: scroll == null
              ? motion.ambient
              : Listenable.merge([motion.ambient, scroll]),
          builder: (context, _) {
            final layer = HeroChipsLayer(
              phoneWidth: phoneWidth,
              t: motion.ambient.value * 2 * math.pi,
            );
            if (scroll == null) return layer;
            return Opacity(opacity: fadeFor(scroll), child: layer);
          },
        ),
      ),
    );
  }
}

/// The chips at ambient phase [t] (radians). Fills its parent.
class HeroChipsLayer extends StatelessWidget {
  const HeroChipsLayer({super.key, required this.phoneWidth, required this.t});

  final double phoneWidth;
  final double t;

  static const _chips = [
    RepaintBoundary(
      child: _FloatingChip(
        icon: Icons.forum_rounded,
        label: 'Real-time chat',
        color: AppColors.cyan,
      ),
    ),
    RepaintBoundary(
      child: _FloatingChip(
        icon: Icons.shop_rounded,
        label: 'Live on Google Play',
        color: AppColors.live,
      ),
    ),
    RepaintBoundary(
      child: _FloatingChip(
        icon: Icons.flutter_dash_rounded,
        label: 'Flutter · GetX',
        color: AppColors.violet,
      ),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final phoneHeight = phoneWidth / PhoneFrame.aspect;
    double float(double phase, double amp) => math.sin(t + phase) * amp;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          left: 0,
          top: phoneHeight * 0.18 + float(2, 14),
          child: _chips[0],
        ),
        Positioned(
          right: 0,
          top: phoneHeight * 0.42 + float(3.5, 12),
          child: _chips[1],
        ),
        Positioned(
          left: phoneWidth * 0.12,
          bottom: phoneHeight * 0.06 + float(5, 10),
          child: _chips[2],
        ),
      ],
    );
  }
}

class _FloatingChip extends StatelessWidget {
  const _FloatingChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surfaceRaised.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.35)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.4),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 8),
          Text(
            label,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
