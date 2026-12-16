import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/theme.dart';
import '../../controllers/portfolio_controller.dart';
import '../../models/profile.dart';
import '../../utils/responsive.dart';
import '../../widgets/common.dart';
import '../../widgets/hover.dart';
import '../../widgets/reveal.dart';

class AboutSection extends GetView<PortfolioController> {
  const AboutSection({super.key});

  @override
  Widget build(BuildContext context) {
    final profile = controller.profile;
    final text = Theme.of(context).textTheme;
    final mobile = context.isMobileLayout;

    return ContentFrame(
      verticalPadding: mobile ? 72 : 120,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(
            id: 'about',
            index: '03',
            eyebrow: 'About',
            title: 'Small utilities to\nreal-time systems.',
          ),
          const SizedBox(height: 32),
          Reveal(
            id: 'about-body',
            delay: const Duration(milliseconds: 120),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: Text(
                profile.about,
                style: text.bodyLarge?.copyWith(fontSize: 18),
              ),
            ),
          ),
          const SizedBox(height: 56),
          LayoutBuilder(
            builder: (context, c) {
              final columns = c.maxWidth >= 1000
                  ? 4
                  : (c.maxWidth >= 560 ? 2 : 1);
              const gap = 16.0;
              final w = (c.maxWidth - gap * (columns - 1)) / columns;
              return Wrap(
                spacing: gap,
                runSpacing: gap,
                children: [
                  for (final (i, g) in profile.skills.indexed)
                    SizedBox(
                      width: w,
                      child: Reveal(
                        id: 'skill-$i',
                        delay: Duration(milliseconds: 90 * i),
                        scaleFrom: 0.94,
                        child: _SkillCard(group: g, index: i),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _SkillCard extends StatelessWidget {
  const _SkillCard({required this.group, required this.index});

  final SkillGroup group;
  final int index;

  static const _accents = [
    AppColors.accent,
    AppColors.cyan,
    AppColors.violet,
    AppColors.coral,
  ];

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final accent = _accents[index % _accents.length];
    return TiltCard(
      id: 'skill-card-$index',
      glowColor: accent,
      maxTiltDegrees: 5,
      child: Container(
        padding: const EdgeInsets.all(24),
        constraints: const BoxConstraints(minHeight: 250),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(group.icon, color: accent),
            ),
            const SizedBox(height: 18),
            Text(group.title, style: text.titleLarge),
            const SizedBox(height: 14),
            for (final item in group.items)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Container(
                      width: 5,
                      height: 5,
                      decoration: BoxDecoration(
                        color: accent,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(child: Text(item, style: text.bodyMedium)),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
