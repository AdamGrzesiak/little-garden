import 'package:material_ui/material_ui.dart';

/// Color tokens and typography for Little Garden's cozy pastel aesthetic.
abstract final class GardenColors {
  static const Color leafGreen = Color(0xFFA8C98A);
  static const Color forestGreen = Color(0xFF6E9B67);
  static const Color warmCream = Color(0xFFF3D7A5);
  static const Color softPink = Color(0xFFE9A9A7);
  static const Color skyBlue = Color(0xFF9DBCD2);

  // Supporting cozy neutrals & highlights
  static const Color creamSurface = Color(0xFFFFF8EC);
  static const Color creamBackground = Color(0xFFF9F1E1);
  static const Color warmBorder = Color(0xFFE6CFA9);
  static const Color soilBrown = Color(0xFF8C6245);
  static const Color soilDark = Color(0xFF6B4730);
  static const Color woodLight = Color(0xFFD5A97C);
  static const Color woodDark = Color(0xFF9E6E46);
  static const Color textPrimary = Color(0xFF3E352A);
  static const Color textSecondary = Color(0xFF746656);
  static const Color coinGold = Color(0xFFF2B94B);
  static const Color coinShadow = Color(0xFFD18E28);
  static const Color xpGlow = Color(0xFF82B86A);
}

abstract final class GardenTheme {
  static ThemeData build() {
    const colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: GardenColors.forestGreen,
      onPrimary: Colors.white,
      primaryContainer: GardenColors.leafGreen,
      onPrimaryContainer: GardenColors.textPrimary,
      secondary: GardenColors.softPink,
      onSecondary: GardenColors.textPrimary,
      secondaryContainer: GardenColors.warmCream,
      onSecondaryContainer: GardenColors.textPrimary,
      tertiary: GardenColors.skyBlue,
      onTertiary: GardenColors.textPrimary,
      error: Color(0xFFD46A6A),
      onError: Colors.white,
      surface: GardenColors.creamSurface,
      onSurface: GardenColors.textPrimary,
      surfaceContainerHighest: GardenColors.creamBackground,
      outline: GardenColors.warmBorder,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: GardenColors.creamBackground,
      fontFamilyFallback: const ['Roboto', 'sans-serif'],
      textTheme: const TextTheme(
        headlineMedium: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w800,
          color: GardenColors.textPrimary,
          letterSpacing: -0.3,
        ),
        titleLarge: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w800,
          color: GardenColors.textPrimary,
          letterSpacing: -0.2,
        ),
        titleMedium: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w700,
          color: GardenColors.textPrimary,
        ),
        bodyMedium: TextStyle(
          fontSize: 13.5,
          fontWeight: FontWeight.w500,
          color: GardenColors.textSecondary,
          height: 1.35,
        ),
        labelLarge: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: GardenColors.textPrimary,
        ),
        labelSmall: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: GardenColors.textSecondary,
          letterSpacing: 0.2,
        ),
      ),
      cardTheme: CardThemeData(
        color: GardenColors.creamSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: const BorderSide(color: GardenColors.warmBorder, width: 1.5),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: GardenColors.forestGreen,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          textStyle: const TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}
