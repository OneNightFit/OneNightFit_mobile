import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const purple0 = Color(0xFFF9B9FF);
  static const purple1 = Color(0xFFE294E9);
  static const purple2 = Color(0xFFCA6FD2);
  static const purple3 = Color(0xFFB34BBC);
  static const purple4 = Color(0xFF9B26A5);
  static const purple5 = Color(0xFFA10EAF);
  static const purple6 = Color(0xFF6A0172);
  static const purple7 = Color(0xFF4F0156);
  static const purple8 = Color(0xFF350039);
  static const purple9 = Color(0xFF1A001D);

  // Oren
  static const orange0 = Color(0xFFFFF7F2);
  static const orange1 = Color(0xFFFFDFCC);
  static const orange3 = Color(0xFFFE9E66);
  static const orange4 = Color(0xFFFE7E33);
  static const orange5 = Color(0xFFFE5E00);
  static const orange9 = Color(0xFF331300);
  static const orange95 = Color(0xFF190900);

  // Gray
  static const gray0 = Color(0xFFFFFFFF);
  static const gray1 = Color(0xFFE6E6E6);
  static const gray4 = Color(0xFF999999);
  static const gray8 = Color(0xFF333333);
  static const gray9 = Color(0xFF1A1A1A);

  // Semantic
  // Semantic
  static const Color danger = Color(0xFFB73A3A);
  static const Color buttonSecondaryHovered = Color(0xFFDBA282);
  // Overlay 20% hitam di atas #B73A3A
  static const Color buttonDangerHovered = Color(0xFF922E2E);

  // Gradien tombol
  static const buttonGradient = LinearGradient(
    colors: [purple2, orange4],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );
}

class AppTheme {
  static ThemeData get dark {
    final scheme =
        ColorScheme.fromSeed(
          seedColor: AppColors.purple8,
          brightness: Brightness.dark,
        ).copyWith(
          primary: AppColors.purple8,
          onPrimary: Colors.white,
          secondary: AppColors.purple5,
          onSecondary: Colors.white,
          surface: AppColors.orange95,
          onSurface: AppColors.orange0,
        );

    final manrope = GoogleFonts.manrope().fontFamily;
    final serif = GoogleFonts.instrumentSerif().fontFamily;

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: scheme,
      fontFamily: manrope,
      scaffoldBackgroundColor: AppColors.orange95,
      textTheme: TextTheme(
        displayLarge: TextStyle(fontFamily: serif, fontSize: 56),
        displayMedium: TextStyle(fontFamily: serif, fontSize: 48),
        displaySmall: TextStyle(fontFamily: serif, fontSize: 40),
        headlineLarge: TextStyle(fontFamily: serif, fontSize: 32),
        headlineMedium: TextStyle(fontFamily: serif, fontSize: 28),
        headlineSmall: TextStyle(fontFamily: serif, fontSize: 24),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.purple8,
        foregroundColor: Colors.white,
        titleTextStyle: TextStyle(
          fontFamily: manrope,
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
      ),
      drawerTheme: const DrawerThemeData(backgroundColor: AppColors.purple9),
      inputDecorationTheme: InputDecorationTheme(
        labelStyle: const TextStyle(color: AppColors.orange1),
        floatingLabelStyle: const TextStyle(color: AppColors.orange3),
        hintStyle: const TextStyle(color: AppColors.gray4),
        helperStyle: const TextStyle(color: AppColors.gray1),
        counterStyle: const TextStyle(color: AppColors.gray1),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.purple2),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.purple3),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.orange3, width: 1.5),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: Colors.transparent,
        selectedColor: AppColors.orange0,
        side: const BorderSide(color: AppColors.purple2),
        labelStyle: const TextStyle(color: AppColors.orange0),
        secondaryLabelStyle: const TextStyle(color: AppColors.purple8),
        checkmarkColor: AppColors.purple8,
        shape: const StadiumBorder(),
      ),
      cardTheme: CardThemeData(
        color: AppColors.purple9,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: AppColors.orange3),
      ),
    );
  }
}
