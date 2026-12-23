import 'package:material_ui/material_ui.dart';

const _seed = Color(0xFF2456D6);

ThemeData buildTheme(Brightness brightness) {
  final isLight = brightness == Brightness.light;

  // One accent colour. Surfaces stay neutral so the main action stands out.
  final colors =
      ColorScheme.fromSeed(
        seedColor: _seed,
        brightness: brightness,
        dynamicSchemeVariant: DynamicSchemeVariant.fidelity,
      ).copyWith(
        primary: isLight ? _seed : null,
        // The second ring. Green next to blue stays clear for colour-blind users.
        tertiary: isLight ? const Color(0xFF0B8A6F) : const Color(0xFF5FD4B5),
        // Quiet tints for selected chips and highlighted cards.
        primaryContainer: isLight
            ? const Color(0xFFDFE7FC)
            : const Color(0xFF24345F),
        onPrimaryContainer: isLight
            ? const Color(0xFF122B6B)
            : const Color(0xFFDFE7FC),
        secondaryContainer: isLight
            ? const Color(0xFFDFE7FC)
            : const Color(0xFF24345F),
        onSecondaryContainer: isLight
            ? const Color(0xFF122B6B)
            : const Color(0xFFDFE7FC),
        surface: isLight ? const Color(0xFFFFFFFF) : const Color(0xFF131416),
        surfaceContainerLow: isLight
            ? const Color(0xFFF4F5F7)
            : const Color(0xFF1C1E21),
        surfaceContainer: isLight
            ? const Color(0xFFF4F5F7)
            : const Color(0xFF1C1E21),
        surfaceContainerHigh: isLight
            ? const Color(0xFFF4F5F7)
            : const Color(0xFF26292D),
        surfaceContainerHighest: isLight
            ? const Color(0xFFE3E5E9)
            : const Color(0xFF33363B),
      );

  final base = ThemeData(colorScheme: colors);
  final text = base.textTheme;
  final rounded = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(16),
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
    cardTheme: CardThemeData(
      color: colors.surfaceContainerLow,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: rounded,
      clipBehavior: Clip.antiAlias,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(minimumSize: buttonSize),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(minimumSize: buttonSize),
    ),
    inputDecorationTheme: InputDecorationThemeData(
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      linearTrackColor: colors.surfaceContainerHighest,
    ),
    chipTheme: ChipThemeData(
      shape: const StadiumBorder(),
      side: BorderSide(color: colors.outlineVariant),
      showCheckmark: false,
    ),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
  );
}
