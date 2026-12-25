import 'package:material_ui/material_ui.dart';

import 'spacing.dart';

// Three colours: black, white and the yellow of the Meskel flower.
// Black is for things you press. Yellow marks what is yours or selected.
const _yellow = Color(0xFFFFC91F);
const _black = Color(0xFF171717);
const _white = Color(0xFFFFFFFF);

const _light = ColorScheme(
  brightness: Brightness.light,
  primary: _black,
  onPrimary: _white,
  primaryContainer: _yellow,
  onPrimaryContainer: _black,
  secondary: _black,
  onSecondary: _white,
  secondaryContainer: _yellow,
  onSecondaryContainer: _black,
  // The second ring.
  tertiary: _yellow,
  onTertiary: _black,
  error: Color(0xFFB3261E),
  onError: _white,
  surface: _white,
  onSurface: _black,
  onSurfaceVariant: Color(0xFF5C5C5C),
  surfaceContainerLow: Color(0xFFF3F3F3),
  surfaceContainer: _white,
  surfaceContainerHigh: Color(0xFFF3F3F3),
  surfaceContainerHighest: Color(0xFFE2E2E2),
  outline: Color(0xFF767676),
  outlineVariant: Color(0xFFD6D6D6),
);

/// On a black screen the buttons turn yellow, so they still stand out.
const _dark = ColorScheme(
  brightness: Brightness.dark,
  primary: _yellow,
  onPrimary: _black,
  primaryContainer: _yellow,
  onPrimaryContainer: _black,
  secondary: _yellow,
  onSecondary: _black,
  secondaryContainer: _yellow,
  onSecondaryContainer: _black,
  tertiary: _white,
  onTertiary: _black,
  error: Color(0xFFF2B8B5),
  onError: _black,
  surface: _black,
  onSurface: Color(0xFFF2F2F2),
  onSurfaceVariant: Color(0xFFB0B0B0),
  surfaceContainerLow: Color(0xFF242424),
  surfaceContainer: _black,
  surfaceContainerHigh: Color(0xFF242424),
  surfaceContainerHighest: Color(0xFF3A3A3A),
  outline: Color(0xFF8C8C8C),
  outlineVariant: Color(0xFF444444),
);

ThemeData buildTheme(Brightness brightness) {
  final colors = brightness == Brightness.light ? _light : _dark;
  final base = ThemeData(colorScheme: colors);
  final text = base.textTheme;
  final rounded = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(AppRadius.m),
  );
  const buttonSize = Size(64, 52);

  return base.copyWith(
    // Four sizes, each about 1.25 times the one below: 13, 16, 20, 25.
    textTheme: text.copyWith(
      headlineSmall: text.headlineSmall?.copyWith(
        fontSize: 25,
        fontWeight: FontWeight.w600,
      ),
      titleLarge: text.titleLarge?.copyWith(
        fontSize: 20,
        fontWeight: FontWeight.w600,
      ),
      titleMedium: text.titleMedium?.copyWith(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        letterSpacing: 0,
      ),
      bodyLarge: text.bodyLarge?.copyWith(fontSize: 16, letterSpacing: 0),
      bodyMedium: text.bodyMedium?.copyWith(fontSize: 16, letterSpacing: 0),
      bodySmall: text.bodySmall?.copyWith(
        fontSize: 13,
        letterSpacing: 0,
        color: colors.onSurfaceVariant,
      ),
      labelLarge: text.labelLarge?.copyWith(fontSize: 16, letterSpacing: 0),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: colors.surface,
      scrolledUnderElevation: 0,
      centerTitle: false,
    ),
    dividerTheme: DividerThemeData(color: colors.outlineVariant, space: 1),
    cardTheme: CardThemeData(
      color: colors.surfaceContainerLow,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: rounded,
      clipBehavior: Clip.antiAlias,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(minimumSize: buttonSize, shape: rounded),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(minimumSize: buttonSize, shape: rounded),
    ),
    inputDecorationTheme: InputDecorationThemeData(
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.m),
      ),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      linearTrackColor: colors.surfaceContainerHighest,
    ),
    chipTheme: ChipThemeData(
      shape: rounded,
      side: BorderSide(color: colors.outlineVariant),
      showCheckmark: false,
    ),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
  );
}
