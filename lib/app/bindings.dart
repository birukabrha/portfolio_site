import 'package:get/get.dart';

import '../controllers/motion_controller.dart';
import '../controllers/portfolio_controller.dart';

/// Registers app-wide controllers once, before the first route builds.
class AppBinding extends Bindings {
  @override
  void dependencies() {
    // permanent: they outlive individual routes (home ⇄ project detail).
    Get.put(MotionController(), permanent: true);
    Get.put(PortfolioController(), permanent: true);
  }
}
