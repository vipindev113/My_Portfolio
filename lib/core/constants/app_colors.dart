import 'package:flutter/material.dart';

/// Dark, high-contrast palette with a violet → cyan brand gradient.
class AppColors {
  // ── Surfaces ──────────────────────────────────────────────────────────────
  static const Color background = Color(0xFF07080D);
  static const Color backgroundAlt = Color(0xFF0A0C13);
  static const Color surface = Color(0xFF0F121B);
  static const Color surfaceAlt = Color(0xFF161A26);

  // ── Brand ─────────────────────────────────────────────────────────────────
  static const Color accent = Color(0xFF8B5CF6);
  static const Color accentLight = Color(0xFFB79CFF);
  static const Color accentSecondary = Color(0xFF22D3EE);
  static const Color accentTertiary = Color(0xFFEC4899);
  static const Color accentGlow = Color(0x408B5CF6);

  // ── Text ──────────────────────────────────────────────────────────────────
  static const Color textPrimary = Color(0xFFF4F5FA);
  static const Color textSecondary = Color(0xFFA9AFC2);
  static const Color textMuted = Color(0xFF7A8099);

  // ── Lines ─────────────────────────────────────────────────────────────────
  static const Color cardBorder = Color(0x17FFFFFF);
  static const Color cardBorderStrong = Color(0x29FFFFFF);
  static const Color divider = Color(0x12FFFFFF);
  static const Color glass = Color(0x0AFFFFFF);

  // ── Status ────────────────────────────────────────────────────────────────
  static const Color success = Color(0xFF34D399);
  static const Color error = Color(0xFFF87171);
  static const Color navBackground = Color(0xCC07080D);

  static const LinearGradient brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [accent, accentSecondary],
  );

  /// Darker violet → indigo, used behind white button text for contrast.
  static const LinearGradient buttonGradient = LinearGradient(
    colors: [Color(0xFF7C3AED), Color(0xFF4F46E5)],
  );
  static const LinearGradient buttonGradientHover = LinearGradient(
    colors: [Color(0xFF8B5CF6), Color(0xFF6366F1)],
  );
}
