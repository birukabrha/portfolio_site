import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/theme.dart';
import '../../controllers/motion_controller.dart';
import '../../controllers/portfolio_controller.dart';
import '../../models/project.dart';
import '../../utils/links.dart';
import '../../utils/responsive.dart';
import '../../widgets/animated_filter_tabs.dart';
import '../../widgets/common.dart';
import '../../widgets/hover.dart';
import '../../widgets/laptop_frame.dart';
import '../../widgets/media_slot.dart';
import '../../widgets/reveal.dart';

/// Filterable project grid. Changing the filter cross-fades the grid and
/// re-staggers the cards in.
class ProjectsSection extends GetView<PortfolioController> {
  const ProjectsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final mobile = context.isMobileLayout;
    final motion = MotionController.to;

    return ContentFrame(
      verticalPadding: mobile ? 72 : 120,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            id: 'projects',
            index: '02',
            eyebrow: 'Projects',
            title: 'Things I\'ve built',
            subtitle:
                'From a production app on Google Play to unreleased experiments on '
                'GitHub — each one taught me something about building apps people enjoy.',
          ),
          const SizedBox(height: 40),
          Reveal(
            id: 'projects-filter',
            delay: const Duration(milliseconds: 150),
            child: mobile
                ? const AnimatedFilterTabs(expand: true)
                : const Align(
                    alignment: Alignment.centerLeft,
                    child: AnimatedFilterTabs(),
                  ),
          ),
          const SizedBox(height: 32),
          Reveal(
            id: 'projects-grid',
            delay: const Duration(milliseconds: 200),
            child: LayoutBuilder(
              builder: (context, c) {
                final columns = c.maxWidth >= 1000
                    ? 3
                    : (c.maxWidth >= 600 ? 2 : 1);
                const gap = 20.0;
                final cardWidth = (c.maxWidth - gap * (columns - 1)) / columns;

                return Obx(() {
                  final filter = controller.filter.value;
                  final items = controller.filteredProjects;
                  return AnimatedSize(
                    duration: motion.dur(450),
                    curve: Curves.easeOutCubic,
                    alignment: Alignment.topCenter,
                    child: AnimatedSwitcher(
                      duration: motion.dur(380),
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: Curves.easeInCubic,
                      layoutBuilder: (current, previous) => Stack(
                        alignment: Alignment.topLeft,
                        children: [...previous, ?current],
                      ),
                      transitionBuilder: (child, anim) => FadeTransition(
                        opacity: anim,
                        child: ScaleTransition(
                          scale: Tween(begin: 0.98, end: 1.0).animate(anim),
                          alignment: Alignment.topCenter,
                          child: child,
                        ),
                      ),
                      child: Wrap(
                        key: ValueKey(filter),
                        spacing: gap,
                        runSpacing: gap,
                        children: [
                          for (final (i, p) in items.indexed)
                            SizedBox(
                              width: cardWidth,
                              child: EnterOnMount(
                                key: ValueKey('${filter.name}-${p.id}'),
                                delay: Duration(milliseconds: 60 * i),
                                duration: const Duration(milliseconds: 650),
                                offset: const Offset(0, 40),
                                scaleFrom: 0.96,
                                child: ProjectCard(project: p),
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                });
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Interactive project card: 3D tilt on hover, hero transition into the
/// detail page, inline expandable feature list.
class ProjectCard extends GetView<PortfolioController> {
  const ProjectCard({super.key, required this.project});

  final Project project;

  @override
  Widget build(BuildContext context) {
    final motion = MotionController.to;
    final text = Theme.of(context).textTheme;
    final cardId = 'card-${project.id}';

    return TiltCard(
      id: cardId,
      glowColor: project.accent,
      onTap: () => controller.openProject(project),
      child: Obx(() {
        final hovered = motion.isHovered(cardId);
        final expanded = controller.expandedCards.contains(project.id);
        return AnimatedContainer(
          duration: motion.dur(300),
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: hovered
                  ? project.accent.withValues(alpha: 0.55)
                  : AppColors.border,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _CardMedia(project: project, hovered: hovered),
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 20, 22, 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Hero(
                            tag: project.heroTitleTag,
                            child: Material(
                              type: MaterialType.transparency,
                              child: Text(
                                project.title,
                                style: text.headlineSmall,
                              ),
                            ),
                          ),
                        ),
                        if (project.year != null)
                          Text(
                            project.year!,
                            style: text.bodyMedium?.copyWith(
                              color: AppColors.textMuted,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      project.tagline,
                      style: text.bodyMedium,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [for (final p in project.platforms) TagChip(p)],
                    ),
                    // Inline feature list.
                    AnimatedSize(
                      duration: motion.dur(350),
                      curve: Curves.easeOutCubic,
                      alignment: Alignment.topCenter,
                      child: expanded
                          ? Padding(
                              padding: const EdgeInsets.only(top: 16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  for (final (i, f) in project.features.indexed)
                                    EnterOnMount(
                                      delay: Duration(milliseconds: 50 * i),
                                      duration: const Duration(
                                        milliseconds: 350,
                                      ),
                                      offset: const Offset(-12, 0),
                                      child: Padding(
                                        padding: const EdgeInsets.only(
                                          bottom: 8,
                                        ),
                                        child: Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Icon(
                                              f.icon,
                                              size: 16,
                                              color: project.accent,
                                            ),
                                            const SizedBox(width: 10),
                                            Expanded(
                                              child: Text.rich(
                                                TextSpan(
                                                  children: [
                                                    TextSpan(
                                                      text: '${f.title}  ',
                                                      style: const TextStyle(
                                                        color: AppColors
                                                            .textPrimary,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                      ),
                                                    ),
                                                    TextSpan(
                                                      text: f.description,
                                                    ),
                                                  ],
                                                ),
                                                style: text.bodyMedium
                                                    ?.copyWith(fontSize: 13),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            )
                          : const SizedBox(width: double.infinity),
                    ),
                    const SizedBox(height: 14),
                    const Divider(color: AppColors.border, height: 1),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        TextButton.icon(
                          onPressed: () =>
                              controller.toggleExpanded(project.id),
                          style: TextButton.styleFrom(
                            foregroundColor: AppColors.textSecondary,
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                          ),
                          icon: AnimatedRotation(
                            turns: expanded ? 0.5 : 0,
                            duration: motion.dur(300),
                            child: const Icon(
                              Icons.expand_more_rounded,
                              size: 18,
                            ),
                          ),
                          label: Text(expanded ? 'Less' : 'Features'),
                        ),
                        const Spacer(),
                        if (project.playStoreUrl != null)
                          IconButton(
                            tooltip: 'Google Play',
                            onPressed: () => openLink(project.playStoreUrl),
                            icon: const Icon(Icons.shop_rounded, size: 20),
                            color: AppColors.live,
                          ),
                        if (project.githubUrl != null)
                          IconButton(
                            tooltip: 'GitHub repository',
                            onPressed: () => openLink(project.githubUrl),
                            icon: const Icon(Icons.code_rounded, size: 20),
                            color: AppColors.textSecondary,
                          ),
                        const SizedBox(width: 4),
                        AnimatedSlide(
                          offset: Offset(
                            hovered && !motion.reduceMotion.value ? 0.15 : 0,
                            0,
                          ),
                          duration: motion.dur(250),
                          curve: Curves.easeOutBack,
                          child: Icon(
                            Icons.arrow_forward_rounded,
                            color: hovered
                                ? project.accent
                                : AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}

/// Top of the card: accent gradient stage with a phone "peeking" up from the
/// bottom edge. The phone rises a little on hover.
class _CardMedia extends StatelessWidget {
  const _CardMedia({required this.project, required this.hovered});

  final Project project;
  final bool hovered;

  @override
  Widget build(BuildContext context) {
    final motion = MotionController.to;
    return SizedBox(
      height: 210,
      child: Stack(
        clipBehavior: Clip.hardEdge,
        children: [
          Positioned.fill(
            child: AnimatedContainer(
              duration: motion.dur(400),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    project.accent.withValues(alpha: hovered ? 0.30 : 0.18),
                    AppColors.surface,
                  ],
                ),
              ),
            ),
          ),
          // Big faint icon for texture.
          Positioned(
            right: -20,
            top: -10,
            child: AnimatedRotation(
              turns: hovered && !motion.reduceMotion.value ? 0.03 : 0,
              duration: motion.dur(500),
              curve: Curves.easeOutBack,
              child: Icon(
                project.icon,
                size: 150,
                color: project.accent.withValues(alpha: 0.08),
              ),
            ),
          ),
          Builder(
            builder: (context) {
              final isLaptop = project.deviceFrame == DeviceFrame.laptop;
              final mediaSlot = MediaSlot(
                media: project.media,
                accent: project.accent,
                icon: project.icon,
                title: project.title,
                logoAsset: project.logoAsset,
                preview: true,
              );
              final rise = hovered && !motion.reduceMotion.value;
              return AnimatedPositioned(
                duration: motion.dur(450),
                curve: Curves.easeOutBack,
                left: 0,
                right: 0,
                // Only the top of the phone peeks out; laptops sit near the
                // bottom edge. Both rise on hover.
                bottom: isLaptop ? (rise ? 6 : -10) : (rise ? -120 : -150),
                child: Center(
                  child: Hero(
                    tag: project.heroMediaTag,
                    child: isLaptop
                        ? LaptopFrame(
                            width: 248,
                            glowColor: project.accent,
                            child: mediaSlot,
                          )
                        : Container(
                            width: 150,
                            height: 300,
                            decoration: BoxDecoration(
                              color: AppColors.background,
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(
                                color: AppColors.border,
                                width: 4,
                              ),
                              boxShadow: const [
                                BoxShadow(
                                  color: Colors.black54,
                                  blurRadius: 24,
                                  offset: Offset(0, -4),
                                ),
                              ],
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: mediaSlot,
                          ),
                  ),
                ),
              );
            },
          ),
          Positioned(
            left: 16,
            top: 16,
            child: StatusBadge(status: project.status, compact: true),
          ),
        ],
      ),
    );
  }
}
