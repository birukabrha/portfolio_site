import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../data/portfolio_data.dart';
import '../models/profile.dart';
import '../models/project.dart';
import '../models/section.dart';
import '../utils/responsive.dart';
import 'motion_controller.dart';

/// App-wide UI state: navigation, scroll position, filtering, selection,
/// featured-app showcase stage and responsive shell (drawer vs. nav bar).
class PortfolioController extends GetxController {
  static PortfolioController get to => Get.find();

  MotionController get _motion => MotionController.to;

  // ── Content ────────────────────────────────────────────────────────────
  Profile get profile => PortfolioData.profile;
  Project get featured => PortfolioData.foundThis;
  List<Project> get allProjects => PortfolioData.projects;

  // ── Scroll & sections ──────────────────────────────────────────────────
  final scrollController = ScrollController();
  final Map<Section, GlobalKey> sectionKeys = {
    for (final s in Section.values) s: GlobalKey(debugLabel: s.name),
  };

  final activeSection = Section.home.obs;

  /// Empty slots the flying featured-app phone travels between
  /// (see `PhoneFlight`).
  final heroPhoneKey = GlobalKey(debugLabel: 'hero-phone');
  final featuredPhoneKey = GlobalKey(debugLabel: 'featured-phone');

  /// Where the hero's floating chips sit (painted above the flying phone).
  final heroChipsKey = GlobalKey(debugLabel: 'hero-chips');

  /// True once the page has scrolled past the top — nav bar gets a backdrop.
  final isScrolled = false.obs;

  /// Whether the featured-app section is on screen (its tour only auto-plays
  /// while visible, so off-screen timers never force repaints).
  final featuredInView = false.obs;

  /// Scroll progress 0..1, read directly by widgets that listen to
  /// [scrollController] (no per-pixel Rx updates → no per-pixel rebuilds).
  double get scrollProgress {
    if (!scrollController.hasClients) return 0;
    final pos = scrollController.position;
    if (!pos.hasContentDimensions || pos.maxScrollExtent <= 0) return 0;
    return (pos.pixels / pos.maxScrollExtent).clamp(0.0, 1.0);
  }

  bool _scrollingProgrammatically = false;

  void scrollToSection(Section section) {
    closeDrawer();
    activeSection.value = section;
    final ctx = sectionKeys[section]?.currentContext;
    if (ctx == null) return;
    _scrollingProgrammatically = true;
    Scrollable.ensureVisible(
      ctx,
      duration: _motion.reduceMotion.value
          ? const Duration(milliseconds: 1)
          : const Duration(milliseconds: 900),
      curve: Curves.easeInOutCubicEmphasized,
    ).whenComplete(() {
      _scrollingProgrammatically = false;
      _runScrollChecks();
    });
  }

  // Scroll events can arrive far faster than frames on slow devices, so the
  // geometry checks are throttled (with a trailing call so the final position
  // is always evaluated).
  static const _checkInterval = Duration(milliseconds: 90);
  final _sinceCheck = Stopwatch()..start();
  Timer? _trailingCheck;

  void _onScroll() {
    if (!scrollController.hasClients) return;
    isScrolled.value = scrollController.offset > 24;
    if (_sinceCheck.elapsed >= _checkInterval) {
      _runScrollChecks();
    } else {
      _trailingCheck?.cancel();
      _trailingCheck = Timer(_checkInterval, _runScrollChecks);
    }
  }

  void _runScrollChecks() {
    _trailingCheck?.cancel();
    _sinceCheck.reset();
    if (!scrollController.hasClients) return;
    final pos = scrollController.position;
    final vh = pos.viewportDimension;

    _motion.heroInView.value = pos.pixels < vh * 0.85;
    featuredInView.value = _isOnScreen(Section.featured, vh);
    _motion.checkReveals(vh);
    if (!_scrollingProgrammatically) _updateActiveSection(pos);
  }

  bool _isOnScreen(Section s, double vh) {
    final box = sectionKeys[s]?.currentContext?.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return false;
    final top = box.localToGlobal(Offset.zero).dy;
    return top < vh && top + box.size.height > 0;
  }

  void _updateActiveSection(ScrollPosition pos) {
    // At the very bottom, the last section wins even if it's short.
    if (pos.pixels >= pos.maxScrollExtent - 4) {
      activeSection.value = Section.values.last;
      return;
    }
    final probe = pos.viewportDimension * 0.35;
    var current = Section.home;
    for (final s in Section.values) {
      final box = sectionKeys[s]?.currentContext?.findRenderObject();
      if (box is RenderBox && box.attached) {
        if (box.localToGlobal(Offset.zero).dy <= probe) current = s;
      }
    }
    activeSection.value = current;
  }

  bool _firstLayoutDone = false;

  /// Called from the home view after its first frame so blocks already in
  /// view reveal themselves without requiring a scroll.
  void onFirstLayout() {
    if (_firstLayoutDone) return;
    _firstLayoutDone = true;
    WidgetsBinding.instance.addPostFrameCallback((_) => _runScrollChecks());
  }

  // ── Responsive shell ───────────────────────────────────────────────────
  final layoutSize = LayoutSize.desktop.obs;
  final drawerOpen = false.obs;

  bool get useDrawer => layoutSize.value == LayoutSize.mobile;

  /// Safe to call from build: defers the Rx write to after the frame.
  void updateScreen(double width) {
    final type = Breakpoints.typeFor(width);
    if (type == layoutSize.value) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      layoutSize.value = type;
      if (type != LayoutSize.mobile) drawerOpen.value = false;
      _runScrollChecks();
    });
  }

  void toggleDrawer() => drawerOpen.toggle();
  void closeDrawer() => drawerOpen.value = false;

  // ── Project filtering & selection ──────────────────────────────────────
  final filter = ProjectFilter.all.obs;
  final selectedProject = Rxn<Project>();

  /// Cards whose feature list is expanded inline.
  final expandedCards = <String>{}.obs;

  List<Project> get filteredProjects =>
      allProjects.where(filter.value.matches).toList(growable: false);

  int countFor(ProjectFilter f) => allProjects.where(f.matches).length;

  void setFilter(ProjectFilter f) => filter.value = f;

  void toggleExpanded(String id) => expandedCards.contains(id)
      ? expandedCards.remove(id)
      : expandedCards.add(id);

  void openProject(Project project) {
    selectedProject.value = project;
    Get.toNamed('/project/${project.id}');
  }

  /// Used by the detail route; also handles deep links / page refreshes.
  Project? resolveProject(String? id) {
    final p = PortfolioData.byId(id) ?? selectedProject.value;
    if (p != null && selectedProject.value?.id != p.id) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => selectedProject.value = p,
      );
    }
    return p;
  }

  // ── Featured-app showcase stage ────────────────────────────────────────
  final showcaseStage = 0.obs;

  /// Auto-advance pauses once the visitor picks a stage themselves.
  final showcaseAutoPlay = true.obs;
  static const showcaseInterval = Duration(milliseconds: 4500);
  Timer? _showcaseTimer;

  int get showcaseCount => math.max(1, featured.features.length);

  void selectShowcaseStage(int index) {
    showcaseAutoPlay.value = false;
    showcaseStage.value = index;
    _restartShowcaseTimer();
  }

  void resumeShowcase() {
    showcaseAutoPlay.value = true;
    _restartShowcaseTimer();
  }

  void _restartShowcaseTimer() {
    _showcaseTimer?.cancel();
    if (!showcaseAutoPlay.value ||
        _motion.reduceMotion.value ||
        !featuredInView.value) {
      return;
    }
    _showcaseTimer = Timer.periodic(showcaseInterval, (_) {
      showcaseStage.value = (showcaseStage.value + 1) % showcaseCount;
    });
  }

  // ── Lifecycle ──────────────────────────────────────────────────────────
  @override
  void onInit() {
    super.onInit();
    scrollController.addListener(_onScroll);
    _restartShowcaseTimer();
    everAll([
      _motion.reduceMotion,
      featuredInView,
    ], (_) => _restartShowcaseTimer());
  }

  @override
  void onClose() {
    _showcaseTimer?.cancel();
    _trailingCheck?.cancel();
    scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.onClose();
  }
}
