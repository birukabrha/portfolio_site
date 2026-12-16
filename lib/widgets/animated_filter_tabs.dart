import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../app/theme.dart';
import '../controllers/motion_controller.dart';
import '../controllers/portfolio_controller.dart';
import '../models/project.dart';
import 'hover.dart';

/// Segmented filter with a spring-animated sliding indicator.
class AnimatedFilterTabs extends GetView<PortfolioController> {
  const AnimatedFilterTabs({super.key, this.expand = false});

  /// Stretch to full width (mobile).
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final motion = MotionController.to;
    const filters = ProjectFilter.values;
    const height = 46.0;

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(100),
        border: Border.all(color: AppColors.border),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          // On narrow screens tabs share the width equally; otherwise each tab
          // gets a fixed width so the indicator geometry stays simple.
          final tabWidth = expand && constraints.hasBoundedWidth
              ? constraints.maxWidth / filters.length
              : 176.0;

          return SizedBox(
            height: height,
            width: tabWidth * filters.length,
            child: Obx(() {
              final selected = controller.filter.value.index;
              return Stack(
                children: [
                  AnimatedPositioned(
                    duration: motion.reduceMotion.value
                        ? Duration.zero
                        : const Duration(milliseconds: 520),
                    // Slight overshoot gives the indicator a springy settle.
                    curve: Curves.easeOutBack,
                    left: selected * tabWidth,
                    top: 0,
                    bottom: 0,
                    width: tabWidth,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: AppColors.accent,
                        borderRadius: BorderRadius.circular(100),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.accent.withValues(alpha: 0.35),
                            blurRadius: 18,
                          ),
                        ],
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      for (final f in filters)
                        SizedBox(
                          width: tabWidth,
                          child: _Tab(
                            filter: f,
                            selected: f.index == selected,
                            count: controller.countFor(f),
                            compact: expand,
                            onTap: () => controller.setFilter(f),
                          ),
                        ),
                    ],
                  ),
                ],
              );
            }),
          );
        },
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({
    required this.filter,
    required this.selected,
    required this.count,
    required this.onTap,
    required this.compact,
  });

  final ProjectFilter filter;
  final bool selected;
  final int count;
  final VoidCallback onTap;
  final bool compact;

  String get _label => compact
      ? switch (filter) {
          ProjectFilter.all => 'All',
          ProjectFilter.live => 'Live',
          ProjectFilter.github => 'GitHub',
        }
      : filter.label;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      button: true,
      label: '${filter.label}, $count projects',
      child: HoverBuilder(
        id: 'filter-${filter.name}',
        onTap: onTap,
        builder: (context, hovered) {
          final color = selected
              ? AppColors.background
              : hovered
              ? AppColors.textPrimary
              : AppColors.textSecondary;
          return Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: AnimatedDefaultTextStyle(
                    duration: const Duration(milliseconds: 200),
                    style: TextStyle(
                      color: color,
                      fontWeight: FontWeight.w600,
                      fontSize: 13.5,
                    ),
                    child: Text(
                      _label,
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 1,
                  ),
                  decoration: BoxDecoration(
                    color: selected
                        ? AppColors.background.withValues(alpha: 0.15)
                        : AppColors.surfaceRaised,
                    borderRadius: BorderRadius.circular(100),
                  ),
                  child: Text(
                    '$count',
                    style: TextStyle(
                      color: color,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
