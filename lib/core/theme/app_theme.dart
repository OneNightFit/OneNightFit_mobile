import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  // Primary
  static const Color primary0 = Color(0xFFFCECFE);
  static const Color primary50 = Color(0xFFF3D6F6);
  static const Color primary100 = Color(0xFFEAC0EE);
  static const Color primary150 = Color(0xFFE1A9E6);
  static const Color primary200 = Color(0xFFD893DE);
  static const Color primary300 = Color(0xFFC567CF);
  static const Color primary400 = Color(0xFFB33ABF);
  static const Color primary500 = Color(0xFFA10EAF);
  static const Color primary600 = Color(0xFF810B8C);
  static const Color primary700 = Color(0xFF610869);
  static const Color primary800 = Color(0xFF400646);
  static const Color primary850 = Color(0xFF300435);
  static const Color primary900 = Color(0xFF200323);
  static const Color primary950 = Color(0xFF100112);
  static const Color primary1000 = Color(0xFF000000);

  // Secondary
  static const Color secondary0 = Color(0xFFFFF7F2);
  static const Color secondary50 = Color(0xFFFFEFE5);
  static const Color secondary100 = Color(0xFFFFDFCC);
  static const Color secondary150 = Color(0xFFFFCFB2);
  static const Color secondary200 = Color(0xFFFFBF99);
  static const Color secondary300 = Color(0xFFFE9E66);
  static const Color secondary400 = Color(0xFFFE7E33);
  static const Color secondary500 = Color(0xFFFE5E00);
  static const Color secondary600 = Color(0xFFCB4B00);
  static const Color secondary700 = Color(0xFF983800);
  static const Color secondary800 = Color(0xFF662600);
  static const Color secondary850 = Color(0xFF4C1C00);
  static const Color secondary900 = Color(0xFF331300);
  static const Color secondary950 = Color(0xFF190900);
  static const Color secondary1000 = Color(0xFF000000);

  // Neutral
  static const Color neutral0 = Color(0xFFFFFFFF);
  static const Color neutral50 = Color(0xFFF2F2F2);
  static const Color neutral100 = Color(0xFFE6E6E6);
  static const Color neutral150 = Color(0xFFD9D9D9);
  static const Color neutral200 = Color(0xFFCCCCCC);
  static const Color neutral300 = Color(0xFFB3B3B3);
  static const Color neutral400 = Color(0xFF999999);
  static const Color neutral500 = Color(0xFF808080);
  static const Color neutral600 = Color(0xFF676767);
  static const Color neutral700 = Color(0xFF4D4D4D);
  static const Color neutral800 = Color(0xFF343434);
  static const Color neutral850 = Color(0xFF272727);
  static const Color neutral900 = Color(0xFF1A1A1A);
  static const Color neutral950 = Color(0xFF0D0D0D);
  static const Color neutral1000 = Color(0xFF010101);

  // Semantic
  static const Color danger = Color(0xFFB73A3A);
  static const Color buttonSecondaryDarker = Color(0xFFDBA282);
  // Overlay 20% hitam di atas #B73A3A
  static const Color buttonDangerDark = Color(0xFF922E2E);

  // Gradien tombol
  static const buttonGradient = LinearGradient(
    colors: [primary200, secondary400],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );
}

class AppTheme {
  static ThemeData get dark {
    final scheme =
        ColorScheme.fromSeed(
          seedColor: AppColors.primary800,
          brightness: Brightness.dark,
        ).copyWith(
          primary: AppColors.primary800,
          onPrimary: Colors.white,
          secondary: AppColors.primary500,
          onSecondary: Colors.white,
          surface: AppColors.secondary950,
          onSurface: AppColors.secondary0,
        );

    final manrope = GoogleFonts.manrope().fontFamily;
    final serif = GoogleFonts.instrumentSerif().fontFamily;

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: scheme,
      fontFamily: manrope,
      scaffoldBackgroundColor: AppColors.secondary950,
      textTheme: TextTheme(
        displayLarge: TextStyle(fontFamily: serif, fontSize: 56),
        displayMedium: TextStyle(fontFamily: serif, fontSize: 48),
        displaySmall: TextStyle(fontFamily: serif, fontSize: 40),
        headlineLarge: TextStyle(fontFamily: serif, fontSize: 32),
        headlineMedium: TextStyle(fontFamily: serif, fontSize: 28),
        headlineSmall: TextStyle(fontFamily: serif, fontSize: 24),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.primary800,
        foregroundColor: Colors.white,
        titleTextStyle: TextStyle(
          fontFamily: manrope,
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
      ),
      drawerTheme: const DrawerThemeData(backgroundColor: AppColors.primary900),

      textSelectionTheme: TextSelectionThemeData(
        cursorColor: AppColors.secondary300,
        selectionColor: AppColors.primary300.withValues(alpha: 0.35),
        selectionHandleColor: AppColors.secondary300,
      ),
      
      inputDecorationTheme: InputDecorationTheme(
        labelStyle: const TextStyle(color: AppColors.secondary100),
        floatingLabelStyle: const TextStyle(color: AppColors.secondary300),
        hintStyle: const TextStyle(color: AppColors.neutral400),
        helperStyle: const TextStyle(color: AppColors.neutral100),
        counterStyle: const TextStyle(color: AppColors.neutral100),
        errorStyle: const TextStyle(
          color: AppColors.danger, // atau ganti ke AppColors.danger jika ingin merah
          fontSize: 12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.primary200),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.primary300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.secondary300, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.secondary300),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.secondary300, width: 1.5),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: Colors.transparent,
        selectedColor: AppColors.primary700,
        side: const BorderSide(color: AppColors.primary200),
        labelStyle: const TextStyle(color: AppColors.secondary0),
        secondaryLabelStyle: const TextStyle(color: AppColors.primary800),
        checkmarkColor: AppColors.primary800,
        shape: const StadiumBorder(),
      ),
      cardTheme: CardThemeData(
        color: AppColors.primary900,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: AppColors.secondary300),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.danger, // atau AppColors.primary850 jika ingin ungu gelap
        contentTextStyle: TextStyle(
          fontFamily: manrope,
          color: AppColors.secondary0,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }
}
