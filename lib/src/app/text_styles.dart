import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_theme.dart';

class TextStyles {
  // --- DM Sans font styles ---
  static final TextStyle dmSans8 = GoogleFonts.dmSans(
    fontSize: 8,
    fontWeight: FontWeight.w400,
    color: AppTheme.theme.textTheme.bodyLarge?.color ?? Colors.white,
  );

  static final TextStyle dmSans10 = GoogleFonts.dmSans(
    fontSize: 10,
    fontWeight: FontWeight.w400,
    color: AppTheme.theme.textTheme.bodyLarge?.color ?? Colors.white,
  );

  static final TextStyle dmSans10SemiBold = GoogleFonts.dmSans(
    fontSize: 10,
    fontWeight: FontWeight.w600,
    color: AppTheme.theme.textTheme.bodyLarge?.color ?? Colors.white,
  );

  static final TextStyle dmSans12 = GoogleFonts.dmSans(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: AppTheme.theme.textTheme.bodyLarge?.color ?? Colors.white,
  );

  static final TextStyle dmSans12SemiBold = GoogleFonts.dmSans(
    fontSize: 12,
    fontWeight: FontWeight.w600,
    color: AppTheme.theme.textTheme.bodyLarge?.color ?? Colors.white,
  );

  static final TextStyle dmSans12SemiBoldItalic = GoogleFonts.dmSans(
    fontSize: 12,
    fontWeight: FontWeight.w600,
    fontStyle: FontStyle.italic,
    color: AppTheme.theme.textTheme.bodyLarge?.color ?? Colors.white,
  );

  static final TextStyle dmSans14 = GoogleFonts.dmSans(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppTheme.theme.textTheme.bodyLarge?.color ?? Colors.white,
  );

  static final TextStyle dmSans14SemiBold = GoogleFonts.dmSans(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: AppTheme.theme.textTheme.bodyLarge?.color ?? Colors.white,
  );

  static final TextStyle dmSans15 = GoogleFonts.dmSans(
    fontSize: 15,
    fontWeight: FontWeight.w400,
    color: AppTheme.theme.textTheme.bodyLarge?.color ?? Colors.white,
  );

  static final TextStyle dmSans15SemiBold = GoogleFonts.dmSans(
    fontSize: 15,
    fontWeight: FontWeight.w600,
    color: AppTheme.theme.textTheme.bodyLarge?.color ?? Colors.white,
  );

  static final TextStyle dmSans16 = GoogleFonts.dmSans(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    color: AppTheme.theme.textTheme.bodyLarge?.color ?? Colors.white,
  );

  static final TextStyle dmSans16SemiBold = GoogleFonts.dmSans(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: AppTheme.theme.textTheme.bodyLarge?.color ?? Colors.white,
  );

  static final TextStyle dmSans18 = GoogleFonts.dmSans(
    fontSize: 18,
    fontWeight: FontWeight.w400,
    color: AppTheme.theme.textTheme.bodyLarge?.color ?? Colors.white,
  );

  static final TextStyle dmSans18SemiBold = GoogleFonts.dmSans(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: AppTheme.theme.textTheme.bodyLarge?.color ?? Colors.white,
  );

  // --- Inter font styles ---
  static final TextStyle inter7Bold = GoogleFonts.inter(
    fontSize: 7,
    fontWeight: FontWeight.w700,
    color: AppTheme.theme.textTheme.bodyLarge?.color ?? Colors.white,
  );

  static final TextStyle inter8Bold = GoogleFonts.inter(
    fontSize: 8,
    fontWeight: FontWeight.w700,
    color: AppTheme.theme.textTheme.bodyLarge?.color ?? Colors.white,
  );

  static final TextStyle inter9 = GoogleFonts.inter(
    fontSize: 9,
    fontWeight: FontWeight.w400,
    color: AppTheme.theme.textTheme.bodyLarge?.color ?? Colors.white,
  );

  static final TextStyle inter10 = GoogleFonts.inter(
    fontSize: 10,
    fontWeight: FontWeight.w400,
    color: AppTheme.theme.textTheme.bodyLarge?.color ?? Colors.white,
  );

  static final TextStyle inter12 = GoogleFonts.inter(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: AppTheme.theme.textTheme.bodyLarge?.color ?? Colors.white,
  );

  static final TextStyle inter12SemiBold = GoogleFonts.inter(
    fontSize: 12,
    fontWeight: FontWeight.w600,
    color: AppTheme.theme.textTheme.bodyLarge?.color ?? Colors.white,
  );

  static final TextStyle inter12Italic = GoogleFonts.inter(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    fontStyle: FontStyle.italic,
    color: AppTheme.theme.textTheme.bodyLarge?.color ?? Colors.white,
  );

  static final TextStyle inter13 = GoogleFonts.inter(
    fontSize: 13,
    fontWeight: FontWeight.w400,
    color: AppTheme.theme.textTheme.bodyLarge?.color ?? Colors.white,
  );

  static final TextStyle inter14 = GoogleFonts.inter(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppTheme.theme.textTheme.bodyLarge?.color ?? Colors.white,
  );

  static final TextStyle inter14SemiBold = GoogleFonts.inter(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: AppTheme.theme.textTheme.bodyLarge?.color ?? Colors.white,
  );

  static final TextStyle inter16 = GoogleFonts.inter(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    color: AppTheme.theme.textTheme.bodyLarge?.color ?? Colors.white,
  );

  static final TextStyle inter16SemiBold = GoogleFonts.inter(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: AppTheme.theme.textTheme.bodyLarge?.color ?? Colors.white,
  );

  static final TextStyle inter16SemiBoldItalic = GoogleFonts.inter(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    fontStyle: FontStyle.italic,
    color: AppTheme.theme.textTheme.bodyLarge?.color ?? Colors.white,
  );

  static final TextStyle inter18 = GoogleFonts.inter(
    fontSize: 18,
    fontWeight: FontWeight.w400,
    color: AppTheme.theme.textTheme.bodyLarge?.color ?? Colors.white,
  );

  static final TextStyle inter18SemiBold = GoogleFonts.inter(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: AppTheme.theme.textTheme.bodyLarge?.color ?? Colors.white,
  );

  // --- Erotique Trial fallback (GoogleFonts doesn't have it, using a similar serif) ---
  static final TextStyle erotiqueTrial24 = GoogleFonts.ebGaramond(
    fontSize: 24,
    fontWeight: FontWeight.w400,
    color: AppTheme.theme.textTheme.bodyLarge?.color ?? Colors.white,
  );

  static final TextStyle erotiqueTrial32 = GoogleFonts.ebGaramond(
    fontSize: 32,
    fontWeight: FontWeight.w400,
    color: AppTheme.theme.textTheme.bodyLarge?.color ?? Colors.white,
  );

  // --- Helper methods for colored variants ---
  static TextStyle dmSans14WithColor(Color color) =>
      dmSans14.copyWith(color: color);
  static TextStyle dmSans16WithColor(Color color) =>
      dmSans16.copyWith(color: color);
  static TextStyle inter14WithColor(Color color) =>
      GoogleFonts.inter(fontSize: 14, color: color);
  static TextStyle inter16WithColor(Color color) =>
      inter16.copyWith(color: color);
}
