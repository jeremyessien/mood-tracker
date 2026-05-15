import 'package:flutter/material.dart';

ThemeData buildMoodTrackerTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: const Color(0xFFFB923C),
    brightness: Brightness.light,
  );
  return ThemeData(
    colorScheme: scheme,
    useMaterial3: true,
    scaffoldBackgroundColor: scheme.surface,
    textTheme: Typography.englishLike2021.apply(
      bodyColor: scheme.onSurface,
      displayColor: scheme.onSurface,
    ),
  );
}
