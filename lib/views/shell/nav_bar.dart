import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/theme.dart';
import '../../controllers/motion_controller.dart';
import '../../controllers/portfolio_controller.dart';
import '../../models/section.dart';
import '../../utils/links.dart';
import '../../utils/responsive.dart';
import '../../widgets/ba_logo.dart';
import '../../widgets/common.dart';
import '../../widgets/hover.dart';
import '../../widgets/reveal.dart';

/// Floating top bar: inline links on tablet/desktop, burger on mobile.
/// Gains a frosted backdrop once the page scrolls.
class NavBar extends GetView<PortfolioController> {
  const NavBar({super.key});

  @override
  Widget build(BuildContext context) {
    final motion = MotionController.to;
    final mobile = context.isMobileLayout;

    return EnterOnMount(
      offset: const Offset(0, -24),
      duration: const Duration(milliseconds: 700),
      child: Obx(() {
        final scrolled = controller.isScrolled.value;
        // A near-opaque fill instead of a BackdropFilter blur: blurring the
        // page behind the bar on every scroll frame is very costly on web.
        return AnimatedContainer(
          duration: motion.dur(300),
          decoration: BoxDecoration(
            color: scrolled
                ? AppColors.background.withValues(alpha: 0.94)
                : Colors.transparent,
            border: Border(
              bottom: BorderSide(
                color: scrolled ? AppColors.border : Colors.transparent,
              ),
            ),
          ),
          child: ContentFrame(
            child: AnimatedPadding(
              duration: motion.dur(300),
              curve: Curves.easeOutCubic,
              padding: EdgeInsets.symmetric(vertical: scrolled ? 12 : 22),
              child: Row(
                children: [
                  _Logo(onTap: () => controller.scrollToSection(Section.home)),
                  const Spacer(),
                  if (!mobile) ...[
                    for (final s in Section.values.skip(1))
                      _NavLink(section: s, compact: context.isTabletLayout),
                    const SizedBox(width: 12),
                    const MotionToggle(),
                    if (context.isDesktopLayout) ...[
                      const SizedBox(width: 12),
                      KineticButton(
                        id: 'nav-github',
                        label: 'GitHub',
                        icon: Icons.code_rounded,
                        style: KineticButtonStyle.outline,
                        onTap: () => openLink(controller.profile.githubUrl),
                      ),
                    ],
                  ] else ...[
                    const MotionToggle(),
                    const SizedBox(width: 8),
                    _Burger(
                      open: controller.drawerOpen.value,
                      onTap: controller.toggleDrawer,
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      }),
    );
  }
}

class _Logo extends StatelessWidget {
  const _Logo({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final profile = PortfolioController.to.profile;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // The BA monogram redraws its stroke on hover.
        InteractiveBaLogo(id: 'nav-logo', size: 42, onTap: onTap),
        if (context.screenWidth > 380) ...[
          const SizedBox(width: 10),
          GestureDetector(
            onTap: onTap,
            child: Text(
              profile.name,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(letterSpacing: -0.2),
            ),
          ),
        ],
      ],
    );
  }
}

class _NavLink extends GetView<PortfolioController> {
  const _NavLink({required this.section, this.compact = false});

  final Section section;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final motion = MotionController.to;
    return HoverBuilder(
      id: 'nav-${section.name}',
      onTap: () => controller.scrollToSection(section),
      builder: (context, hovered) {
        final active = controller.activeSection.value == section;
        return Padding(
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 10 : 14,
            vertical: 8,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedDefaultTextStyle(
                duration: motion.dur(200),
                style: TextStyle(
                  color: active || hovered
                      ? AppColors.textPrimary
                      : AppColors.textSecondary,
                  fontWeight: active ? FontWeight.w600 : FontWeight.w500,
                  fontSize: 14,
                ),
                child: Text(section.label),
              ),
              const SizedBox(height: 6),
              // Underline grows from the centre when active / hovered.
              AnimatedContainer(
                duration: motion.dur(320),
                curve: Curves.easeOutCubic,
                height: 2,
                width: active ? 22 : (hovered ? 10 : 0),
                decoration: BoxDecoration(
                  color: AppColors.accent,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Burger that morphs into an X.
class _Burger extends StatelessWidget {
  const _Burger({required this.open, required this.onTap});

  final bool open;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final d = MotionController.to.dur(320);
    const curve = Curves.easeOutCubic;
    Widget bar({
      required double angle,
      required double dy,
      double opacity = 1,
      double width = 22,
    }) {
      return AnimatedSlide(
        offset: Offset(0, open ? dy : 0),
        duration: d,
        curve: curve,
        child: AnimatedRotation(
          turns: open ? angle : 0,
          duration: d,
          curve: curve,
          child: AnimatedOpacity(
            opacity: opacity,
            duration: d,
            child: Container(
              width: width,
              height: 2,
              decoration: BoxDecoration(
                color: AppColors.textPrimary,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
        ),
      );
    }

    return Semantics(
      button: true,
      label: open ? 'Close menu' : 'Open menu',
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.surfaceRaised,
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              bar(angle: 0.125, dy: 3.5),
              const SizedBox(height: 5),
              bar(angle: 0, dy: 0, opacity: open ? 0 : 1, width: 16),
              const SizedBox(height: 5),
              bar(angle: -0.125, dy: -3.5),
            ],
          ),
        ),
      ),
    );
  }
}
