import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/motion_controller.dart';

/// Rebuilds [builder] with the current hover state (stored in
/// [MotionController.hoverOf], so this stays stateless).
class HoverBuilder extends StatelessWidget {
  const HoverBuilder({
    super.key,
    required this.id,
    required this.builder,
    this.onTap,
    this.cursor = SystemMouseCursors.click,
  });

  final String id;
  final Widget Function(BuildContext context, bool hovered) builder;
  final VoidCallback? onTap;
  final MouseCursor cursor;

  @override
  Widget build(BuildContext context) {
    final motion = MotionController.to;
    return MouseRegion(
      cursor: onTap != null ? cursor : MouseCursor.defer,
      onEnter: (_) => motion.hoverEnter(id),
      onExit: (_) => motion.hoverExit(id),
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Obx(() => builder(context, motion.isHovered(id))),
      ),
    );
  }
}

/// 3D tilt-towards-pointer + lift + glow, for project cards.
class TiltCard extends StatelessWidget {
  const TiltCard({
    super.key,
    required this.id,
    required this.child,
    this.onTap,
    this.maxTiltDegrees = 6,
    this.hoverScale = 1.02,
    this.glowColor,
    this.borderRadius = 24,
  });

  final String id;
  final Widget child;
  final VoidCallback? onTap;
  final double maxTiltDegrees;
  final double hoverScale;
  final Color? glowColor;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final motion = MotionController.to;
    return LayoutBuilder(
      builder: (context, constraints) {
        return MouseRegion(
          cursor: onTap != null ? SystemMouseCursors.click : MouseCursor.defer,
          onEnter: (_) => motion.hoverEnter(id),
          onExit: (_) => motion.hoverExit(id),
          onHover: (e) {
            final box = context.findRenderObject();
            if (box is RenderBox && box.hasSize) {
              motion.updateTilt(id, e.localPosition, box.size);
            }
          },
          child: GestureDetector(
            onTap: onTap,
            child: Obx(() {
              final reduced = motion.reduceMotion.value;
              final hovered = motion.isHovered(id);
              // Only the active card subscribes to pointer movement.
              final tilt = motion.richEffects
                  ? motion.tiltOf(id).value
                  : Offset.zero;
              final maxRad = maxTiltDegrees * math.pi / 180;

              return TweenAnimationBuilder<Offset>(
                tween: Tween(end: tilt),
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                builder: (context, t, child) {
                  final matrix = Matrix4.identity()
                    ..setEntry(3, 2, 0.0012)
                    ..rotateX(-t.dy * maxRad)
                    ..rotateY(t.dx * maxRad);
                  return Transform(
                    alignment: Alignment.center,
                    transform: matrix,
                    child: child,
                  );
                },
                child: AnimatedScale(
                  scale: hovered && !reduced ? hoverScale : 1,
                  duration: motion.dur(320),
                  curve: Curves.easeOutBack,
                  child: AnimatedContainer(
                    duration: motion.dur(320),
                    curve: Curves.easeOutCubic,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(borderRadius),
                      boxShadow: [
                        BoxShadow(
                          color: (glowColor ?? Colors.black).withValues(
                            alpha: hovered ? 0.28 : 0.0,
                          ),
                          blurRadius: hovered ? 28 : 0,
                          spreadRadius: hovered ? -8 : 0,
                          offset: Offset(0, hovered ? 22 : 0),
                        ),
                      ],
                    ),
                    child: child,
                  ),
                ),
              );
            }),
          ),
        );
      },
    );
  }
}
