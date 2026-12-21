import 'package:flutter/material.dart';

import '../app/theme.dart';

/// Laptop bezel for desktop/web screen recordings. Child is clipped to the screen.
class LaptopFrame extends StatelessWidget {
  const LaptopFrame({
    super.key,
    required this.child,
    this.width = 480,
    this.glowColor = AppColors.accent,
  });

  final Widget child;
  final double width;
  final Color glowColor;

  static const double aspect = 16 / 10;

  @override
  Widget build(BuildContext context) {
    final lidWidth = width * 0.90;
    final bezel = lidWidth * 0.022;
    final topBezel = lidWidth * 0.036;
    final lidRadius = lidWidth * 0.032;
    final baseHeight = width * 0.036;
    final notchWidth = width * 0.14;

    return SizedBox(
      width: width,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Screen lid
          SizedBox(
            width: lidWidth,
            child: AspectRatio(
              aspectRatio: aspect,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(lidRadius),
                    bottom: Radius.circular(lidRadius * 0.35),
                  ),
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFF3A3F52),
                      Color(0xFF14161F),
                      Color(0xFF2B2F3E),
                    ],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: glowColor.withValues(alpha: 0.18),
                      blurRadius: 36,
                      spreadRadius: 0,
                    ),
                    const BoxShadow(
                      color: Colors.black54,
                      blurRadius: 40,
                      offset: Offset(0, 24),
                    ),
                  ],
                ),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(bezel, topBezel, bezel, bezel),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(
                          (lidRadius - bezel).clamp(2.0, 20.0),
                        ),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            ColoredBox(color: AppColors.background, child: child),
                            // Subtle glass reflection.
                            IgnorePointer(
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: const Alignment(0.25, 0.25),
                                    colors: [
                                      Colors.white.withValues(alpha: 0.06),
                                      Colors.transparent,
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          // Laptop base / keyboard deck lip
          Container(
            width: width,
            height: baseHeight,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(baseHeight * 0.18),
                bottom: Radius.circular(baseHeight * 0.85),
              ),
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFF454B60),
                  Color(0xFF232734),
                  Color(0xFF151720),
                ],
              ),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black54,
                  blurRadius: 18,
                  offset: Offset(0, 8),
                ),
              ],
            ),
            child: Align(
              alignment: Alignment.topCenter,
              child: Container(
                width: notchWidth,
                height: baseHeight * 0.28,
                decoration: BoxDecoration(
                  color: const Color(0xFF14161F),
                  borderRadius: BorderRadius.vertical(
                    bottom: Radius.circular(baseHeight * 0.25),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
