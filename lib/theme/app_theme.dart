import 'package:flutter/material.dart';

/// App-wide light and dark themes.
abstract final class AppTheme {
  static const Color _seed = Colors.indigo;
  static const Color _darkBackground = Color(0xFF1C1C1E);
  static const Color _darkSurface = Color(0xFF2C2C2E);

  static ThemeData get light {
    final scheme = ColorScheme.fromSeed(
      seedColor: _seed,
      brightness: Brightness.light,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
    );
  }

  static ThemeData get dark {
    final scheme = ColorScheme.fromSeed(
      seedColor: _seed,
      brightness: Brightness.dark,
    ).copyWith(
      surface: _darkSurface,
      surfaceContainerLowest: const Color(0xFF232325),
      surfaceContainerLow: const Color(0xFF2C2C2E),
      surfaceContainer: const Color(0xFF333336),
      surfaceContainerHigh: const Color(0xFF3A3A3C),
      surfaceContainerHighest: const Color(0xFF48484A),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: _darkBackground,
    );
  }
}
