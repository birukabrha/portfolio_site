import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:video_player/video_player.dart';

import '../app/theme.dart';
import '../controllers/video_slot_controller.dart';
import '../models/project.dart';

/// Renders a project's screen recording / screenshot, or a stylised mock
/// screen while no media has been provided yet.
///
/// With [preview] = true (cards) videos show their poster instead of
/// playing, to keep the grid light.
class MediaSlot extends StatelessWidget {
  const MediaSlot({
    super.key,
    required this.media,
    required this.accent,
    required this.icon,
    required this.title,
    this.subtitle,
    this.logoAsset,
    this.preview = false,
    this.fit = BoxFit.contain,
  });

  final ProjectMedia media;
  final Color accent;
  final IconData icon;
  final String title;
  final String? subtitle;
  final String? logoAsset;
  final bool preview;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final placeholder = MockScreen(
      accent: accent,
      icon: icon,
      title: title,
      logoAsset: logoAsset,
      subtitle: subtitle ?? (preview ? null : 'Screen recording goes here'),
    );

    if (!media.hasMedia) return placeholder;

    switch (media.type) {
      case MediaType.image:
        return _image(media.url!, placeholder);
      case MediaType.video:
        if (preview) {
          return media.poster != null
              ? _image(media.poster!, placeholder)
              : placeholder;
        }
        return GetBuilder<VideoSlotController>(
          init: VideoSlotController(media),
          global: false,
          dispose: (state) => state.controller?.disposePlayer(),
          builder: (c) =>
              _VideoView(controller: c, placeholder: placeholder, fit: fit),
        );
      case MediaType.none:
        return placeholder;
    }
  }

  Widget _image(String url, Widget fallback) {
    final isAsset = !url.startsWith('http');
    Widget err(BuildContext _, Object _, StackTrace? _) => fallback;
    return isAsset
        ? Image.asset(url, fit: fit, errorBuilder: err)
        : Image.network(url, fit: fit, errorBuilder: err);
  }
}

class _VideoView extends StatelessWidget {
  const _VideoView({
    required this.controller,
    required this.placeholder,
    required this.fit,
  });

  final VideoSlotController controller;
  final Widget placeholder;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final player = controller.player;
      if (controller.failed.value || player == null) return placeholder;
      final ready = controller.ready.value;
      return Stack(
        fit: StackFit.expand,
        children: [
          AnimatedOpacity(
            opacity: ready ? 0 : 1,
            duration: const Duration(milliseconds: 400),
            child: placeholder,
          ),
          if (ready)
            GestureDetector(
              onTap: controller.togglePlay,
              child: FittedBox(
                fit: fit,
                clipBehavior: Clip.hardEdge,
                child: SizedBox(
                  width: player.value.size.width,
                  height: player.value.size.height,
                  child: VideoPlayer(player),
                ),
              ),
            ),
        ],
      );
    });
  }
}

/// A believable, animated fake app screen used as a media placeholder and
/// as the stage visual for the featured app's feature tour.
class MockScreen extends StatelessWidget {
  const MockScreen({
    super.key,
    required this.accent,
    required this.icon,
    required this.title,
    this.subtitle,
    this.logoAsset,
  });

  final Color accent;
  final IconData icon;
  final String title;
  final String? subtitle;

  /// App icon shown in the header instead of [icon] when provided.
  final String? logoAsset;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final w = c.maxWidth.isFinite ? c.maxWidth : 300.0;
        final s = (w / 280).clamp(0.5, 1.6);
        return DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color.lerp(AppColors.background, accent, 0.18)!,
                AppColors.background,
              ],
            ),
          ),
          child: Padding(
            padding: EdgeInsets.fromLTRB(16 * s, 44 * s, 16 * s, 16 * s),
            child: Stack(
              children: [
                // Content may be taller than short slots: clip instead of overflow.
                Positioned.fill(
                  child: ClipRect(
                    child: OverflowBox(
                      alignment: Alignment.topCenter,
                      minHeight: 0,
                      maxHeight: double.infinity,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              if (logoAsset != null)
                                Image.asset(
                                  logoAsset!,
                                  width: 30 * s,
                                  height: 30 * s,
                                  filterQuality: FilterQuality.medium,
                                )
                              else
                                Container(
                                  width: 30 * s,
                                  height: 30 * s,
                                  decoration: BoxDecoration(
                                    color: accent.withValues(alpha: 0.18),
                                    borderRadius: BorderRadius.circular(9 * s),
                                  ),
                                  child: Icon(
                                    icon,
                                    size: 17 * s,
                                    color: accent,
                                  ),
                                ),
                              SizedBox(width: 10 * s),
                              Expanded(
                                child: Text(
                                  title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: AppColors.textPrimary,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 14 * s,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 18 * s),
                          // Static (no ticker): several of these are on the
                          // page at once and must not force repaints.
                          Container(
                            height: 96 * s,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16 * s),
                              gradient: LinearGradient(
                                colors: [
                                  accent.withValues(alpha: 0.85),
                                  accent.withValues(alpha: 0.35),
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                            ),
                            child: Center(
                              child: Icon(
                                icon,
                                size: 40 * s,
                                color: AppColors.background.withValues(
                                  alpha: 0.85,
                                ),
                              ),
                            ),
                          ),
                          SizedBox(height: 16 * s),
                          for (var i = 0; i < 4; i++) ...[
                            _SkeletonRow(
                              scale: s,
                              accent: accent,
                              widthFactor: 0.9 - i * 0.12,
                            ),
                            SizedBox(height: 10 * s),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
                if (subtitle != null)
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 10 * s,
                        vertical: 6 * s,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceRaised,
                        borderRadius: BorderRadius.circular(100),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Text(
                        subtitle!,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 10.5 * s,
                        ),
                      ),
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

class _SkeletonRow extends StatelessWidget {
  const _SkeletonRow({
    required this.scale,
    required this.accent,
    required this.widthFactor,
  });

  final double scale;
  final Color accent;
  final double widthFactor;

  @override
  Widget build(BuildContext context) {
    final s = scale;
    return Container(
      padding: EdgeInsets.all(10 * s),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12 * s),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.6)),
      ),
      child: Row(
        children: [
          Container(
            width: 26 * s,
            height: 26 * s,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.22),
              shape: BoxShape.circle,
            ),
          ),
          SizedBox(width: 10 * s),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FractionallySizedBox(
                  widthFactor: widthFactor,
                  child: Container(
                    height: 7 * s,
                    decoration: BoxDecoration(
                      color: AppColors.textMuted.withValues(alpha: 0.45),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                SizedBox(height: 6 * s),
                FractionallySizedBox(
                  widthFactor: widthFactor * 0.6,
                  child: Container(
                    height: 6 * s,
                    decoration: BoxDecoration(
                      color: AppColors.textMuted.withValues(alpha: 0.25),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
