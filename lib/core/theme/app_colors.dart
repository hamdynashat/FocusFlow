/// FocusFlow - Semantic color tokens derived from UI design images.
///
/// Primary accent: Teal/Cyan (#00BCD4)
/// Scaffold: Light gray (#F5F7FA)
/// All colors defined as semantic tokens — never hardcode hex in widgets.
import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // ── Primary Accent ──
  static const Color primary = Color(0xFF00BCD4);
  static const Color primaryLight = Color(0xFFB2EBF2);
  static const Color primaryDark = Color(0xFF00838F);

  // ── Surface & Background ──
  static const Color scaffoldLight = Color(0xFFF5F7FA);
  static const Color scaffoldDark = Color(0xFF121212);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color surfaceDark = Color(0xFF1E1E1E);
  static const Color cardLight = Color(0xFFFFFFFF);
  static const Color cardDark = Color(0xFF2C2C2C);

  // ── Text ──
  static const Color textPrimaryLight = Color(0xFF1A1A2E);
  static const Color textSecondaryLight = Color(0xFF6B7280);
  static const Color textMutedLight = Color(0xFF9CA3AF);
  static const Color textPrimaryDark = Color(0xFFE5E5E5);
  static const Color textSecondaryDark = Color(0xFFB0B0B0);
  static const Color textMutedDark = Color(0xFF6B6B6B);

  // ── Semantic ──
  static const Color success = Color(0xFF4CAF50);
  static const Color warning = Color(0xFFFFC107);
  static const Color error = Color(0xFFEF5350);
  static const Color info = Color(0xFF2196F3);

  // ── Energy Levels ──
  static const Color energyHigh = Color(0xFFEF5350);
  static const Color energyMedium = Color(0xFF00BCD4);
  static const Color energyLow = Color(0xFF4CAF50);

  // ── Life Areas ──
  static const Color areaWork = Color(0xFF00BCD4);
  static const Color areaHealth = Color(0xFF4CAF50);
  static const Color areaLearning = Color(0xFF9C27B0);
  static const Color areaPersonal = Color(0xFFFF9800);

  // ── Misc ──
  static const Color divider = Color(0xFFE0E0E0);
  static const Color shimmer = Color(0xFFE8E8E8);
}
