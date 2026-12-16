import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:my_portfolio/controllers/motion_controller.dart';
import 'package:my_portfolio/controllers/portfolio_controller.dart';
import 'package:my_portfolio/main.dart';
import 'package:my_portfolio/models/project.dart';
import 'package:my_portfolio/models/section.dart';

/// Smoke test: boots the full app at mobile / tablet / desktop widths,
/// scrolls through every section, flips filters, opens a project and the
/// mobile drawer. Fails on any layout overflow or exception.
void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  /// pump(duration) is a single frame; animations need a sequence of them.
  Future<void> settle(WidgetTester tester, [int frames = 12]) async {
    for (var i = 0; i < frames; i++) {
      await tester.pump(const Duration(milliseconds: 150));
    }
  }

  for (final size in const [Size(390, 844), Size(900, 1000), Size(1440, 900)]) {
    testWidgets('renders at ${size.width.toInt()}px', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(const PortfolioApp());
      await settle(tester, 20);
      expect(find.text('Lost & Found', skipOffstage: false), findsWidgets);

      final c = PortfolioController.to;
      for (final s in Section.values) {
        c.scrollToSection(s);
        await settle(tester);
        expect(c.activeSection.value, s);
      }
      // Performance regression guard: once the hero is off screen and all
      // transitions have finished, nothing may keep scheduling frames.
      c.scrollToSection(Section.about);
      await settle(tester, 20);
      expect(
        tester.binding.hasScheduledFrame,
        isFalse,
        reason: 'page should be idle when nothing is animating',
      );

      for (final f in ProjectFilter.values) {
        c.setFilter(f);
        await settle(tester);
        expect(
          find.byType(Card).evaluate().length,
          0,
        ); // sanity: no stray Cards
      }
      c.toggleExpanded('pulse-chat');
      await settle(tester);

      c.openProject(c.allProjects[1]);
      await settle(tester, 20);
      expect(Get.currentRoute, '/project/pulse-chat');
      expect(
        find.text('Architecture & problem solving', skipOffstage: false),
        findsOneWidget,
      );
      Get.back();
      await settle(tester, 20);

      if (size.width < 600) {
        c.toggleDrawer();
        await settle(tester);
        c.closeDrawer();
        await settle(tester);
      }

      // Tear down the permanent controllers (they own tickers and timers).
      await tester.pumpWidget(const SizedBox());
      Get.delete<PortfolioController>(force: true);
      Get.delete<MotionController>(force: true);
      Get.reset();
    });
  }
}
