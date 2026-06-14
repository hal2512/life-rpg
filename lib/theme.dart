import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Dark fantasy palette.
class AppColors {
  static const background = Color(0xFF120E1A); // near-black violet
  static const surface = Color(0xFF1E1729); // dark purple
  static const surfaceHigh = Color(0xFF2A2038);
  static const gold = Color(0xFFD4AF37);
  static const goldDim = Color(0xFF8C7A2A);
  static const crimson = Color(0xFF8A2438);
  static const parchment = Color(0xFFEDE3C8);
  static const parchmentDim = Color(0xFFB5AB91);

  static const statColors = {
    'INT': Color(0xFF5B8DD9), // sapphire
    'CAREER': Color(0xFFB04A5A), // crimson
    'WEALTH': Color(0xFFD4AF37), // gold
    'BODY': Color(0xFF5BA86E), // emerald
  };
}

ThemeData buildTheme() {
  final base = ThemeData.dark(useMaterial3: true);
  final textTheme = GoogleFonts.interTextTheme(base.textTheme).apply(
    bodyColor: AppColors.parchment,
    displayColor: AppColors.parchment,
  );
  final fantasyTitle = GoogleFonts.cinzel(
    color: AppColors.gold,
    fontWeight: FontWeight.w700,
  );

  return base.copyWith(
    scaffoldBackgroundColor: AppColors.background,
    colorScheme: base.colorScheme.copyWith(
      primary: AppColors.gold,
      secondary: AppColors.crimson,
      surface: AppColors.surface,
      onPrimary: Colors.black,
      onSurface: AppColors.parchment,
    ),
    textTheme: textTheme.copyWith(
      titleLarge: fantasyTitle.copyWith(fontSize: 22),
      titleMedium: fantasyTitle.copyWith(fontSize: 16),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.background,
      foregroundColor: AppColors.gold,
      titleTextStyle: fantasyTitle.copyWith(fontSize: 20),
      centerTitle: true,
      elevation: 0,
    ),
    cardTheme: const CardThemeData(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)),
        side: BorderSide(color: AppColors.goldDim, width: 0.5),
      ),
      margin: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: AppColors.surface,
      indicatorColor: AppColors.crimson.withValues(alpha: 0.6),
      iconTheme: const WidgetStatePropertyAll(
          IconThemeData(color: AppColors.parchment)),
      labelTextStyle: WidgetStatePropertyAll(
          textTheme.labelSmall?.copyWith(color: AppColors.parchmentDim)),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: AppColors.gold,
      foregroundColor: Colors.black,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.gold,
        foregroundColor: Colors.black,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surfaceHigh,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AppColors.goldDim),
      ),
      labelStyle: const TextStyle(color: AppColors.parchmentDim),
    ),
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: AppColors.surfaceHigh,
      contentTextStyle: TextStyle(color: AppColors.parchment),
    ),
  );
}
