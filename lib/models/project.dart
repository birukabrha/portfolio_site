import 'package:flutter/material.dart';

import '../app/theme.dart';

enum ProjectStatus {
  live('Live on Play Store', AppColors.live, Icons.shop_rounded),
  github('Unreleased · On GitHub', AppColors.unreleased, Icons.code_rounded);

  const ProjectStatus(this.label, this.color, this.icon);
  final String label;
  final Color color;
  final IconData icon;
}

/// Filter tabs shown above the project grid.
enum ProjectFilter {
  all('All'),
  live('Live on Play Store'),
  github('Unreleased / GitHub');

  const ProjectFilter(this.label);
  final String label;

  bool matches(Project p) => switch (this) {
    ProjectFilter.all => true,
    ProjectFilter.live => p.status == ProjectStatus.live,
    ProjectFilter.github => p.status == ProjectStatus.github,
  };
}

enum MediaType { video, image, none }

/// Physical device bezel used to frame a project's media.
enum DeviceFrame { phone, laptop }

/// A screen recording / screenshot slot.
///
/// [url] can be:
///  * a network URL (`https://…/demo.mp4`), or
///  * a bundled asset path (`assets/media/demo.mp4`) — remember to list it
///    under `flutter: assets:` in pubspec.yaml.
class ProjectMedia {
  const ProjectMedia.video(this.url, {this.poster, this.aspectRatio = 9 / 19.5})
    : type = MediaType.video;
  const ProjectMedia.image(this.url, {this.aspectRatio = 9 / 19.5})
    : type = MediaType.image,
      poster = null;
  const ProjectMedia.none({this.aspectRatio = 9 / 19.5})
    : type = MediaType.none,
      url = null,
      poster = null;

  final MediaType type;
  final String? url;
  final String? poster;

  /// width / height. Phone recordings are usually ~9:19.5.
  final double aspectRatio;

  bool get isAsset => url != null && !url!.startsWith('http');
  bool get hasMedia => type != MediaType.none && url != null;
}

class ProjectFeature {
  const ProjectFeature({
    required this.title,
    required this.description,
    required this.icon,
  });

  final String title;
  final String description;
  final IconData icon;
}

/// Architecture / problem-solving note.
class TechNote {
  const TechNote({required this.title, required this.body, this.icon});

  final String title;
  final String body;
  final IconData? icon;
}

class Project {
  const Project({
    required this.id,
    required this.title,
    required this.tagline,
    required this.summary,
    required this.status,
    required this.platforms,
    required this.techStack,
    required this.features,
    required this.notes,
    required this.icon,
    required this.accent,
    this.media = const ProjectMedia.none(),
    this.deviceFrame = DeviceFrame.phone,
    this.githubUrl,
    this.playStoreUrl,
    this.year,
    this.logoAsset,
  });

  /// URL-safe id, used in routes: `/project/<id>`.
  final String id;
  final String title;
  final String tagline;
  final String summary;
  final ProjectStatus status;
  final List<String> platforms;
  final List<String> techStack;
  final List<ProjectFeature> features;
  final List<TechNote> notes;
  final IconData icon;
  final Color accent;
  final ProjectMedia media;
  final DeviceFrame deviceFrame;
  final String? githubUrl;
  final String? playStoreUrl;
  final String? year;

  /// Optional app icon (bundled asset) shown instead of [icon] on mock screens.
  final String? logoAsset;

  bool get isLive => status == ProjectStatus.live;

  String get heroMediaTag => 'project-media-$id';
  String get heroTitleTag => 'project-title-$id';
}
