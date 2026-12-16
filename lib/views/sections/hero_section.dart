import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/theme.dart';
import '../../controllers/motion_controller.dart';
import '../../controllers/portfolio_controller.dart';
import '../../models/section.dart';
import '../../utils/links.dart';
import '../../utils/responsive.dart';
import '../../widgets/common.dart';
import '../../widgets/phone_flight.dart';
import '../../widgets/phone_frame.dart';
import '../../widgets/reveal.dart';
import '../../widgets/showcase_screen.dart';

/// Opening section with choreographed entrance: badge → headline words →
/// intro → CTAs → stats, while the device composition floats in.
class HeroSection extends GetView<PortfolioController> {
  const HeroSection({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final desktop = context.isDesktopLayout;
    final showVisual = !context.isMobileLayout;

    const copy = _HeroCopy();

    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: math.max(size.height, 640)),
      child: ContentFrame(
        child: Padding(
          padding: EdgeInsets.only(
            top: context.isMobileLayout ? 120 : 150,
            bottom: 72,
          ),
          child: desktop
              ? Row(
                  children: [
                    const Expanded(flex: 6, child: copy),
                    const SizedBox(width: 32),
                    const Expanded(
                      flex: 5,
                      child: _HeroVisual(phoneWidth: 270),
                    ),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    copy,
                    if (showVisual) ...[
                      const SizedBox(height: 56),
                      const Center(child: _HeroVisual(phoneWidth: 240)),
                    ],
                  ],
                ),
        ),
      ),
    );
  }
}

class _HeroCopy extends GetView<PortfolioController> {
  const _HeroCopy();

  @override
  Widget build(BuildContext context) {
    final profile = controller.profile;
    final text = Theme.of(context).textTheme;
    final headlineStyle = context.responsive(
      mobile: text.displayMedium!.copyWith(fontSize: 44),
      tablet: text.displayLarge!.copyWith(fontSize: 64),
      desktop: text.displayLarge!.copyWith(fontSize: 66),
    );

    // Word-by-word stagger for the headline.
    var wordIndex = 0;
    Duration nextDelay() => Duration(milliseconds: 250 + 70 * wordIndex++);

    final leadLines = profile.headlineLead.split('\n');
    final accentWords = profile.headlineAccent.split(' ');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        EnterOnMount(
          delay: const Duration(milliseconds: 100),
          child: _AvailabilityChip(
            role: profile.role,
            available: profile.availableForWork,
          ),
        ),
        const SizedBox(height: 28),
        for (var l = 0; l < leadLines.length; l++)
          Wrap(
            children: [
              for (final word
                  in leadLines[l].split(' ').where((w) => w.isNotEmpty))
                EnterOnMount(
                  delay: nextDelay(),
                  offset: const Offset(0, 48),
                  duration: const Duration(milliseconds: 900),
                  child: Text('$word ', style: headlineStyle),
                ),
              // Accent words sit on the last line of the lead.
              if (l == leadLines.length - 1)
                for (final word in accentWords)
                  EnterOnMount(
                    delay: nextDelay(),
                    offset: const Offset(0, 48),
                    scaleFrom: 0.85,
                    duration: const Duration(milliseconds: 1000),
                    child: GradientText(
                      '$word ',
                      style: headlineStyle,
                      animate: true,
                    ),
                  ),
            ],
          ),
        const SizedBox(height: 28),
        EnterOnMount(
          delay: Duration(milliseconds: 300 + 70 * wordIndex),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Text(
              profile.intro,
              style: text.bodyLarge?.copyWith(fontSize: 18),
            ),
          ),
        ),
        const SizedBox(height: 40),
        EnterOnMount(
          delay: Duration(milliseconds: 420 + 70 * wordIndex),
          child: Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              KineticButton(
                id: 'hero-projects',
                label: 'View projects',
                trailingArrow: true,
                onTap: () => controller.scrollToSection(Section.projects),
              ),
              KineticButton(
                id: 'hero-play',
                label: 'Google Play',
                icon: Icons.shop_rounded,
                style: KineticButtonStyle.outline,
                accent: AppColors.live,
                onTap: () => openLink(controller.featured.playStoreUrl),
              ),
              KineticButton(
                id: 'hero-github',
                label: 'GitHub',
                icon: Icons.code_rounded,
                style: KineticButtonStyle.outline,
                onTap: () => openLink(profile.githubUrl),
              ),
            ],
          ),
        ),
        const SizedBox(height: 56),
        Wrap(
          spacing: context.isMobileLayout ? 28 : 48,
          runSpacing: 20,
          children: [
            for (final (i, stat) in profile.stats.indexed)
              EnterOnMount(
                delay: Duration(milliseconds: 560 + 70 * wordIndex + i * 90),
                child: _StatTile(value: stat.value, label: stat.label),
              ),
          ],
        ),
      ],
    );
  }
}

class _AvailabilityChip extends StatelessWidget {
  const _AvailabilityChip({required this.role, required this.available});

  final String role;
  final bool available;

  @override
  Widget build(BuildContext context) {
    final pulse = MotionController.to.pulse;
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 7, 14, 7),
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(100),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (available) ...[
            AnimatedBuilder(
              animation: pulse,
              builder: (_, _) => Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: AppColors.live,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.live.withValues(
                        alpha: 0.8 * pulse.value,
                      ),
                      blurRadius: 10 * pulse.value,
                      spreadRadius: 2 * pulse.value,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 10),
          ],
          Flexible(
            child: Text(
              available ? '$role · Open to work' : role,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GradientText(value, style: text.displaySmall),
        const SizedBox(height: 4),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 140),
          child: Text(label, style: text.bodyMedium?.copyWith(fontSize: 13)),
        ),
      ],
    );
  }
}

/// Floating device + orbiting chips. Depth comes from each layer drifting
/// on the ambient ticker with a different phase and amplitude.
///
/// While the phone flight is on, the phone itself is drawn by `PhoneFlight`
/// and this only reserves its slot; the halo and chips fade out as the
/// phone lifts off.
class _HeroVisual extends GetView<PortfolioController> {
  const _HeroVisual({required this.phoneWidth});

  final double phoneWidth;

  @override
  Widget build(BuildContext context) {
    final motion = MotionController.to;
    final featured = controller.featured;
    final phoneHeight = phoneWidth / PhoneFrame.aspect;
    final boxWidth = phoneWidth * 1.9;

    // Built once and cached; the ticker below only moves these layers.
    final halo = RepaintBoundary(
      child: Container(
        width: phoneWidth * 1.45,
        height: phoneWidth * 1.45,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: SweepGradient(
            colors: [
              AppColors.accent.withValues(alpha: 0.0),
              AppColors.accent.withValues(alpha: 0.25),
              AppColors.violet.withValues(alpha: 0.25),
              AppColors.cyan.withValues(alpha: 0.0),
            ],
          ),
        ),
      ),
    );
    final phone = RepaintBoundary(
      child: PhoneFrame(
        width: phoneWidth,
        glowColor: featured.accent,
        child: AppSplashScreen(project: featured),
      ),
    );
    const chips = [
      RepaintBoundary(
        child: _FloatingChip(
          icon: Icons.forum_rounded,
          label: 'Real-time chat',
          color: AppColors.cyan,
        ),
      ),
      RepaintBoundary(
        child: _FloatingChip(
          icon: Icons.shop_rounded,
          label: 'Live on Google Play',
          color: AppColors.live,
        ),
      ),
      RepaintBoundary(
        child: _FloatingChip(
          icon: Icons.flutter_dash_rounded,
          label: 'Flutter · GetX',
          color: AppColors.violet,
        ),
      ),
    ];

    return Obx(() {
      final flying = PhoneFlight.enabledFor(context);
      final scroll = controller.scrollController;

      final composition = EnterOnMount(
        delay: const Duration(milliseconds: 450),
        duration: const Duration(milliseconds: 1200),
        scaleFrom: 0.88,
        offset: const Offset(40, 20),
        child: SizedBox(
          width: boxWidth,
          height: phoneHeight + 60,
          child: AnimatedBuilder(
            animation: flying
                ? Listenable.merge([motion.ambient, scroll])
                : motion.ambient,
            builder: (context, _) {
              final t = motion.ambient.value * 2 * math.pi;
              double float(double phase, double amp) =>
                  math.sin(t + phase) * amp;

              final stack = Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.center,
                children: [
                  Transform.rotate(angle: t, child: halo),
                  if (!flying)
                    Transform.translate(
                      offset: Offset(0, float(0, 10)),
                      child: Transform(
                        alignment: Alignment.center,
                        transform: Matrix4.identity()
                          ..setEntry(3, 2, 0.001)
                          ..rotateY(-0.18 + float(1, 0.04))
                          ..rotateX(0.06),
                        child: phone,
                      ),
                    ),
                  Positioned(
                    left: 0,
                    top: phoneHeight * 0.18 + float(2, 14),
                    child: chips[0],
                  ),
                  Positioned(
                    right: 0,
                    top: phoneHeight * 0.42 + float(3.5, 12),
                    child: chips[1],
                  ),
                  Positioned(
                    left: phoneWidth * 0.12,
                    bottom: phoneHeight * 0.06 + float(5, 10),
                    child: chips[2],
                  ),
                ],
              );
              if (!flying ||
                  !scroll.hasClients ||
                  !scroll.position.hasViewportDimension) {
                return stack;
              }

              final vh = scroll.position.viewportDimension;
              final fade = (1 - scroll.offset / (vh * 0.3)).clamp(0.0, 1.0);
              return Opacity(opacity: fade, child: stack);
            },
          ),
        ),
      );

      if (!flying) return composition;
      return Stack(
        alignment: Alignment.center,
        children: [
          composition,
          SizedBox(
            key: controller.heroPhoneKey,
            width: phoneWidth,
            height: phoneHeight,
          ),
        ],
      );
    });
  }
}

class _FloatingChip extends StatelessWidget {
  const _FloatingChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surfaceRaised.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.35)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.4),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 8),
          Text(
            label,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
