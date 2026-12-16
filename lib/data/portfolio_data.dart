import 'package:flutter/material.dart';

import '../app/theme.dart';
import '../models/profile.dart';
import '../models/project.dart';

/// ─────────────────────────────────────────────────────────────────────────
///  EDIT ME — every piece of content on the site lives in this file.
///
///  Search for `TODO` to find the placeholders you need to replace:
///   • your name, intro, email, links
///   • the real Play Store URL of Found This
///   • GitHub repository URLs
///   • screen-recording URLs or asset paths (see [ProjectMedia])
/// ─────────────────────────────────────────────────────────────────────────
abstract final class PortfolioData {
  static const profile = Profile(
    name: 'Biruk Abrha',
    role: 'Cross-platform Flutter Developer',
    headlineLead: 'I build Flutter apps\nthat ',
    headlineAccent: 'feel alive.',
    intro:
        'Cross-platform Flutter developer shipping everything from small, sharp '
        'utilities to complex real-time, interactive apps — on Android, iOS, '
        'web and desktop from a single codebase.',
    about:
        'I care about the details that make an app feel trustworthy: instant '
        'feedback, motion that explains what just happened, offline-tolerant '
        'data flows and state that never surprises you. My flagship project, '
        'Found This, is live on Google Play — the rest of my '
        'experiments live on GitHub, where I prototype ideas around real-time '
        'sync, custom rendering and developer tooling.',
    location: 'Addis Ababa, Ethiopia',
    email: 'birukabrha@gmail.com',
    githubUrl: 'https://github.com/birukabrha',
    playStoreDeveloperUrl:
        'https://play.google.com/store/apps/developer?id=9056282328682525104',
    linkedinUrl: 'https://www.linkedin.com/in/biruk-abrha-565323117/',
    availableForWork: true,
    stats: [
      Stat('1', 'App live on Google Play'),
      Stat('5+', 'Open-source Flutter projects'),
      Stat('4', 'Platforms from one codebase'),
    ],
    skills: [
      SkillGroup(
        title: 'Flutter & Dart',
        icon: Icons.flutter_dash_rounded,
        items: [
          'Custom animations',
          'Slivers & custom layouts',
          'CustomPainter',
          'Platform channels',
          'Flutter Web / Wasm',
        ],
      ),
      SkillGroup(
        title: 'State & Architecture',
        icon: Icons.account_tree_rounded,
        items: [
          'GetX',
          'Riverpod',
          'Bloc',
          'Clean architecture',
          'Repository pattern',
        ],
      ),
      SkillGroup(
        title: 'Backend & Real-time',
        icon: Icons.bolt_rounded,
        items: [
          'Firebase (Auth, Firestore, FCM)',
          'Supabase',
          'WebSockets',
          'REST / GraphQL',
          'Offline-first sync',
        ],
      ),
      SkillGroup(
        title: 'Shipping',
        icon: Icons.rocket_launch_rounded,
        items: [
          'Play Console releases',
          'CI/CD (GitHub Actions)',
          'Crashlytics & analytics',
          'Widget & integration tests',
        ],
      ),
    ],
  );

  /// ── Flagship live app ──────────────────────────────────────────────────
  static const foundThis = Project(
    id: 'found-this',
    title: 'Found This',
    tagline: 'Reunite people with their things — fast.',
    summary:
        'A community app for reporting lost items, posting found ones and '
        'coordinating the hand-off through real-time in-app chat. Smart '
        'matching surfaces likely candidates so owners and finders connect in '
        'minutes instead of days.',
    status: ProjectStatus.live,
    year: '2025',
    platforms: ['Android', 'iOS-ready'],
    techStack: [
      'Flutter',
      'GetX',
      'Firebase Auth',
      'Cloud Firestore',
      'FCM',
      'Cloud Storage',
    ],
    icon: Icons.travel_explore_rounded,
    logoAsset: 'assets/apps/found_this_logo.png',
    accent: AppColors.accent,
    playStoreUrl:
        'https://play.google.com/store/apps/details?id=com.biruk.foundthis&hl=en',
    githubUrl: null, // TODO: add if the repo is public
    // TODO: point to your screen recording, e.g.
    //   ProjectMedia.video('assets/media/found_this_demo.mp4')
    //   ProjectMedia.video('https://your-cdn.com/found_this_demo.mp4')
    media: ProjectMedia.none(),
    features: [
      ProjectFeature(
        title: 'Report in seconds',
        description:
            'Snap a photo, pick a category, drop a pin. The guided flow '
            'captures exactly what a finder needs to recognise the item.',
        icon: Icons.add_a_photo_rounded,
      ),
      ProjectFeature(
        title: 'Browse & smart match',
        description:
            'Filter by category, distance and date. Likely matches between lost '
            'and found posts are surfaced automatically.',
        icon: Icons.manage_search_rounded,
      ),
      ProjectFeature(
        title: 'Real-time chat',
        description:
            'Owners and finders coordinate the hand-off in a live chat with '
            'typing indicators, read receipts and image messages.',
        icon: Icons.forum_rounded,
      ),
      ProjectFeature(
        title: 'Instant notifications',
        description:
            'Push notifications for new messages and potential matches near '
            'you, so nothing slips through the cracks.',
        icon: Icons.notifications_active_rounded,
      ),
    ],
    notes: [
      TechNote(
        title: 'State management',
        icon: Icons.account_tree_rounded,
        body:
            'GetX controllers per feature (feed, report, chat) with bindings '
            'for lazy creation and automatic disposal. Reactive streams from '
            'Firestore are exposed as Rx lists, so the UI is a pure function '
            'of state.',
      ),
      TechNote(
        title: 'Backend & real-time',
        icon: Icons.cloud_sync_rounded,
        body:
            'Firestore snapshot listeners power the feed and chat; FCM '
            'delivers background notifications. Images are compressed on '
            'device before upload to Cloud Storage to keep costs and latency '
            'low.',
      ),
      TechNote(
        title: 'Edge cases solved',
        icon: Icons.bug_report_rounded,
        body:
            'Optimistic chat messages with retry on flaky networks, '
            'pagination that survives live inserts, duplicate-post '
            'detection, and graceful handling of revoked location '
            'permission.',
      ),
    ],
  );

  /// ── All projects (featured app included, so the "Live" filter isn't empty)
  static const projects = <Project>[
    foundThis,
    Project(
      id: 'pulse-chat',
      title: 'Pulse Chat',
      tagline: 'WebSocket chat with presence & typing indicators.',
      summary:
          'An experimental real-time messenger built on raw WebSockets to '
          'explore presence, delivery guarantees and reconnection strategies '
          'without a BaaS.',
      status: ProjectStatus.github,
      year: '2025',
      platforms: ['Android', 'iOS', 'Web'],
      techStack: ['Flutter', 'GetX', 'WebSockets', 'Dart Frog', 'Hive'],
      icon: Icons.bolt_rounded,
      accent: AppColors.cyan,
      githubUrl: 'https://github.com/your-username/pulse-chat', // TODO
      features: [
        ProjectFeature(
          title: 'Presence & typing',
          description:
              'Live online status and typing indicators with debounced events.',
          icon: Icons.circle_notifications_rounded,
        ),
        ProjectFeature(
          title: 'Resilient reconnect',
          description:
              'Exponential back-off with message replay after reconnection.',
          icon: Icons.sync_problem_rounded,
        ),
        ProjectFeature(
          title: 'Offline outbox',
          description:
              'Messages queue locally in Hive and flush when back online.',
          icon: Icons.outbox_rounded,
        ),
      ],
      notes: [
        TechNote(
          title: 'Architecture',
          body:
              'Socket layer isolated behind a repository; controllers consume '
              'typed event streams, making the transport swappable.',
        ),
        TechNote(
          title: 'Problem solved',
          body:
              'Guaranteed ordering with client-side sequence numbers and '
              'idempotent server acknowledgements.',
        ),
      ],
    ),
    Project(
      id: 'ledgerly',
      title: 'Ledgerly',
      tagline: 'Offline-first expense tracker with buttery charts.',
      summary:
          'A personal finance app focused on fast entry and beautiful, '
          'animated insights. Everything works offline; sync is optional.',
      status: ProjectStatus.github,
      year: '2024',
      platforms: ['Android', 'iOS', 'Desktop'],
      techStack: ['Flutter', 'Riverpod', 'Drift (SQLite)', 'CustomPainter'],
      icon: Icons.pie_chart_rounded,
      accent: AppColors.violet,
      githubUrl: 'https://github.com/your-username/ledgerly', // TODO
      features: [
        ProjectFeature(
          title: 'Two-tap entry',
          description:
              'Smart defaults and recent categories make logging instant.',
          icon: Icons.touch_app_rounded,
        ),
        ProjectFeature(
          title: 'Animated insights',
          description:
              'Hand-rolled CustomPainter charts with implicit transitions.',
          icon: Icons.insights_rounded,
        ),
        ProjectFeature(
          title: 'Budgets & alerts',
          description:
              'Monthly budgets per category with gentle overspend nudges.',
          icon: Icons.savings_rounded,
        ),
      ],
      notes: [
        TechNote(
          title: 'Architecture',
          body:
              'Drift DAOs behind repositories, reactive queries piped into providers.',
        ),
        TechNote(
          title: 'Problem solved',
          body:
              'Chart animations stay at 60fps by caching paths and only '
              're-tessellating on data changes.',
        ),
      ],
    ),
    Project(
      id: 'canvas-sync',
      title: 'Canvas Sync',
      tagline: 'Collaborative whiteboard with live cursors.',
      summary:
          'A multiplayer drawing canvas exploring conflict-free shared state '
          '(CRDTs), live cursors and smooth stroke rendering on web and mobile.',
      status: ProjectStatus.github,
      year: '2025',
      platforms: ['Web', 'Android', 'iOS'],
      techStack: ['Flutter', 'Supabase Realtime', 'CRDT', 'CustomPainter'],
      icon: Icons.gesture_rounded,
      accent: AppColors.coral,
      githubUrl: 'https://github.com/your-username/canvas-sync', // TODO
      features: [
        ProjectFeature(
          title: 'Live cursors',
          description: 'See collaborators move and draw in real time.',
          icon: Icons.ads_click_rounded,
        ),
        ProjectFeature(
          title: 'Smooth strokes',
          description: 'Catmull-Rom smoothing and pressure-aware stroke width.',
          icon: Icons.brush_rounded,
        ),
        ProjectFeature(
          title: 'Undo that syncs',
          description:
              'Per-user undo history on top of a shared CRDT document.',
          icon: Icons.undo_rounded,
        ),
      ],
      notes: [
        TechNote(
          title: 'Architecture',
          body:
              'Operations broadcast through Supabase channels and merged with a LWW-register CRDT.',
        ),
        TechNote(
          title: 'Problem solved',
          body:
              'Batched cursor updates at 30Hz with interpolation to keep bandwidth low.',
        ),
      ],
    ),
    Project(
      id: 'focus-flow',
      title: 'Focus Flow',
      tagline: 'A tiny, delightful focus timer.',
      summary:
          'A small utility done right: Pomodoro sessions, ambient sounds and a '
          'satisfying radial timer — proof that small apps deserve craft too.',
      status: ProjectStatus.github,
      year: '2024',
      platforms: ['Android', 'macOS', 'Web'],
      techStack: ['Flutter', 'GetX', 'just_audio', 'Shared Preferences'],
      icon: Icons.timer_rounded,
      accent: AppColors.unreleased,
      githubUrl: 'https://github.com/your-username/focus-flow', // TODO
      features: [
        ProjectFeature(
          title: 'Radial timer',
          description: 'Spring-animated progress ring with haptic milestones.',
          icon: Icons.donut_large_rounded,
        ),
        ProjectFeature(
          title: 'Ambient sounds',
          description: 'Mixable rain, café and white-noise loops.',
          icon: Icons.graphic_eq_rounded,
        ),
        ProjectFeature(
          title: 'Streaks',
          description: 'Daily streaks and weekly summaries to stay motivated.',
          icon: Icons.local_fire_department_rounded,
        ),
      ],
      notes: [
        TechNote(
          title: 'Architecture',
          body:
              'A single GetxService owns the timer so it survives navigation.',
        ),
        TechNote(
          title: 'Problem solved',
          body:
              'Drift-free timing based on wall-clock deltas instead of tick counting.',
        ),
      ],
    ),
    Project(
      id: 'pub-radar',
      title: 'Pub Radar',
      tagline: 'Dependency health dashboard for Flutter repos.',
      summary:
          'A developer tool that scans pubspec files, checks pub.dev scores and '
          'flags outdated or discontinued packages across multiple projects.',
      status: ProjectStatus.github,
      year: '2025',
      platforms: ['Web', 'Desktop'],
      techStack: ['Flutter Web', 'GetX', 'pub.dev API', 'GitHub API'],
      icon: Icons.radar_rounded,
      accent: AppColors.live,
      githubUrl: 'https://github.com/your-username/pub-radar', // TODO
      features: [
        ProjectFeature(
          title: 'Multi-repo scan',
          description:
              'Point it at GitHub repos and get one consolidated report.',
          icon: Icons.folder_copy_rounded,
        ),
        ProjectFeature(
          title: 'Health scores',
          description:
              'Pub points, popularity and null-safety status at a glance.',
          icon: Icons.health_and_safety_rounded,
        ),
        ProjectFeature(
          title: 'Upgrade hints',
          description:
              'Highlights breaking major upgrades with changelog links.',
          icon: Icons.upgrade_rounded,
        ),
      ],
      notes: [
        TechNote(
          title: 'Architecture',
          body:
              'Isolate-based parsing keeps the UI responsive on large monorepos.',
        ),
        TechNote(
          title: 'Problem solved',
          body:
              'Rate-limit aware request queue with caching to respect API quotas.',
        ),
      ],
    ),
  ];

  static Project? byId(String? id) {
    for (final p in projects) {
      if (p.id == id) return p;
    }
    return null;
  }
}
