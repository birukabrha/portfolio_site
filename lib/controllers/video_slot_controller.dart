import 'package:get/get.dart';
import 'package:video_player/video_player.dart';

import '../models/project.dart';

/// Owns one [VideoPlayerController] for a screen-recording slot.
/// Used with a local (non-global) GetBuilder so it lives exactly as long as
/// the widget showing it.
class VideoSlotController extends GetxController {
  VideoSlotController(this.media);

  final ProjectMedia media;
  VideoPlayerController? player;
  final ready = false.obs;
  final failed = false.obs;

  @override
  void onInit() {
    super.onInit();
    _init();
  }

  Future<void> _init() async {
    final url = media.url;
    if (url == null) return;
    final c = media.isAsset
        ? VideoPlayerController.asset(url)
        : VideoPlayerController.networkUrl(Uri.parse(url));
    player = c;
    try {
      await c.initialize();
      // Browsers only allow autoplay when muted.
      await c.setVolume(0);
      await c.setLooping(true);
      await c.play();
      ready.value = true;
    } catch (_) {
      failed.value = true;
    }
    update();
  }

  void togglePlay() {
    final c = player;
    if (c == null || !ready.value) return;
    c.value.isPlaying ? c.pause() : c.play();
    update();
  }

  void disposePlayer() {
    player?.dispose();
    player = null;
  }

  @override
  void onClose() {
    disposePlayer();
    super.onClose();
  }
}
