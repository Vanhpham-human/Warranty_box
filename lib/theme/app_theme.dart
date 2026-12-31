import "package:material_ui/material_ui.dart";

class WbColors {
  static const ink = Color(0xFF1A1F16);
  static const muted = Color(0xFF5F6B61);
  static const paper = Color(0xFFF3F0E8);
  static const card = Color(0xFFFFFCF7);
  static const line = Color(0xFFE4DDD0);
  static const forest = Color(0xFF0F6E56);
  static const forestDark = Color(0xFF0A4C3C);
  static const scan = Color(0xFFE85D04);
  static const scanDark = Color(0xFFC44B00);
  static const active = Color(0xFF157A4B);
  static const expiring = Color(0xFFC2410C);
  static const expired = Color(0xFF9F1239);
  static const info = Color(0xFF1D4E89);
}

class AppTheme {
  static ThemeData light() {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      fontFamily: "BeVietnamPro",
      colorScheme: ColorScheme.fromSeed(
        seedColor: WbColors.forest,
        primary: WbColors.forest,
        secondary: WbColors.scan,
        surface: WbColors.card,
        brightness: Brightness.light,
      ),
    );

    return base.copyWith(
      scaffoldBackgroundColor: WbColors.paper,
      textTheme: base.textTheme.apply(
        fontFamily: "BeVietnamPro",
        bodyColor: WbColors.ink,
        displayColor: WbColors.ink,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: WbColors.paper,
        foregroundColor: WbColors.ink,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontFamily: "BeVietnamPro",
          fontWeight: FontWeight.w700,
          fontSize: 20,
          color: WbColors.ink,
        ),
      ),
      cardTheme: CardThemeData(
        color: WbColors.card,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: const BorderSide(color: WbColors.line),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: WbColors.line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: WbColors.line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: WbColors.forest, width: 1.6),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: WbColors.forest,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(
            fontFamily: "BeVietnamPro",
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
