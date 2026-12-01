import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:mapid_apps/core/theme/app_colors.dart';

/// Helper tipografi: Figtree (utama) & Open Sans (nama/tanggal di post).
class AppText {
  AppText._();

  static TextStyle figtree(
    double size, {
    FontWeight weight = FontWeight.w400,
    Color color = AppColors.ink,
    double? letterSpacing,
    double? height,
  }) =>
      GoogleFonts.figtree(
        fontSize: size,
        fontWeight: weight,
        color: color,
        letterSpacing: letterSpacing,
        height: height,
      );

  static TextStyle openSans(
    double size, {
    FontWeight weight = FontWeight.w400,
    Color color = AppColors.ink,
    double? letterSpacing,
    double? height,
  }) =>
      GoogleFonts.openSans(
        fontSize: size,
        fontWeight: weight,
        color: color,
        letterSpacing: letterSpacing,
        height: height,
      );
}
