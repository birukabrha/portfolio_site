import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/theme.dart';
import '../../controllers/motion_controller.dart';
import '../../controllers/portfolio_controller.dart';
import '../../models/section.dart';
import '../../utils/links.dart';
import '../../utils/responsive.dart';
import '../../widgets/common.dart';
import '../../widgets/reveal.dart';

class ContactSection extends GetView<PortfolioController> {
  const ContactSection({super.key});

  @override
  Widget build(BuildContext context) {
    final profile = controller.profile;
    final text = Theme.of(context).textTheme;
    final mobile = context.isMobileLayout;
    final motion = MotionController.to;

    return ContentFrame(
      verticalPadding: mobile ? 72 : 120,
      child: Column(
        children: [
          Reveal(
            id: 'contact-card',
            scaleFrom: 0.94,
            duration: const Duration(milliseconds: 900),
            child: Container(
              width: double.infinity,
              alignment: Alignment.center,
              padding: EdgeInsets.symmetric(
                horizontal: mobile ? 24 : 64,
                vertical: mobile ? 48 : 80,
              ),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(32),
                border: Border.all(color: AppColors.border),
                color: AppColors.surface,
              ),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.topCenter,
                children: [
                  // Slowly drifting accent glow; overshoots the content and is
                  // clipped by the card's rounded edge.
                  Positioned(
                    left: -600,
                    right: -600,
                    top: -120,
                    bottom: -120,
                    child: IgnorePointer(
                      child: AnimatedBuilder(
                        animation: motion.ambient,
                        builder: (_, _) => DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: RadialGradient(
                              center: Alignment(
                                -0.6 + 1.2 * motion.ambient.value,
                                -1,
                              ),
                              radius: 1.1,
                              colors: [
                                AppColors.accent.withValues(alpha: 0.12),
                                Colors.transparent,
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Column(
                    children: [
                      Text(
                        '04  ·  CONTACT',
                        style: text.labelLarge?.copyWith(
                          color: AppColors.accent,
                          letterSpacing: 2.2,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text.rich(
                        TextSpan(
                          children: [
                            const TextSpan(text: 'Have an idea?\n'),
                            WidgetSpan(
                              alignment: PlaceholderAlignment.baseline,
                              baseline: TextBaseline.alphabetic,
                              child: GradientText(
                                "Let's build it.",
                                style: mobile
                                    ? text.displaySmall
                                    : text.displayMedium,
                                animate: true,
                              ),
                            ),
                          ],
                        ),
                        textAlign: TextAlign.center,
                        style: mobile ? text.displaySmall : text.displayMedium,
                      ),
                      const SizedBox(height: 20),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 520),
                        child: Text(
                          'Open to freelance work, full-time roles and interesting '
                          'collaborations. I usually reply within a day.',
                          textAlign: TextAlign.center,
                          style: text.bodyLarge,
                        ),
                      ),
                      const SizedBox(height: 36),
                      Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 12,
                        runSpacing: 12,
                        children: [
                          KineticButton(
                            id: 'contact-mail',
                            label: profile.email,
                            icon: Icons.alternate_email_rounded,
                            onTap: () => openLink('mailto:${profile.email}'),
                          ),
                          if (profile.linkedinUrl != null)
                            KineticButton(
                              id: 'contact-linkedin',
                              label: 'LinkedIn',
                              icon: Icons.work_outline_rounded,
                              style: KineticButtonStyle.outline,
                              onTap: () => openLink(profile.linkedinUrl),
                            ),
                          KineticButton(
                            id: 'contact-gh',
                            label: 'GitHub',
                            icon: Icons.code_rounded,
                            style: KineticButtonStyle.outline,
                            onTap: () => openLink(profile.githubUrl),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 64),
          const _Footer(),
        ],
      ),
    );
  }
}

class _Footer extends GetView<PortfolioController> {
  const _Footer();

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final profile = controller.profile;
    final items = [
      Text(
        '© ${DateTime.now().year} ${profile.name} · Built with Flutter Web & GetX',
        style: text.bodyMedium?.copyWith(
          color: AppColors.textMuted,
          fontSize: 13,
        ),
      ),
      TextButton.icon(
        onPressed: () => controller.scrollToSection(Section.home),
        icon: const Icon(Icons.arrow_upward_rounded, size: 16),
        label: const Text('Back to top'),
        style: TextButton.styleFrom(foregroundColor: AppColors.textSecondary),
      ),
    ];
    return context.isMobileLayout
        ? Column(children: [items[1], const SizedBox(height: 8), items[0]])
        : Row(
            children: [
              Expanded(child: items[0]),
              items[1],
            ],
          );
  }
}
