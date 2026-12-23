import 'package:flutter/material.dart';

class AppTheme {
  static const Color green = Color(0xFF16866A);
  static const Color ink = Color(0xFF0F3D32);
  static const Color lime = Color(0xFFC8F169);

  static bool isDark(BuildContext c) =>
      Theme.of(c).brightness == Brightness.dark;
  static Color water(BuildContext c) =>
      isDark(c) ? const Color(0xFF17344A) : const Color(0xFFBFE3FF);
  static Color workout(BuildContext c) =>
      isDark(c) ? const Color(0xFF43301F) : const Color(0xFFFFD7B0);

  static ThemeData get light => _build(Brightness.light);
  static ThemeData get dark => _build(Brightness.dark);

  static ThemeData _build(Brightness b) {
    final d = b == Brightness.dark;
    final bg = d ? const Color(0xFF0C1613) : const Color(0xFFF3F6F1);
    final card = d ? const Color(0xFF172621) : Colors.white;
    final text = d ? const Color(0xFFE6F1EC) : ink;
    final scheme =
        ColorScheme.fromSeed(seedColor: green, brightness: b).copyWith(
      primary: d ? lime : ink,
      onPrimary: d ? ink : Colors.white,
      surface: bg,
      onSurface: text,
      secondaryContainer: lime,
      onSecondaryContainer: ink,
    );
    RoundedRectangleBorder round(double r) =>
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(r));
    final button = ButtonStyle(
      minimumSize: const WidgetStatePropertyAll(Size(64, 50)),
      shape: WidgetStatePropertyAll(round(25)),
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: bg,
      appBarTheme: AppBarTheme(
        backgroundColor: bg,
        foregroundColor: text,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle:
            TextStyle(color: text, fontSize: 24, fontWeight: FontWeight.w800),
      ),
      cardTheme: CardThemeData(color: card, elevation: 0, shape: round(28)),
      dialogTheme: DialogThemeData(backgroundColor: card, shape: round(28)),
      chipTheme: ChipThemeData(
          shape: round(20), side: BorderSide.none, backgroundColor: bg),
      filledButtonTheme: FilledButtonThemeData(style: button),
      outlinedButtonTheme: OutlinedButtonThemeData(style: button),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: card,
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: BorderSide.none),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 68,
        backgroundColor: ink,
        indicatorColor: lime,
        labelTextStyle: const WidgetStatePropertyAll(TextStyle(
            color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700)),
        iconTheme: WidgetStateProperty.resolveWith((s) => IconThemeData(
            color: s.contains(WidgetState.selected) ? ink : Colors.white70)),
      ),
    );
  }
}
