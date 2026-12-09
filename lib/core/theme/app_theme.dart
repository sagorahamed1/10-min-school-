import 'package:flutter/material.dart';

/// Spacing scale and a few semantic colours that Material's ColorScheme has no slot for.
@immutable
class AppTokens extends ThemeExtension<AppTokens> {
  const AppTokens({
    required this.unreadSurface,
    required this.unreadAccent,
    required this.danger,
  });

  final Color unreadSurface;
  final Color unreadAccent;
  final Color danger;

  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double radius = 16;

  @override
  AppTokens copyWith({
    Color? unreadSurface,
    Color? unreadAccent,
    Color? danger,
  }) => AppTokens(
    unreadSurface: unreadSurface ?? this.unreadSurface,
    unreadAccent: unreadAccent ?? this.unreadAccent,
    danger: danger ?? this.danger,
  );

  @override
  AppTokens lerp(AppTokens? other, double t) {
    if (other == null) return this;
    return AppTokens(
      unreadSurface: Color.lerp(unreadSurface, other.unreadSurface, t)!,
      unreadAccent: Color.lerp(unreadAccent, other.unreadAccent, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
    );
  }
}

extension AppThemeContext on BuildContext {
  AppTokens get tokens => Theme.of(this).extension<AppTokens>()!;
  ColorScheme get colors => Theme.of(this).colorScheme;
  TextTheme get text => Theme.of(this).textTheme;
}

abstract final class AppTheme {
  static const _teal = Color(0xFF0891B2);
  static const _tint = Color(0xFFE6F6FA);
  static const _ink = Color(0xFF0F2530);
  static const _red = Color(0xFFE5484D);

  static ThemeData get light => _build(
    ColorScheme.fromSeed(seedColor: _teal).copyWith(
      primary: _teal,
      onPrimary: Colors.white,
      surface: Colors.white,
      onSurface: _ink,
      error: _red,
      primaryContainer: _tint,
      onPrimaryContainer: _ink,
    ),
    const AppTokens(unreadSurface: _tint, unreadAccent: _teal, danger: _red),
    scaffold: const Color(0xFFF6FAFB),
  );

  static ThemeData get dark => _build(
    ColorScheme.fromSeed(
      seedColor: _teal,
      brightness: Brightness.dark,
    ).copyWith(
      primary: const Color(0xFF38BDD8),
      onPrimary: _ink,
      surface: const Color(0xFF14232B),
      onSurface: const Color(0xFFE6F1F5),
      error: const Color(0xFFFF7478),
      primaryContainer: const Color(0xFF123743),
      onPrimaryContainer: const Color(0xFFE6F6FA),
    ),
    const AppTokens(
      unreadSurface: Color(0xFF123743),
      unreadAccent: Color(0xFF38BDD8),
      danger: Color(0xFFFF7478),
    ),
    scaffold: const Color(0xFF0C171D),
  );

  static ThemeData _build(
    ColorScheme scheme,
    AppTokens tokens, {
    required Color scaffold,
  }) {
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scaffold,
      extensions: [tokens],
      appBarTheme: AppBarTheme(
        backgroundColor: scaffold,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: scheme.onSurface,
          fontSize: 22,
          fontWeight: FontWeight.w700,
        ),
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
      ),
      chipTheme: ChipThemeData(
        side: BorderSide(color: scheme.outlineVariant),
        shape: const StadiumBorder(),
      ),
    );
  }
}
