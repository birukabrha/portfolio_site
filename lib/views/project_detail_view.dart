import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../app/theme.dart';
import '../controllers/portfolio_controller.dart';
import '../models/project.dart';
import '../utils/links.dart';
import '../utils/responsive.dart';
import '../widgets/common.dart';
import '../widgets/hover.dart';
import '../widgets/laptop_frame.dart';
import '../widgets/media_slot.dart';
import '../widgets/phone_frame.dart';
import '../widgets/reveal.dart';

/// `/project/:id` — full case study. Media and title fly in from the card
/// via Hero; everything else staggers in on mount.
class ProjectDetailView extends GetView<PortfolioController> {
  const ProjectDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    final project = controller.resolveProject(Get.parameters['id']);
    if (project == null) return const _NotFound();

    final desktop = context.isDesktopLayout;
    final mobile = context.isMobileLayout;

    final isLaptop = project.deviceFrame == DeviceFrame.laptop;
    final media = Hero(
      tag: project.heroMediaTag,
      child: isLaptop
          ? LaptopFrame(
              width: desktop ? 460 : (mobile ? 340 : 420),
              glowColor: project.accent,
              child: _media(project),
            )
          : mobile
              ? ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 300),
                  child: AspectRatio(
                    aspectRatio: PhoneFrame.aspect,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(28),
                      child: _media(project),
                    ),
                  ),
                )
              : PhoneFrame(
                  width: desktop ? 320 : 280,
                  glowColor: project.accent,
                  child: _media(project),
                ),
    );

    return Scaffold(
      body: Stack(
        children: [
          // Accent wash
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(-0.6, -1),
                  radius: 1.4,
                  colors: [
                    project.accent.withValues(alpha: 0.14),
                    AppColors.background,
                  ],
                ),
              ),
            ),
          ),
          SingleChildScrollView(
            child: ContentFrame(
              verticalPadding: 0,
              child: Padding(
                padding: EdgeInsets.only(top: mobile ? 96 : 120, bottom: 96),
                child: desktop
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          media,
                          const SizedBox(width: 72),
                          Expanded(child: _DetailBody(project: project)),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _DetailBody(project: project, headerOnly: true),
                          const SizedBox(height: 40),
                          Center(child: media),
                          const SizedBox(height: 48),
                          _DetailBody(project: project, bodyOnly: true),
                        ],
                      ),
              ),
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: ContentFrame(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: Row(
                  children: [
                    EnterOnMount(
                      offset: const Offset(-20, 0),
                      child: KineticButton(
                        id: 'detail-back',
                        label: 'Back',
                        icon: Icons.arrow_back_rounded,
                        style: KineticButtonStyle.ghost,
                        onTap: () => Get.key.currentState?.canPop() == true
                            ? Get.back()
                            : Get.offAllNamed('/'),
                      ),
                    ),
                    const Spacer(),
                    const MotionToggle(),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _media(Project p) => MediaSlot(
    media: p.media,
    accent: p.accent,
    icon: p.icon,
    title: p.title,
    logoAsset: p.logoAsset,
  );
}

class _DetailBody extends StatelessWidget {
  const _DetailBody({
    required this.project,
    this.headerOnly = false,
    this.bodyOnly = false,
  });

  final Project project;
  final bool headerOnly;
  final bool bodyOnly;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final mobile = context.isMobileLayout;
    var i = 0;
    Duration next() => Duration(milliseconds: 150 + 70 * i++);

    final header = <Widget>[
      EnterOnMount(
        delay: next(),
        child: Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            StatusBadge(status: project.status),
            for (final p in project.platforms) TagChip(p),
            if (project.year != null) TagChip(project.year!),
          ],
        ),
      ),
      const SizedBox(height: 20),
      Hero(
        tag: project.heroTitleTag,
        child: Material(
          type: MaterialType.transparency,
          child: Text(
            project.title,
            style: mobile ? text.displaySmall : text.displayMedium,
          ),
        ),
      ),
      const SizedBox(height: 12),
      EnterOnMount(
        delay: next(),
        child: Text(
          project.tagline,
          style: text.headlineSmall?.copyWith(color: AppColors.textSecondary),
        ),
      ),
      const SizedBox(height: 24),
      EnterOnMount(
        delay: next(),
        child: Text(
          project.summary,
          style: text.bodyLarge?.copyWith(fontSize: 17),
        ),
      ),
      const SizedBox(height: 28),
      EnterOnMount(
        delay: next(),
        child: Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            if (project.playStoreUrl != null)
              PlayStoreBadge(
                id: 'detail-play',
                onTap: () => openLink(project.playStoreUrl),
              ),
            if (project.githubUrl != null)
              KineticButton(
                id: 'detail-gh',
                label: 'View on GitHub',
                icon: Icons.code_rounded,
                style: project.isLive
                    ? KineticButtonStyle.outline
                    : KineticButtonStyle.primary,
                accent: project.isLive ? AppColors.accent : project.accent,
                onTap: () => openLink(project.githubUrl),
              ),
          ],
        ),
      ),
    ];

    final body = <Widget>[
      if (!bodyOnly) const SizedBox(height: 56),
      EnterOnMount(
        delay: next(),
        child: Text('Features', style: text.headlineMedium),
      ),
      const SizedBox(height: 20),
      for (final f in project.features)
        EnterOnMount(
          delay: next(),
          offset: const Offset(24, 0),
          child: _FeatureRow(feature: f, accent: project.accent),
        ),
      const SizedBox(height: 40),
      EnterOnMount(
        delay: next(),
        child: Text(
          'Architecture & problem solving',
          style: text.headlineMedium,
        ),
      ),
      const SizedBox(height: 20),
      for (final n in project.notes)
        EnterOnMount(
          delay: next(),
          child: Container(
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: 14),
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border(left: BorderSide(color: project.accent, width: 3)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(n.title, style: text.titleMedium),
                const SizedBox(height: 8),
                Text(n.body, style: text.bodyMedium),
              ],
            ),
          ),
        ),
      const SizedBox(height: 40),
      EnterOnMount(
        delay: next(),
        child: Text('Tech stack', style: text.headlineMedium),
      ),
      const SizedBox(height: 16),
      EnterOnMount(
        delay: next(),
        child: Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final t in project.techStack)
              TagChip(t, color: AppColors.textPrimary),
          ],
        ),
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [if (!bodyOnly) ...header, if (!headerOnly) ...body],
    );
  }
}

class _FeatureRow extends StatelessWidget {
  const _FeatureRow({required this.feature, required this.accent});

  final ProjectFeature feature;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return HoverBuilder(
      id: 'feature-${feature.title}',
      cursor: SystemMouseCursors.basic,
      builder: (context, hovered) => AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: hovered ? AppColors.surfaceRaised : AppColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: hovered ? accent.withValues(alpha: 0.4) : AppColors.border,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(feature.icon, color: accent, size: 20),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(feature.title, style: text.titleMedium),
                  const SizedBox(height: 4),
                  Text(feature.description, style: text.bodyMedium),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NotFound extends StatelessWidget {
  const _NotFound();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Project not found',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 20),
            KineticButton(
              id: 'nf-home',
              label: 'Back home',
              onTap: () => Get.offAllNamed('/'),
            ),
          ],
        ),
      ),
    );
  }
}
