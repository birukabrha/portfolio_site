import 'package:flutter/widgets.dart';

enum LayoutSize { mobile, tablet, desktop }

abstract final class Breakpoints {
  /// Below this width → mobile layout.
  static const double mobile = 600;

  /// Above this width → desktop layout.
  static const double desktop = 1200;

  /// Content never stretches beyond this on wide screens.
  static const double maxContentWidth = 1200;

  static LayoutSize typeFor(double width) {
    if (width < mobile) return LayoutSize.mobile;
    if (width <= desktop) return LayoutSize.tablet;
    return LayoutSize.desktop;
  }
}

extension ResponsiveContext on BuildContext {
  double get screenWidth => MediaQuery.sizeOf(this).width;
  LayoutSize get layoutSize => Breakpoints.typeFor(screenWidth);
  bool get isMobileLayout => layoutSize == LayoutSize.mobile;
  bool get isTabletLayout => layoutSize == LayoutSize.tablet;
  bool get isDesktopLayout => layoutSize == LayoutSize.desktop;

  /// Horizontal page gutter that scales with the viewport.
  double get pageGutter => switch (layoutSize) {
    LayoutSize.mobile => 20,
    LayoutSize.tablet => 40,
    LayoutSize.desktop => 48,
  };

  /// Picks a value per breakpoint.
  T responsive<T>({required T mobile, T? tablet, required T desktop}) =>
      switch (layoutSize) {
        LayoutSize.mobile => mobile,
        LayoutSize.tablet => tablet ?? desktop,
        LayoutSize.desktop => desktop,
      };
}
