import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/theme.dart';
import '../../controllers/motion_controller.dart';
import '../../controllers/portfolio_controller.dart';
import '../../models/project.dart';
import '../../utils/links.dart';
import '../../utils/responsive.dart';
import '../../widgets/common.dart';
import '../../widgets/hover.dart';
import '../../widgets/media_slot.dart';
import '../../widgets/phone_frame.dart';
import '../../widgets/reveal.dart';

/// Flagship: the Lost & Found app that's live on Google Play.
///
/// An auto-advancing "feature tour" drives the phone screen; clicking a
/// stage pins it (state lives in [PortfolioController.showcaseStage]).
class FeaturedAppSection extends GetView<PortfolioController> {
  const FeaturedAppSection({super.key});

  @override
  Widget build(BuildContext context) {
    final app = controller.featured;
    final desktop = context.isDesktopLayout;
    final mobile = context.isMobileLayout;

    final device = Reveal(
      id: 'featured-device',
      scaleFrom: 0.92,
      duration: const Duration(milliseconds: 1000),
      offset: const Offset(0, 60),
      child: _ShowcaseDevice(
        project: app,
        framed: !mobile,
        width: desktop ? 320 : 280,
      ),
    );

    final details = _FeaturedDetails(project: app);

    return ContentFrame(
      verticalPadding: mobile ? 72 : 120,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            id: 'featured',
            index: '01',
            eyebrow: 'Featured · Live app',
            title: app.title,
            subtitle: app.tagline,
          ),
          SizedBox(height: mobile ? 40 : 64),
          if (desktop)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                device,
                const SizedBox(width: 72),
                Expanded(child: details),
              ],
            )
          else ...[
            Center(child: device),
            const SizedBox(height: 48),
            details,
          ],
          SizedBox(height: mobile ? 56 : 88),
          _TechNotes(project: app),
        ],
      ),
    );
  }
}

class _ShowcaseDevice extends GetView<PortfolioController> {
  const _ShowcaseDevice({
    required this.project,
    required this.framed,
    required this.width,
  });

  final Project project;
  final bool framed;
  final double width;

  @override
  Widget build(BuildContext context) {
    final motion = MotionController.to;

    // Real recording wins; otherwise a mock screen that follows the tour.
    final Widget screen = project.media.hasMedia
        ? MediaSlot(
            media: project.media,
            accent: project.accent,
            icon: project.icon,
            title: project.title,
          )
        : Obx(() {
            final stage = controller.showcaseStage.value;
            final feature = project.features[stage % project.features.length];
            return AnimatedSwitcher(
              duration: motion.dur(550),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              transitionBuilder: (child, anim) => FadeTransition(
                opacity: anim,
                child: SlideTransition(
                  position: Tween(
                    begin: const Offset(0.15, 0),
                    end: Offset.zero,
                  ).animate(anim),
                  child: child,
                ),
              ),
              child: MockScreen(
                key: ValueKey(stage),
                accent: project.accent,
                icon: feature.icon,
                title: feature.title,
                subtitle: 'Add your screen recording in portfolio_data.dart',
              ),
            );
          });

    if (framed) {
      return PhoneFrame(width: width, glowColor: project.accent, child: screen);
    }

    // Mobile: no bezel, just a rounded media card.
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 320),
      child: AspectRatio(
        aspectRatio: PhoneFrame.aspect,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: DecoratedBox(
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.border),
            ),
            child: screen,
          ),
        ),
      ),
    );
  }
}

class _FeaturedDetails extends GetView<PortfolioController> {
  const _FeaturedDetails({required this.project});

  final Project project;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Reveal(
          id: 'featured-badges',
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              StatusBadge(status: project.status),
              for (final p in project.platforms) TagChip(p),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Reveal(
          id: 'featured-summary',
          delay: const Duration(milliseconds: 80),
          child: Text(
            project.summary,
            style: text.bodyLarge?.copyWith(fontSize: 17),
          ),
        ),
        const SizedBox(height: 32),
        Reveal(
          id: 'featured-tour-label',
          delay: const Duration(milliseconds: 120),
          child: Row(
            children: [
              Text(
                'FEATURE TOUR',
                style: text.labelLarge?.copyWith(
                  color: AppColors.textMuted,
                  letterSpacing: 2,
                ),
              ),
              const Spacer(),
              Obx(
                () => AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: controller.showcaseAutoPlay.value
                      ? const SizedBox.shrink()
                      : TextButton.icon(
                          onPressed: controller.resumeShowcase,
                          icon: const Icon(Icons.play_arrow_rounded, size: 18),
                          label: const Text('Auto-play'),
                        ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        for (final (i, f) in project.features.indexed)
          Reveal(
            id: 'featured-stage-$i',
            delay: Duration(milliseconds: 160 + i * 80),
            offset: const Offset(32, 0),
            child: _StageTile(index: i, feature: f, accent: project.accent),
          ),
        const SizedBox(height: 32),
        Reveal(
          id: 'featured-ctas',
          delay: const Duration(milliseconds: 200),
          child: Wrap(
            spacing: 12,
            runSpacing: 12,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              PlayStoreBadge(
                id: 'featured-play',
                onTap: () => openLink(project.playStoreUrl),
              ),
              KineticButton(
                id: 'featured-case',
                label: 'Full case study',
                style: KineticButtonStyle.outline,
                trailingArrow: true,
                onTap: () => controller.openProject(project),
              ),
              if (project.githubUrl != null)
                KineticButton(
                  id: 'featured-gh',
                  label: 'Source',
                  icon: Icons.code_rounded,
                  style: KineticButtonStyle.ghost,
                  onTap: () => openLink(project.githubUrl),
                ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Reveal(
          id: 'featured-stack',
          delay: const Duration(milliseconds: 240),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final t in project.techStack)
                TagChip(t, color: AppColors.textPrimary),
            ],
          ),
        ),
      ],
    );
  }
}

/// One step of the feature tour. The active one expands, glows and shows a
/// progress bar counting down to the next auto-advance.
class _StageTile extends GetView<PortfolioController> {
  const _StageTile({
    required this.index,
    required this.feature,
    required this.accent,
  });

  final int index;
  final ProjectFeature feature;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final motion = MotionController.to;
    final text = Theme.of(context).textTheme;

    return HoverBuilder(
      id: 'stage-$index',
      onTap: () => controller.selectShowcaseStage(index),
      builder: (context, hovered) {
        final active = controller.showcaseStage.value == index;
        // The countdown bar only exists while the tour is actually running.
        final autoPlay =
            controller.showcaseAutoPlay.value &&
            controller.featuredInView.value &&
            !motion.reduceMotion.value;
        return AnimatedContainer(
          duration: motion.dur(380),
          curve: Curves.easeOutCubic,
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: active
                ? accent.withValues(alpha: 0.07)
                : hovered
                ? AppColors.surfaceRaised
                : AppColors.surface.withValues(alpha: 0.6),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: active ? accent.withValues(alpha: 0.5) : AppColors.border,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  AnimatedContainer(
                    duration: motion.dur(380),
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: active ? accent : AppColors.surfaceRaised,
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Icon(
                      feature.icon,
                      size: 19,
                      color: active
                          ? AppColors.background
                          : AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      feature.title,
                      style: text.titleMedium?.copyWith(
                        color: active
                            ? AppColors.textPrimary
                            : AppColors.textSecondary,
                      ),
                    ),
                  ),
                  AnimatedRotation(
                    turns: active ? 0.25 : 0,
                    duration: motion.dur(300),
                    child: Icon(
                      Icons.chevron_right_rounded,
                      color: active ? accent : AppColors.textMuted,
                    ),
                  ),
                ],
              ),
              AnimatedSize(
                duration: motion.dur(380),
                curve: Curves.easeOutCubic,
                alignment: Alignment.topCenter,
                child: active
                    ? Padding(
                        padding: const EdgeInsets.only(top: 12, left: 52),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(feature.description, style: text.bodyMedium),
                            if (autoPlay) ...[
                              const SizedBox(height: 14),
                              // Keyed by index so it restarts each time this stage activates.
                              TweenAnimationBuilder<double>(
                                key: ValueKey(
                                  'progress-$index-${controller.showcaseStage.value}',
                                ),
                                tween: Tween(begin: 0, end: 1),
                                duration: PortfolioController.showcaseInterval,
                                builder: (_, v, _) => ClipRRect(
                                  borderRadius: BorderRadius.circular(2),
                                  child: LinearProgressIndicator(
                                    value: v,
                                    minHeight: 2,
                                    color: accent,
                                    backgroundColor: AppColors.border,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      )
                    : const SizedBox(width: double.infinity),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _TechNotes extends StatelessWidget {
  const _TechNotes({required this.project});

  final Project project;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return LayoutBuilder(
      builder: (context, c) {
        final columns = c.maxWidth > 900 ? 3 : (c.maxWidth > 560 ? 2 : 1);
        const gap = 16.0;
        final w = (c.maxWidth - gap * (columns - 1)) / columns;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Reveal(
              id: 'notes-title',
              child: Text('Under the hood', style: text.headlineMedium),
            ),
            const SizedBox(height: 24),
            Wrap(
              spacing: gap,
              runSpacing: gap,
              children: [
                for (final (i, note) in project.notes.indexed)
                  SizedBox(
                    width: w,
                    child: Reveal(
                      id: 'note-$i',
                      delay: Duration(milliseconds: i * 110),
                      child: TiltCard(
                        id: 'note-card-$i',
                        maxTiltDegrees: 4,
                        glowColor: project.accent,
                        child: _NoteCard(note: note, accent: project.accent),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _NoteCard extends StatelessWidget {
  const _NoteCard({required this.note, required this.accent});

  final TechNote note;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(note.icon ?? Icons.lightbulb_rounded, color: accent, size: 26),
          const SizedBox(height: 16),
          Text(note.title, style: text.titleLarge),
          const SizedBox(height: 10),
          Text(note.body, style: text.bodyMedium),
        ],
      ),
    );
  }
}
