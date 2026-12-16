import 'package:flutter/material.dart';

import '../app/theme.dart';

/// Device bezel for screen recordings. Child is clipped to the screen.
class PhoneFrame extends StatelessWidget {
  const PhoneFrame({
    super.key,
    required this.child,
    this.width = 300,
    this.glowColor = AppColors.accent,
  });

  final Widget child;
  final double width;
  final Color glowColor;

  static const double aspect = 9 / 19.5;

  @override
  Widget build(BuildContext context) {
    final bezel = width * 0.035;
    final radius = width * 0.15;
    return SizedBox(
      width: width,
      child: AspectRatio(
        aspectRatio: aspect,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(radius),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF3A3F52), Color(0xFF14161F), Color(0xFF2B2F3E)],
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
                offset: Offset(0, 30),
              ),
            ],
          ),
          child: Padding(
            padding: EdgeInsets.all(bezel),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(radius - bezel),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ColoredBox(color: AppColors.background, child: child),
                  // Dynamic-island style camera cut-out.
                  Align(
                    alignment: Alignment.topCenter,
                    child: Padding(
                      padding: EdgeInsets.only(top: width * 0.03),
                      child: Container(
                        width: width * 0.28,
                        height: width * 0.075,
                        decoration: BoxDecoration(
                          color: Colors.black,
                          borderRadius: BorderRadius.circular(100),
                        ),
                      ),
                    ),
                  ),
                  // Subtle glass reflection.
                  IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: const Alignment(0.2, 0.2),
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
          ),
        ),
      ),
    );
  }
}
