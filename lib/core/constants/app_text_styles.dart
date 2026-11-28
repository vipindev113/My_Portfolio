import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

/// Plus Jakarta Sans for display, Inter for body, JetBrains Mono for labels.
class AppTextStyles {
  static TextStyle heroName = GoogleFonts.plusJakartaSans(
    fontSize: 76,
    fontWeight: FontWeight.w800,
    color: AppColors.textPrimary,
    letterSpacing: -3,
    height: 1.02,
  );

  static TextStyle heroNameMobile = GoogleFonts.plusJakartaSans(
    fontSize: 46,
    fontWeight: FontWeight.w800,
    color: AppColors.textPrimary,
    letterSpacing: -1.8,
    height: 1.05,
  );

  static TextStyle heroTagline = GoogleFonts.plusJakartaSans(
    fontSize: 26,
    fontWeight: FontWeight.w600,
    color: AppColors.accentLight,
    letterSpacing: -0.5,
  );

  static TextStyle heroTaglineMobile = GoogleFonts.plusJakartaSans(
    fontSize: 19,
    fontWeight: FontWeight.w600,
    color: AppColors.accentLight,
    letterSpacing: -0.3,
  );

  static TextStyle sectionTitle = GoogleFonts.plusJakartaSans(
    fontSize: 46,
    fontWeight: FontWeight.w800,
    color: AppColors.textPrimary,
    letterSpacing: -1.6,
    height: 1.1,
  );

  static TextStyle sectionTitleMobile = GoogleFonts.plusJakartaSans(
    fontSize: 32,
    fontWeight: FontWeight.w800,
    color: AppColors.textPrimary,
    letterSpacing: -1,
    height: 1.15,
  );

  static TextStyle display = GoogleFonts.plusJakartaSans(
    fontSize: 34,
    fontWeight: FontWeight.w800,
    color: AppColors.textPrimary,
    letterSpacing: -1,
    height: 1.15,
  );

  static TextStyle cardTitle = GoogleFonts.plusJakartaSans(
    fontSize: 19,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
    letterSpacing: -0.3,
    height: 1.3,
  );

  static TextStyle cardSubtitle = GoogleFonts.inter(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: AppColors.accentLight,
    height: 1.5,
  );

  static TextStyle body = GoogleFonts.inter(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
    height: 1.75,
  );

  static TextStyle bodySmall = GoogleFonts.inter(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
    height: 1.65,
  );

  static TextStyle label = GoogleFonts.jetBrainsMono(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: AppColors.textMuted,
    letterSpacing: 1.2,
  );

  static TextStyle mono = GoogleFonts.jetBrainsMono(
    fontSize: 13,
    fontWeight: FontWeight.w500,
    color: AppColors.accentSecondary,
    letterSpacing: 0.5,
  );

  static TextStyle navItem = GoogleFonts.inter(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: AppColors.textSecondary,
    letterSpacing: 0.1,
  );

  static TextStyle buttonText = GoogleFonts.plusJakartaSans(
    fontSize: 15,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.1,
  );
}
