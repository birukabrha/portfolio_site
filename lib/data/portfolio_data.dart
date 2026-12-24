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
  /// Base URL for screen recordings & posters hosted on GitHub.
  ///
  /// Keep videos on a dedicated `media` branch (or separate repo) rather than
  /// `main/assets/media/` so they aren't bundled into the Flutter Web build.
  static const _githubMediaBase =
      'https://raw.githubusercontent.com/birukabrha/portfolio_assets/master';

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
          'Supabase (Auth, Storage)',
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
    tagline: 'Lost it? Find it here!',
    summary:
        'A community app for reporting lost items, posting found ones and '
        'coordinating the hand-off through real-time in-app chat. Smart '
        'matching surfaces likely candidates so owners and finders connect in '
        'minutes instead of days.',
    status: ProjectStatus.live,
    year: '2026',
    platforms: ['Android', 'iOS-ready'],
    techStack: ['Flutter', 'GetX', 'Supabase Auth', 'Supabase Storage'],
    icon: Icons.travel_explore_rounded,
    logoAsset: 'assets/apps/found_this_logo.png',
    accent: AppColors.accent,
    playStoreUrl:
        'https://play.google.com/store/apps/details?id=com.biruk.foundthis&hl=en',
    githubUrl: null, // TODO: add if the repo is public
    media: ProjectMedia.video(
      '$_githubMediaBase/screen-20261221-104324~2.mp4',
      poster: '$_githubMediaBase/Screenshot_20261221-104956.png',
    ),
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
            'Filter by category, location and date. Likely matches between lost '
            'and found posts are surfaced automatically.',
        icon: Icons.manage_search_rounded,
      ),
      ProjectFeature(
        title: 'Real-time chat',
        description:
            'Owners and finders coordinate the hand-off in a live chat with '
            'typing indicators, online indicator, read receipts and image messages.',
        icon: Icons.forum_rounded,
      ),
      ProjectFeature(
        title: 'Instant notifications',
        description:
            'Push notifications for new messages, so nothing slips through the cracks.',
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
            'Supabase are exposed as Rx lists, so the UI is a pure function '
            'of state.',
      ),
      TechNote(
        title: 'Backend & real-time',
        icon: Icons.cloud_sync_rounded,
        body:
            'Supabase listeners power the feed and chat; FCM '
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
      id: 'mezgeb',
      title: 'Mezgebe',
      tagline: 'Offline-first expense tracker with buttery charts.',
      summary:
          'A personal finance app focused on fast entry and beautiful, '
          'animated insights. Everything works offline and your data stays on your phone.',
      status: ProjectStatus.live,
      year: '2026',
      platforms: ['Android', 'iOS-ready'],
      techStack: ['Flutter', 'GetX', 'Drift (SQLite)', 'CustomPainter'],
      icon: Icons.pie_chart_rounded,
      accent: AppColors.violet,
      playStoreUrl:
          'https://play.google.com/store/apps/details?id=com.biruk.mezgebe', // TODO: replace with real Play Store URL
      media: ProjectMedia.video(
        '$_githubMediaBase/mezgebe_vid.mp4',
        poster: '$_githubMediaBase/mezgebe.jpg',
      ),
      features: [
        ProjectFeature(
          title: 'Real-time message parse',
          description:
              'Parsing whitelisted SMS to fetch transactions make logging instant.',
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
          body: 'Prioritize data privacy by keeping SMS parsing on device.',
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
      id: 'adera-pay',
      title: 'Adera Pay',
      tagline: 'Secure escrow payment platform',
      summary:
          'An experimental payment platform with a secure escrow engine '
          'and delivery feature with driver assignments '
          'to help build trust between online merchants and customers ',
      status: ProjectStatus.github,
      year: '2026',
      platforms: ['Android', 'Web'],
      techStack: ['Flutter', 'GetX', 'Supabase', 'Hive'],
      icon: Icons.bolt_rounded,
      accent: AppColors.cyan,
      deviceFrame: DeviceFrame.laptop,
      githubUrl: 'https://github.com/birukabrha/adera_pay',
      media: ProjectMedia.video(
        '$_githubMediaBase/Video Project.mp4',
        poster: '$_githubMediaBase/Screenshot 2026-12-21 162954.png',
        aspectRatio: 16 / 10,
      ),
      features: [
        ProjectFeature(
          title: 'Item creation',
          description:
              'Merchants can create unique payment links to allow customers to easily pay for the items.',
          icon: Icons.circle_notifications_rounded,
        ),
        ProjectFeature(
          title: 'Offline-first approach',
          description:
              'Offline first approach to allow drivers to navigate and deliver items while offline or while using weak internet.',
          icon: Icons.sync_problem_rounded,
        ),
        ProjectFeature(
          title: 'Instant payout',
          description:
              'Instant split payment to merchant and driver upon successful item delivery and confirmation.',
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
              'Build trust in the online marketplace '
              'allowing customers and merchants to interact without worry.',
        ),
      ],
    ),
    Project(
      id: 'taxi-rush',
      title: 'Taxi Rush',
      tagline: 'Experience the taxi rush life of addis from your phone.',
      summary:
          'An interactive tiktok live game which viewers can interact  '
          'by liking, commenting, and gifting.',
      status: ProjectStatus.github,
      year: '2026',
      platforms: ['Web'],
      techStack: ['JS'],
      icon: Icons.gamepad,
      accent: Color.fromARGB(255, 15, 119, 142),
      githubUrl: 'https://github.com/birukabrha/taxi_rush',
      media: ProjectMedia.video(
        '$_githubMediaBase/bulk_sms.mp4',
        poster: '$_githubMediaBase/bulk_sms_poster.png',
      ),
      features: [
        ProjectFeature(
          title: 'Interactive Gameplay',
          description:
              'Likes, Comments and Gifting allow users to interact with the visuals.',
          icon: Icons.card_giftcard,
        ),
        ProjectFeature(
          title: 'Leaderboard',
          description:
              'Separate leaderboard for gifters as well as viewrs that engage without gifting for better retention',
          icon: Icons.leaderboard,
        ),
      ],
      notes: [
        TechNote(
          title: 'Architecture',
          body: 'Tiktok activities are livestreamed and incroporated',
        ),
        TechNote(title: 'State Management', body: ''),
      ],
    ),
    Project(
      id: 'bulk-sms',
      title: 'Bulk SMS Sender',
      tagline: 'Allows to send bulk SMS.',
      summary:
          'Bulk SMS feature with csv/excel upload support '
          'and automatic failed message retry functionality.',
      status: ProjectStatus.github,
      year: '2023',
      platforms: ['Desktop'],
      techStack: ['Flutter', 'GetX'],
      icon: Icons.sms_outlined,
      accent: AppColors.live,
      githubUrl: 'https://github.com/birukabrha/bulk_sms',
      media: ProjectMedia.video(
        '$_githubMediaBase/bulk_sms.mp4',
        poster: '$_githubMediaBase/bulk_sms_poster.png',
      ),
      features: [
        ProjectFeature(
          title: 'Bulk SMS',
          description:
              'CSV, Excel file upload and bulk SMS sending for promotional purposes.',
          icon: Icons.ads_click_rounded,
        ),
      ],
      notes: [
        TechNote(
          title: 'Architecture',
          body:
              'File upload, automatic retry on failed messages, detailed report.',
        ),
        TechNote(title: 'State Management', body: 'GetX'),
      ],
    ),
    Project(
      id: 'app-clones',
      title: 'App Clones',
      tagline: 'Sharpen UI Implementation.',
      summary:
          'UI clones of multiple mobile applications '
          'to help sharpen my UI/UX understanding and implementation for cross-platform compatiability.',
      status: ProjectStatus.github,
      year: '2024-2025',
      platforms: ['Android', 'iOS'],
      techStack: ['Flutter', 'GetX'],
      icon: Icons.display_settings,
      accent: AppColors.coral,
      githubUrl: 'https://github.com/your-username/canvas-sync', // TODO
      media: ProjectMedia.video(
        '$_githubMediaBase/app_clones.mp4',
        poster: '$_githubMediaBase/app_clones_poster.png',
      ),
      features: [
        ProjectFeature(
          title: 'BeU Clone',
          description: 'BeU food delivery application UI Clone.',
          icon: Icons.ads_click_rounded,
        ),
        ProjectFeature(
          title: 'LinkedIn Clone',
          description: 'Linkedin UI clone, fully functional pages.',
          icon: Icons.brush_rounded,
        ),
        ProjectFeature(
          title: 'Netflix Clone',
          description:
              'Netflix UI clone with animations and navigations fully functional.',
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
          title: 'State Management',
          body:
              'GetX for simple state management, especially for BeU which has cart and checkout features',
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
