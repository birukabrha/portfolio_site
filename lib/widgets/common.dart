import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../app/theme.dart';
import '../controllers/motion_controller.dart';
import '../models/project.dart';
import '../utils/responsive.dart';
import 'hover.dart';
import 'reveal.dart';

/// Centers content and caps it at ~1200px so wide screens never over-stretch.
class ContentFrame extends StatelessWidget {
  const ContentFrame({
    super.key,
    required this.child,
    this.verticalPadding = 0,
  });

  final Widget child;
  final double verticalPadding;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: Breakpoints.maxContentWidth,
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: context.pageGutter,
            vertical: verticalPadding,
          ),
          child: child,
        ),
      ),
    );
  }
}

/// Text painted with a gradient (optionally sweeping with the ambient ticker).
class GradientText extends StatelessWidget {
  const GradientText(
    this.text, {
    super.key,
    this.style,
    this.gradient = AppColors.heroGradient,
    this.animate = false,
    this.textAlign,
  });

  final String text;
  final TextStyle? style;
  final Gradient gradient;
  final bool animate;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    Widget mask(double shift) => ShaderMask(
      blendMode: BlendMode.srcIn,
      shaderCallback: (bounds) {
        final w = bounds.width;
        return gradient.createShader(
          Rect.fromLTWH(-w * shift, 0, w * 2, bounds.height),
        );
      },
      child: Text(text, style: style, textAlign: textAlign),
    );

    if (!animate) return mask(0);
    final ambient = MotionController.to.ambient;
    return AnimatedBuilder(
      animation: ambient,
      builder: (_, _) {
        // Smooth ping-pong 0→1→0 from a 0→1 loop.
        final v = ambient.value;
        final shift = v < 0.5 ? v * 2 : (1 - v) * 2;
        return mask(shift);
      },
    );
  }
}

/// Small numbered eyebrow + big title + optional subtitle, revealed on scroll.
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.id,
    required this.index,
    required this.eyebrow,
    required this.title,
    this.subtitle,
    this.trailing,
  });

  final String id;
  final String index;
  final String eyebrow;
  final String title;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final titleStyle = context.isMobileLayout
        ? text.displaySmall
        : text.displayMedium;
    final header = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Reveal(
          id: '$id-eyebrow',
          offset: const Offset(-24, 0),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                index,
                style: text.labelLarge?.copyWith(
                  color: AppColors.accent,
                  fontFeatures: const [],
                ),
              ),
              const SizedBox(width: 10),
              Reveal(
                id: '$id-line',
                delay: const Duration(milliseconds: 150),
                offset: Offset.zero,
                child: Container(
                  width: 36,
                  height: 1.5,
                  color: AppColors.accent,
                ),
              ),
              const SizedBox(width: 10),
              Flexible(
                child: Text(
                  eyebrow.toUpperCase(),
                  overflow: TextOverflow.ellipsis,
                  style: text.labelLarge?.copyWith(
                    color: AppColors.textSecondary,
                    letterSpacing: 2.2,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Reveal(
          id: '$id-title',
          delay: const Duration(milliseconds: 80),
          child: Text(title, style: titleStyle),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 16),
          Reveal(
            id: '$id-subtitle',
            delay: const Duration(milliseconds: 160),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Text(subtitle!, style: text.bodyLarge),
            ),
          ),
        ],
      ],
    );

    if (trailing == null || context.isMobileLayout) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          header,
          if (trailing != null) ...[const SizedBox(height: 24), trailing!],
        ],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(child: header),
        const SizedBox(width: 24),
        trailing!,
      ],
    );
  }
}

/// Pill showing Live / Unreleased, with a breathing dot for live apps.
class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.status, this.compact = false});

  final ProjectStatus status;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final color = status.color;
    final pulse = MotionController.to.pulse;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 10 : 12,
        vertical: compact ? 5 : 7,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(100),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (status == ProjectStatus.live)
            AnimatedBuilder(
              animation: pulse,
              builder: (_, _) => Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: color.withValues(alpha: 0.7 * pulse.value),
                      blurRadius: 4 + 8 * pulse.value,
                      spreadRadius: 1 + 2 * pulse.value,
                    ),
                  ],
                ),
              ),
            )
          else
            Icon(status.icon, size: 13, color: color),
          const SizedBox(width: 8),
          Text(
            status.label,
            style: TextStyle(
              color: color,
              fontSize: compact ? 11.5 : 12.5,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }
}

class TagChip extends StatelessWidget {
  const TagChip(this.label, {super.key, this.color});

  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppColors.textSecondary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.surfaceRaised,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Text(
        label,
        style: TextStyle(color: c, fontSize: 12, fontWeight: FontWeight.w500),
      ),
    );
  }
}

enum KineticButtonStyle { primary, outline, ghost }

/// Button with spring hover-lift, sliding arrow and animated fill.
class KineticButton extends StatelessWidget {
  const KineticButton({
    super.key,
    required this.id,
    required this.label,
    required this.onTap,
    this.icon,
    this.style = KineticButtonStyle.primary,
    this.trailingArrow = false,
    this.accent = AppColors.accent,
  });

  final String id;
  final String label;
  final VoidCallback onTap;
  final IconData? icon;
  final KineticButtonStyle style;
  final bool trailingArrow;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final motion = MotionController.to;
    return Semantics(
      button: true,
      label: label,
      child: HoverBuilder(
        id: 'btn-$id',
        onTap: onTap,
        builder: (context, hovered) {
          final primary = style == KineticButtonStyle.primary;
          final fg = primary
              ? AppColors.background
              : hovered
              ? accent
              : AppColors.textPrimary;
          final bg = switch (style) {
            KineticButtonStyle.primary =>
              hovered ? Color.lerp(accent, Colors.white, 0.15)! : accent,
            KineticButtonStyle.outline =>
              hovered ? accent.withValues(alpha: 0.08) : Colors.transparent,
            KineticButtonStyle.ghost =>
              hovered ? AppColors.surfaceRaised : Colors.transparent,
          };
          return AnimatedSlide(
            offset: Offset(
              0,
              hovered && !motion.reduceMotion.value ? -0.06 : 0,
            ),
            duration: motion.dur(260),
            curve: Curves.easeOutBack,
            child: AnimatedContainer(
              duration: motion.dur(240),
              curve: Curves.easeOutCubic,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(100),
                border: Border.all(
                  color: switch (style) {
                    KineticButtonStyle.primary => Colors.transparent,
                    KineticButtonStyle.outline =>
                      hovered ? accent : AppColors.border,
                    KineticButtonStyle.ghost => Colors.transparent,
                  },
                ),
                boxShadow: primary && hovered
                    ? [
                        BoxShadow(
                          color: accent.withValues(alpha: 0.35),
                          blurRadius: 28,
                          offset: const Offset(0, 10),
                        ),
                      ]
                    : const [],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 18, color: fg),
                    const SizedBox(width: 10),
                  ],
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: fg,
                        fontWeight: FontWeight.w600,
                        fontSize: 14.5,
                      ),
                    ),
                  ),
                  if (trailingArrow) ...[
                    AnimatedContainer(
                      duration: motion.dur(260),
                      curve: Curves.easeOutCubic,
                      width: hovered ? 14 : 8,
                    ),
                    Icon(Icons.arrow_forward_rounded, size: 18, color: fg),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// "GET IT ON Google Play"-style badge (drawn, so no trademark asset needed).
class PlayStoreBadge extends StatelessWidget {
  const PlayStoreBadge({
    super.key,
    required this.onTap,
    this.id = 'play-badge',
  });

  final VoidCallback onTap;
  final String id;

  @override
  Widget build(BuildContext context) {
    final motion = MotionController.to;
    return HoverBuilder(
      id: id,
      onTap: onTap,
      builder: (context, hovered) => AnimatedScale(
        scale: hovered && !motion.reduceMotion.value ? 1.04 : 1,
        duration: motion.dur(260),
        curve: Curves.easeOutBack,
        child: AnimatedContainer(
          duration: motion.dur(240),
          padding: const EdgeInsets.fromLTRB(14, 10, 20, 10),
          decoration: BoxDecoration(
            color: Colors.black,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: hovered ? AppColors.live : const Color(0xFF3C4043),
              width: 1.2,
            ),
            boxShadow: hovered
                ? [
                    BoxShadow(
                      color: AppColors.live.withValues(alpha: 0.25),
                      blurRadius: 24,
                    ),
                  ]
                : const [],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ShaderMask(
                blendMode: BlendMode.srcIn,
                shaderCallback: (b) => const LinearGradient(
                  colors: [
                    Color(0xFF00D7FE),
                    Color(0xFF00F076),
                    Color(0xFFFFD500),
                    Color(0xFFFF3A44),
                  ],
                ).createShader(b),
                child: const Icon(
                  Icons.play_arrow_rounded,
                  size: 34,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 8),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'GET IT ON',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 10,
                      letterSpacing: 1,
                    ),
                  ),
                  Text(
                    'Google Play',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      height: 1.1,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Round icon link (GitHub, LinkedIn, mail …) with hover glow.
class IconLink extends StatelessWidget {
  const IconLink({
    super.key,
    required this.id,
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final String id;
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final motion = MotionController.to;
    return Tooltip(
      message: tooltip,
      child: HoverBuilder(
        id: 'icon-$id',
        onTap: onTap,
        builder: (context, hovered) => AnimatedContainer(
          duration: motion.dur(220),
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: hovered ? AppColors.accent : AppColors.surfaceRaised,
            border: Border.all(
              color: hovered ? AppColors.accent : AppColors.border,
            ),
          ),
          child: AnimatedRotation(
            turns: hovered && !motion.reduceMotion.value ? -0.04 : 0,
            duration: motion.dur(260),
            curve: Curves.easeOutBack,
            child: Icon(
              icon,
              size: 20,
              color: hovered ? AppColors.background : AppColors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}

/// Reactive reduced-motion toggle.
class MotionToggle extends StatelessWidget {
  const MotionToggle({super.key, this.showLabel = false});

  final bool showLabel;

  @override
  Widget build(BuildContext context) {
    final motion = MotionController.to;
    return Obx(() {
      final reduced = motion.reduceMotion.value;
      return Tooltip(
        message: reduced ? 'Enable full motion' : 'Reduce motion',
        child: HoverBuilder(
          id: 'motion-toggle${showLabel ? '-l' : ''}',
          onTap: motion.toggleReduceMotion,
          builder: (context, hovered) => AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(100),
              color: hovered ? AppColors.surfaceRaised : Colors.transparent,
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  transitionBuilder: (c, a) => RotationTransition(
                    turns: Tween(begin: 0.75, end: 1.0).animate(a),
                    child: FadeTransition(opacity: a, child: c),
                  ),
                  child: Icon(
                    reduced
                        ? Icons.motion_photos_paused_rounded
                        : Icons.animation_rounded,
                    key: ValueKey(reduced),
                    size: 18,
                    color: reduced ? AppColors.unreleased : AppColors.accent,
                  ),
                ),
                if (showLabel) ...[
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      reduced ? 'Reduced motion: on' : 'Reduced motion: off',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      );
    });
  }
}
