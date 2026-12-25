/// The 8 dp grid. Use these instead of plain numbers.
abstract final class AppSpacing {
  static const double xs = 4;
  static const double s = 8;
  static const double m = 16;
  static const double l = 24;
  static const double xl = 32;
}

/// Corner radius for cards, buttons and fields.
abstract final class AppRadius {
  static const double m = 6;
}

/// Window width classes from Material 3.
abstract final class Breakpoints {
  /// Below this width the app looks like a phone app.
  static const double medium = 600;

  /// From this width there is room for two panes.
  static const double expanded = 840;
}
