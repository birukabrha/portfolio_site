import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/theme.dart';
import '../../controllers/motion_controller.dart';
import '../../controllers/portfolio_controller.dart';
import '../../models/section.dart';
import '../../utils/links.dart';
import '../../widgets/common.dart';
import '../../widgets/hover.dart';

/// Full-height slide-in menu for mobile, driven by
/// [PortfolioController.drawerOpen]. Links stagger in as it opens.
class MobileDrawer extends GetView<PortfolioController> {
  const MobileDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final motion = MotionController.to;
    return Obx(() {
      final open = controller.drawerOpen.value;
      final d = motion.dur(420);
      return IgnorePointer(
        ignoring: !open,
        child: Stack(
          children: [
            // Scrim
            Positioned.fill(
              child: GestureDetector(
                onTap: controller.closeDrawer,
                child: AnimatedOpacity(
                  opacity: open ? 1 : 0,
                  duration: d,
                  child: ColoredBox(color: Colors.black.withValues(alpha: 0.6)),
                ),
              ),
            ),
            // Panel
            Positioned(
              top: 0,
              bottom: 0,
              right: 0,
              width: MediaQuery.sizeOf(context).width * 0.84,
              child: AnimatedSlide(
                offset: Offset(open ? 0 : 1.05, 0),
                duration: d,
                curve: open
                    ? Curves.fastEaseInToSlowEaseOut
                    : Curves.easeInCubic,
                child: Material(
                  color: AppColors.surface,
                  child: SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(28, 88, 28, 28),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          for (final (i, s) in Section.values.indexed)
                            _DrawerLink(section: s, index: i, open: open),
                          const Spacer(),
                          const MotionToggle(showLabel: true),
                          const SizedBox(height: 20),
                          Row(
                            children: [
                              IconLink(
                                id: 'drawer-gh',
                                icon: Icons.code_rounded,
                                tooltip: 'GitHub',
                                onTap: () =>
                                    openLink(controller.profile.githubUrl),
                              ),
                              const SizedBox(width: 12),
                              IconLink(
                                id: 'drawer-play',
                                icon: Icons.shop_rounded,
                                tooltip: 'Google Play',
                                onTap: () =>
                                    openLink(controller.featured.playStoreUrl),
                              ),
                              const SizedBox(width: 12),
                              IconLink(
                                id: 'drawer-mail',
                                icon: Icons.alternate_email_rounded,
                                tooltip: 'Email',
                                onTap: () => openLink(
                                  'mailto:${controller.profile.email}',
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    });
  }
}

class _DrawerLink extends GetView<PortfolioController> {
  const _DrawerLink({
    required this.section,
    required this.index,
    required this.open,
  });

  final Section section;
  final int index;
  final bool open;

  @override
  Widget build(BuildContext context) {
    final motion = MotionController.to;
    // Staggered: each link starts a little later than the previous one.
    final delay = 80 + index * 55;
    return AnimatedSlide(
      offset: Offset(open ? 0 : 0.3, 0),
      duration: motion.dur(420 + delay),
      curve: Interval(
        open ? delay / (420 + delay) : 0,
        1,
        curve: Curves.easeOutCubic,
      ),
      child: AnimatedOpacity(
        opacity: open ? 1 : 0,
        duration: motion.dur(420 + delay),
        curve: Interval(open ? delay / (420 + delay) : 0, 1),
        child: HoverBuilder(
          id: 'drawer-${section.name}',
          onTap: () => controller.scrollToSection(section),
          builder: (context, hovered) {
            final active = controller.activeSection.value == section;
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Row(
                children: [
                  Text(
                    '0${index + 1}',
                    style: const TextStyle(
                      color: AppColors.accent,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      section.label,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(
                            color: active || hovered
                                ? AppColors.textPrimary
                                : AppColors.textSecondary,
                          ),
                    ),
                  ),
                  AnimatedOpacity(
                    opacity: active ? 1 : 0,
                    duration: motion.dur(200),
                    child: const Icon(
                      Icons.arrow_forward_rounded,
                      color: AppColors.accent,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
