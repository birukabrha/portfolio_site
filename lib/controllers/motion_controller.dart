import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

/// Owns everything motion-related so presentation widgets can stay stateless:
///
///  * a global **reduced-motion** switch (auto-synced with the OS setting,
///    user-toggleable from the nav bar),
///  * long-running **ambient tickers** (hero float, pulsing dots) — the
///    controller is the TickerProvider, so no StatefulWidget is needed,
///  * **scroll-reveal** bookkeeping (which blocks have entered the viewport),
///  * **hover / tilt** state for interactive cards and buttons.
///
/// Performance rules (the page must be able to go idle):
///  * ambient loops only tick while the hero is on screen,
///  * hover / tilt / reveal state is stored **per id**, so one hover rebuilds
///    one widget instead of every hoverable widget on the page,
///  * slow devices are detected from real frame timings and switched to a
///    lighter mode (no ambient loops, no parallax, no tilt).
class MotionController extends GetxController with GetTickerProviderStateMixin {
  static MotionController get to => Get.find();

  // ── Reduced motion ─────────────────────────────────────────────────────
  final reduceMotion = false.obs;
  bool _userOverride = false;

  /// Call from a build method with `MediaQuery.disableAnimationsOf(context)`.
  /// Only applies until the visitor flips the toggle themselves.
  void syncSystemPreference(bool systemDisablesAnimations) {
    if (_userOverride || reduceMotion.value == systemDisablesAnimations) return;
    // Defer: we may be called during build.
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => reduceMotion.value = systemDisablesAnimations,
    );
  }

  void toggleReduceMotion() {
    _userOverride = true;
    reduceMotion.toggle();
  }

  /// Duration helper: decorative motion collapses to zero when reduced.
  Duration dur(int ms) =>
      reduceMotion.value ? Duration.zero : Duration(milliseconds: ms);

  // ── Performance mode ───────────────────────────────────────────────────
  /// Set automatically when frames are consistently slow.
  final lowPerformance = false.obs;

  /// True when the hero is (at least partly) visible. Set by the page.
  final heroInView = true.obs;

  /// Decorative-but-costly effects (parallax, 3D tilt, ambient loops).
  bool get richEffects => !reduceMotion.value && !lowPerformance.value;

  final List<int> _frameMicros = [];
  int _slowSamples = 0;

  void _onFrameTimings(List<FrameTiming> timings) {
    for (final t in timings) {
      _frameMicros.add(t.totalSpan.inMicroseconds);
    }
    if (_frameMicros.length < 45) return;
    final sorted = [..._frameMicros]..sort();
    final median = sorted[sorted.length ~/ 2];
    _frameMicros.clear();
    // Two consecutive windows with a median above ~30 fps → go lite.
    _slowSamples = median > 33000 ? _slowSamples + 1 : 0;
    if (_slowSamples >= 2 && !lowPerformance.value) {
      lowPerformance.value = true;
      SchedulerBinding.instance.removeTimingsCallback(_onFrameTimings);
    }
  }

  // ── Ambient tickers ────────────────────────────────────────────────────
  /// 0→1 loop, drives the hero composition float and gradient sweep.
  late final AnimationController ambient;

  /// 0↔1 ping-pong, drives "live" dots.
  late final AnimationController pulse;

  void _syncAmbient() {
    final run = richEffects && heroInView.value;
    if (run) {
      if (!ambient.isAnimating) ambient.repeat();
      if (!pulse.isAnimating) pulse.repeat(reverse: true);
    } else {
      ambient.stop();
      pulse
        ..stop()
        ..value = 1;
    }
  }

  // ── Scroll reveal ──────────────────────────────────────────────────────
  final Map<String, RxBool> _revealed = {};
  final Map<String, BuildContext> _revealTargets = {};

  RxBool revealedOf(String id) => _revealed.putIfAbsent(id, () => false.obs);

  /// Registered by [Reveal] widgets during build (no rebuild triggered).
  void registerReveal(String id, BuildContext context) {
    if (!revealedOf(id).value) _revealTargets[id] = context;
  }

  /// Reveals every registered block whose top edge entered the viewport.
  void checkReveals(double viewportHeight) {
    if (_revealTargets.isEmpty) return;
    final trigger = viewportHeight * 0.92;
    _revealTargets.removeWhere((id, ctx) {
      if (!ctx.mounted) return true;
      final box = ctx.findRenderObject();
      if (box is! RenderBox || !box.attached || !box.hasSize) return false;
      if (box.localToGlobal(Offset.zero).dy < trigger) {
        revealedOf(id).value = true;
        return true;
      }
      return false;
    });
  }

  // ── Hover / tilt ───────────────────────────────────────────────────────
  final Map<String, RxBool> _hovered = {};
  final Map<String, Rx<Offset>> _tilt = {};

  RxBool hoverOf(String id) => _hovered.putIfAbsent(id, () => false.obs);

  /// Pointer position inside a tilt card, normalised to -1..1 on both axes.
  Rx<Offset> tiltOf(String id) => _tilt.putIfAbsent(id, () => Offset.zero.obs);

  bool isHovered(String id) => hoverOf(id).value;

  void hoverEnter(String id) => hoverOf(id).value = true;

  void hoverExit(String id) {
    hoverOf(id).value = false;
    _tilt[id]?.value = Offset.zero;
  }

  void updateTilt(String id, Offset local, Size size) {
    if (!richEffects || size.isEmpty) return;
    // Quantise so tiny pointer jitter doesn't trigger rebuilds.
    double q(double v) => (v * 20).roundToDouble() / 20;
    tiltOf(id).value = Offset(
      q((local.dx / size.width * 2 - 1).clamp(-1.0, 1.0)),
      q((local.dy / size.height * 2 - 1).clamp(-1.0, 1.0)),
    );
  }

  // ── Lifecycle ──────────────────────────────────────────────────────────
  @override
  void onInit() {
    super.onInit();
    ambient = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 14),
    );
    pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
    _syncAmbient();

    everAll([reduceMotion, lowPerformance, heroInView], (_) => _syncAmbient());
    ever<bool>(reduceMotion, (reduced) {
      if (!reduced) return;
      for (final t in _tilt.values) {
        t.value = Offset.zero;
      }
      // Everything visible immediately.
      for (final id in _revealTargets.keys) {
        revealedOf(id).value = true;
      }
      _revealTargets.clear();
    });

    SchedulerBinding.instance.addTimingsCallback(_onFrameTimings);
  }

  @override
  void onClose() {
    SchedulerBinding.instance.removeTimingsCallback(_onFrameTimings);
    ambient.dispose();
    pulse.dispose();
    super.onClose();
  }
}
