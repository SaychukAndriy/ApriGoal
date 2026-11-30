import 'package:flutter/material.dart';

/// Стримана палітра ApriGoal.
abstract final class ApriGoalColors {
  static const LinearGradient onboardingGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFFFFEEE0), // теплий персиковий
      Color(0xFFFAFAF8), // білий центр (наш фон)
      Color(0xFFE8F5E0), // теплий зелений (наш колір)
    ],
    stops: [0.0, 0.5, 1.0],
  );

  static const Color primary = Color(0xFF2D5A27);
  static const Color primaryLight = Color(0xFF4A8C3F);
  static const Color accent = Color(0xFFC8541A);
  static const Color background = Color(0xFFFAFAF8);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFF2F2F0);
  static const Color textPrimary = Color(0xFF1C1C1E);
  static const Color textSecondary = Color(0xFF6B6B6B);
  static const Color textHint = Color(0xFF9B9B9B);
  static const Color divider = Color(0xFFE5E5E5);
  static const Color success = Color(0xFF34C759);
  static const Color error = Color(0xFFFF3B30);
}

ThemeData buildApriGoalTheme() {
  final scheme = ColorScheme.light(
    primary: ApriGoalColors.primary,
    secondary: ApriGoalColors.primaryLight,
    surface: ApriGoalColors.surface,
    error: ApriGoalColors.error,
    onPrimary: Colors.white,
    onSecondary: Colors.white,
    onSurface: ApriGoalColors.textPrimary,
    onError: Colors.white,
    outline: ApriGoalColors.divider,
  );

  final cardShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(12),
    side: const BorderSide(color: ApriGoalColors.divider),
  );

  final inputRadius = BorderRadius.circular(12);
  final borderSide = const BorderSide(color: ApriGoalColors.divider);
  final focusedBorderSide = BorderSide(
    color: ApriGoalColors.primary,
    width: 1.5,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: ApriGoalColors.background,
    appBarTheme: const AppBarTheme(
      elevation: 0,
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,
      backgroundColor: ApriGoalColors.surface,
      foregroundColor: ApriGoalColors.textPrimary,
      centerTitle: true,
    ),
    cardTheme: CardThemeData(
      color: ApriGoalColors.surface,
      elevation: 0,
      shape: cardShape,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: ApriGoalColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: ApriGoalColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: ApriGoalColors.surfaceVariant,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: inputRadius,
        borderSide: borderSide,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: inputRadius,
        borderSide: borderSide,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: inputRadius,
        borderSide: focusedBorderSide,
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: inputRadius,
        borderSide: const BorderSide(color: ApriGoalColors.error),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: inputRadius,
        borderSide: const BorderSide(color: ApriGoalColors.error, width: 1.5),
      ),
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: ApriGoalColors.surface,
      selectedItemColor: ApriGoalColors.primary,
      unselectedItemColor: ApriGoalColors.textSecondary,
      elevation: 0,
      type: BottomNavigationBarType.fixed,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: ApriGoalColors.surface,
      elevation: 0,
      shadowColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      indicatorColor: ApriGoalColors.primary.withValues(alpha: 0.12),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return const IconThemeData(color: ApriGoalColors.primary);
        }
        return const IconThemeData(color: ApriGoalColors.textSecondary);
      }),
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: ApriGoalColors.primary,
          );
        }
        return const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: ApriGoalColors.textSecondary,
        );
      }),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: ApriGoalColors.accent,
      foregroundColor: Colors.white,
    ),
    dividerTheme: const DividerThemeData(
      color: ApriGoalColors.divider,
      thickness: 1,
    ),
  );
}
