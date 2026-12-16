import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/motion_controller.dart';
import '../controllers/portfolio_controller.dart';
import '../models/section.dart';
import '../widgets/ambient_background.dart';
import '../widgets/phone_flight.dart';
import 'sections/about_section.dart';
import 'sections/contact_section.dart';
import 'sections/featured_app_section.dart';
import 'sections/hero_section.dart';
import 'sections/projects_section.dart';
import 'shell/mobile_drawer.dart';
import 'shell/nav_bar.dart';

/// Single-page portfolio. Layer order (back → front):
/// ambient parallax background → scrolling sections → flying phone →
/// nav bar →
/// scroll progress → mobile drawer.
class HomeView extends GetView<PortfolioController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final motion = MotionController.to;
    motion.syncSystemPreference(MediaQuery.disableAnimationsOf(context));
    controller.onFirstLayout();

    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          controller.updateScreen(constraints.maxWidth);

          return Stack(
            fit: StackFit.expand,
            children: [
              const Positioned.fill(child: AmbientBackground()),
              // One sliver per section: off-screen sections aren't painted,
              // and each sits behind its own RepaintBoundary.
              Positioned.fill(
                child: CustomScrollView(
                  controller: controller.scrollController,
                  slivers: [
                    _section(Section.home, const HeroSection()),
                    _section(Section.featured, const FeaturedAppSection()),
                    _section(Section.projects, const ProjectsSection()),
                    _section(Section.about, const AboutSection()),
                    _section(Section.contact, const ContactSection()),
                  ],
                ),
              ),
              // The featured app's phone, flown from the hero to the
              // featured section as the page scrolls.
              Positioned.fill(
                child: Obx(
                  () => PhoneFlight.enabledFor(context)
                      ? const PhoneFlight()
                      : const SizedBox.shrink(),
                ),
              ),
              const Positioned(top: 0, left: 0, right: 0, child: NavBar()),
              const Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: ScrollProgressBar(),
              ),
              Positioned.fill(
                child: Obx(
                  () => controller.useDrawer
                      ? const MobileDrawer()
                      : const SizedBox.shrink(),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _section(Section s, Widget child) => SliverToBoxAdapter(
    child: RepaintBoundary(
      child: KeyedSubtree(key: controller.sectionKeys[s], child: child),
    ),
  );
}
