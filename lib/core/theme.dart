import 'package:flutter/material.dart';

ThemeData clinicTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final colors = ColorScheme.fromSeed(
    seedColor: const Color(0xff24527b),
    brightness: brightness,
    primary: dark ? const Color(0xffadd3fb) : const Color(0xff24577b),
    surface: dark ? const Color(0xff151f29) : const Color(0xfff4f7fa),
    primaryContainer: dark ? const Color(0xff284861) : const Color(0xffdcebf8),
    onPrimaryContainer: dark
        ? const Color(0xffd9ebff)
        : const Color(0xff173d57),
    tertiaryContainer: dark ? const Color(0xff224b40) : const Color(0xffd4efe4),
    onTertiaryContainer: dark
        ? const Color(0xffd4efe4)
        : const Color(0xff16463a),
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: colors,
    scaffoldBackgroundColor: colors.surface,
    appBarTheme: AppBarTheme(backgroundColor: colors.surface),
    inputDecorationTheme: InputDecorationTheme(
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
    ),
    cardTheme: CardThemeData(
      color: dark ? const Color(0xff1c2a36) : Colors.white,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: colors.outlineVariant),
      ),
    ),
  );
}
