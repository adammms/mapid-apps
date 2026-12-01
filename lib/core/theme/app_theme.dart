import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:mapid_apps/core/theme/app_colors.dart';

class AppTheme {
  AppTheme._();

  static ThemeData light() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      fontFamily: GoogleFonts.figtree().fontFamily,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.ink,
        primary: AppColors.ink,
        surface: Colors.white,
      ),
      scaffoldBackgroundColor: Colors.white,
      textSelectionTheme: const TextSelectionThemeData(
        cursorColor: AppColors.ink,
        selectionColor: Color(0x33121212),
        selectionHandleColor: AppColors.ink,
      ),
    );
  }
}
