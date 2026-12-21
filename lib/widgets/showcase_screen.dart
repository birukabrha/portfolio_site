import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../app/theme.dart';
import '../controllers/motion_controller.dart';
import '../controllers/portfolio_controller.dart';
import '../models/project.dart';
import 'media_slot.dart';

/// Launch-style screen for the featured app: logo, name and tagline.
/// Shown on the phone in the hero and while it takes center stage.
class AppSplashScreen extends StatelessWidget {
  const AppSplashScreen({super.key, required this.project});

  final Project project;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final w = c.maxWidth.isFinite ? c.maxWidth : 300.0;
        final s = (w / 280).clamp(0.5, 1.6);
        final logoSize = 92 * s;

        final logo = project.logoAsset != null
            ? Image.asset(
                project.logoAsset!,
                width: logoSize,
                height: logoSize,
                filterQuality: FilterQuality.medium,
              )
            : Icon(project.icon, size: logoSize * 0.7, color: project.accent);

        return DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: const Alignment(0, -0.2),
              radius: 1.0,
              colors: [
                Color.lerp(AppColors.background, project.accent, 0.32)!,
                AppColors.background,
              ],
            ),
          ),
          child: Padding(
            padding: EdgeInsets.fromLTRB(20 * s, 48 * s, 20 * s, 22 * s),
            child: Column(
              children: [
                const Spacer(flex: 3),
                DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24 * s),
                    boxShadow: [
                      BoxShadow(
                        color: project.accent.withValues(alpha: 0.35),
                        blurRadius: 40 * s,
                        spreadRadius: 2 * s,
                      ),
                    ],
                  ),
                  child: logo,
                ),
                SizedBox(height: 20 * s),
                Text(
                  project.title,
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 24 * s,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.4,
                  ),
                ),
                SizedBox(height: 8 * s),
                Text(
                  project.tagline,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12 * s,
                    height: 1.4,
                  ),
                ),
                const Spacer(flex: 4),
                if (project.isLive)
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 12 * s,
                      vertical: 7 * s,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceRaised.withValues(alpha: 0.9),
                      borderRadius: BorderRadius.circular(100),
                      border: Border.all(
                        color: AppColors.live.withValues(alpha: 0.4),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.shop_rounded,
                          size: 13 * s,
                          color: AppColors.live,
                        ),
                        SizedBox(width: 6 * s),
                        Flexible(
                          child: Text(
                            'Live on Google Play',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 11 * s,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// The featured app's phone screen: its real recording when one is set,
/// otherwise a mock screen that follows the feature tour.
class ShowcaseScreen extends GetView<PortfolioController> {
  const ShowcaseScreen({super.key, required this.project});

  final Project project;

  @override
  Widget build(BuildContext context) {
    if (project.media.hasMedia) {
      debugPrint(
        'Project Name: ${project.title} and Project has media = ${project.media.poster}',
      );
      return MediaSlot(
        media: project.media,
        accent: project.accent,
        icon: project.icon,
        title: project.title,
        logoAsset: project.logoAsset,
      );
    }
    debugPrint(
      'Project Name: ${project.title} and Project has media = ${project.heroMediaTag}',
    );
    final motion = MotionController.to;
    return Obx(() {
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
  }
}
