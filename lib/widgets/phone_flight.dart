import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../controllers/motion_controller.dart';
import '../controllers/portfolio_controller.dart';
import '../utils/responsive.dart';
import 'hero_chips.dart';
import 'phone_frame.dart';
import 'reveal.dart';
import 'showcase_screen.dart';

/// The featured app's phone, flown by scroll position:
///
///   hero slot  →  center stage (bigger, facing forward)  →  featured slot
///
/// The hero and featured sections only reserve empty slots
/// ([PortfolioController.heroPhoneKey] / [PortfolioController.featuredPhoneKey]);
/// this overlay paints the one real phone on top of the page.
///
/// Positions are resolved in the paint phase (via [Flow]), after the scroll
/// view has laid out, so the phone never lags a frame behind the content.
class PhoneFlight extends StatefulWidget {
  const PhoneFlight({super.key});

  /// Mobile keeps its static, bezel-less card; reduced motion keeps both
  /// phones in place.
  ///
  /// Reads the reduced-motion Rx first, unconditionally, so an enclosing
  /// `Obx` always has something to observe.
  static bool enabledFor(BuildContext context) {
    final reduced = MotionController.to.reduceMotion.value;
    return !reduced && !context.isMobileLayout;
  }

  /// The phone is built once at this width and scaled into place.
  static const double baseWidth = 400;
  static const double baseHeight = baseWidth / PhoneFrame.aspect;
  static const double glowSize = baseWidth * 1.8;

  @override
  State<PhoneFlight> createState() => _PhoneFlightState();
}

/// Where the phone is for a given scroll position.
class _Pose {
  const _Pose({
    required this.rect,
    required this.progress,
    this.rotateX = 0,
    this.rotateY = 0,
    this.glow = 0,
  });

  final Rect rect;
  final double progress;
  final double rotateX;
  final double rotateY;
  final double glow;
}

class _PhoneFlightState extends State<PhoneFlight> {
  final _flowKey = GlobalKey();

  /// Bumped when a slot moved without a scroll (fonts loading, resize…).
  final _layoutTick = ValueNotifier(0);

  /// Splash screen on the way in; feature tour once it lands.
  final _showTour = ValueNotifier(false);

  Rect? _paintedFrom;
  Rect? _paintedTo;

  PortfolioController get _c => PortfolioController.to;
  MotionController get _motion => MotionController.to;

  // Progress milestones: fly to center, hold, then fly to the featured slot.
  static const _reachCenter = 0.38;
  static const _leaveCenter = 0.62;

  @override
  void initState() {
    super.initState();
    SchedulerBinding.instance.addPostFrameCallback(_afterFrame);
  }

  @override
  void dispose() {
    _layoutTick.dispose();
    _showTour.dispose();
    super.dispose();
  }

  /// Runs after every frame that happens anyway (never schedules one by
  /// itself, so the page can still go idle).
  void _afterFrame(Duration _) {
    if (!mounted) return;
    SchedulerBinding.instance.addPostFrameCallback(_afterFrame);

    final from = _slot(_c.heroPhoneKey);
    final to = _slot(_c.featuredPhoneKey);
    if (!_same(from, _paintedFrom) || !_same(to, _paintedTo)) {
      _layoutTick.value++;
    }
    final size = _flowBox?.size;
    if (size != null) {
      final pose = _pose(size);
      if (pose != null) _showTour.value = pose.progress > 0.75;
    }
  }

  static bool _same(Rect? a, Rect? b) {
    if (a == null || b == null) return a == b;
    return (a.left - b.left).abs() < 0.5 &&
        (a.top - b.top).abs() < 0.5 &&
        (a.width - b.width).abs() < 0.5;
  }

  RenderBox? get _flowBox {
    final box = _flowKey.currentContext?.findRenderObject();
    return box is RenderBox && box.attached && box.hasSize ? box : null;
  }

  /// A slot's rect in this overlay's coordinates.
  Rect? _slot(GlobalKey key) {
    final flow = _flowBox;
    final box = key.currentContext?.findRenderObject();
    if (flow == null || box is! RenderBox || !box.attached || !box.hasSize) {
      return null;
    }
    Offset map(Offset o) => flow.globalToLocal(box.localToGlobal(o));
    return Rect.fromPoints(
      map(Offset.zero),
      map(box.size.bottomRight(Offset.zero)),
    );
  }

  _Pose? _pose(Size size) {
    final from = _slot(_c.heroPhoneKey);
    final to = _slot(_c.featuredPhoneKey);
    _paintedFrom = from;
    _paintedTo = to;
    if (from == null && to == null) return null;
    if (from == null) return _Pose(rect: to!, progress: 1);
    if (to == null) return _Pose(rect: from, progress: 0);

    final sc = _c.scrollController;
    final scroll = sc.hasClients ? sc.offset : 0.0;

    // Lands when the featured slot is vertically centered in the viewport.
    final landAt = (to.top + scroll) - (size.height - to.height) / 2;
    final p = landAt <= 1 ? 1.0 : (scroll / landAt).clamp(0.0, 1.0);

    final centerWidth = ((size.height - 160) * PhoneFrame.aspect).clamp(
      260.0,
      PhoneFlight.baseWidth,
    );
    final center = Rect.fromCenter(
      center: Offset(size.width / 2, size.height / 2 + 24),
      width: centerWidth,
      height: centerWidth / PhoneFrame.aspect,
    );

    const ease = Curves.easeInOutCubic;

    if (p <= _reachCenter) {
      final t = ease.transform(p / _reachCenter);
      // The hero's idle float and 3D tilt fade out as it lifts off.
      final hero = 1 - t;
      final a = _motion.ambient.value * 2 * math.pi;
      final rect = Rect.lerp(from, center, t)!;
      return _Pose(
        rect: rect.shift(Offset(0, math.sin(a) * 10 * hero)),
        progress: p,
        rotateY: (-0.18 + math.sin(a + 1) * 0.04) * hero,
        rotateX: 0.06 * hero,
        glow: t,
      );
    }
    if (p < _leaveCenter) {
      return _Pose(rect: center, progress: p, glow: 1);
    }
    final t = ease.transform((p - _leaveCenter) / (1 - _leaveCenter));
    return _Pose(
      rect: Rect.lerp(center, to, t)!,
      progress: p,
      // A slight turn while it swings across to the left.
      rotateY: 0.22 * math.sin(math.pi * t),
      glow: 1 - t,
    );
  }

  /// Forwards mouse-wheel scrolling over the phone to the page.
  void _forwardScroll(PointerSignalEvent e) {
    if (e is! PointerScrollEvent) return;
    final sc = _c.scrollController;
    if (!sc.hasClients) return;
    GestureBinding.instance.pointerSignalResolver.register(e, (event) {
      sc.position.pointerScroll((event as PointerScrollEvent).scrollDelta.dy);
    });
  }

  @override
  Widget build(BuildContext context) {
    final app = _c.featured;
    final splash = AppSplashScreen(project: app);
    final tour = ShowcaseScreen(project: app);
    // Only a real recording is interactive (tap to play); otherwise let
    // every pointer event fall through to the page.
    final interactive = app.media.hasMedia;

    final glow = DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            app.accent.withValues(alpha: 0.28),
            app.accent.withValues(alpha: 0.0),
          ],
        ),
      ),
    );

    Widget phone = EnterOnMount(
      delay: const Duration(milliseconds: 450),
      duration: const Duration(milliseconds: 1200),
      scaleFrom: 0.88,
      offset: const Offset(60, 30),
      child: RepaintBoundary(
        child: PhoneFrame(
          width: PhoneFlight.baseWidth,
          glowColor: app.accent,
          child: ValueListenableBuilder<bool>(
            valueListenable: _showTour,
            builder: (context, showTour, _) => AnimatedSwitcher(
              duration: _motion.dur(500),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              child: showTour
                  ? KeyedSubtree(key: const ValueKey('tour'), child: tour)
                  : KeyedSubtree(key: const ValueKey('splash'), child: splash),
            ),
          ),
        ),
      ),
    );
    phone = interactive
        ? Listener(onPointerSignal: _forwardScroll, child: phone)
        : IgnorePointer(child: phone);

    return Flow(
      key: _flowKey,
      clipBehavior: Clip.none,
      delegate: _FlightDelegate(
        pose: _pose,
        chipsOrigin: () => _slot(_c.heroChipsKey)?.topLeft,
        repaint: Listenable.merge([
          _c.scrollController,
          _motion.ambient,
          _layoutTick,
        ]),
      ),
      children: [
        IgnorePointer(child: glow),
        phone,
        IgnorePointer(
          child: HeroChips(
            phoneWidth: context.isDesktopLayout
                ? HeroChips.desktopPhoneWidth
                : HeroChips.tabletPhoneWidth,
            scroll: _c.scrollController,
          ),
        ),
      ],
    );
  }
}

class _FlightDelegate extends FlowDelegate {
  _FlightDelegate({
    required this.pose,
    required this.chipsOrigin,
    required super.repaint,
  });

  final _Pose? Function(Size) pose;
  final Offset? Function() chipsOrigin;

  @override
  BoxConstraints getConstraintsForChild(int i, BoxConstraints constraints) =>
      switch (i) {
        0 => BoxConstraints.tight(const Size.square(PhoneFlight.glowSize)),
        1 => BoxConstraints.tight(
          const Size(PhoneFlight.baseWidth, PhoneFlight.baseHeight),
        ),
        // Hero chips size themselves.
        _ => const BoxConstraints(),
      };

  @override
  void paintChildren(FlowPaintingContext context) {
    final p = pose(context.size);
    if (p == null) return;
    final c = p.rect.center;
    final k = p.rect.width / PhoneFlight.baseWidth;

    if (p.glow > 0.01) {
      context.paintChild(
        0,
        opacity: p.glow.clamp(0.0, 1.0),
        transform: Matrix4.translationValues(c.dx, c.dy, 0)
          ..scaleByDouble(k, k, 1, 1)
          ..translateByDouble(
            -PhoneFlight.glowSize / 2,
            -PhoneFlight.glowSize / 2,
            0,
            1,
          ),
      );
    }

    context.paintChild(
      1,
      transform: Matrix4.translationValues(c.dx, c.dy, 0)
        ..multiply(Matrix4.identity()..setEntry(3, 2, 0.001))
        ..rotateY(p.rotateY)
        ..rotateX(p.rotateX)
        ..scaleByDouble(k, k, 1, 1)
        ..translateByDouble(
          -PhoneFlight.baseWidth / 2,
          -PhoneFlight.baseHeight / 2,
          0,
          1,
        ),
    );

    // Hero chips last, so they always sit above the phone.
    final origin = chipsOrigin();
    if (origin != null) {
      context.paintChild(
        2,
        transform: Matrix4.translationValues(origin.dx, origin.dy, 0),
      );
    }
  }

  @override
  bool shouldRepaint(_FlightDelegate old) => true;
}
