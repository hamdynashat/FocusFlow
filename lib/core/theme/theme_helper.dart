import 'package:flutter/material.dart';
import 'app_colors.dart';

/// Context-aware theme helper for FocusFlow.
/// Use `context.scaffoldColor`, `context.surfaceColor`, etc.
/// Colors automatically switch between light and dark mode.
extension ThemeHelper on BuildContext {
  bool get isDark => Theme.of(this).brightness == Brightness.dark;

  Color get scaffoldColor => isDark ? AppColors.scaffoldDark : AppColors.scaffoldLight;
  Color get surfaceColor => isDark ? AppColors.surfaceDark : AppColors.surfaceLight;
  Color get cardColor => isDark ? AppColors.cardDark : AppColors.cardLight;

  Color get textPrimary => isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;
  Color get textSecondary => isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;
  Color get textMuted => isDark ? AppColors.textMutedDark : AppColors.textMutedLight;

  Color get dividerColor => isDark ? const Color(0xFF333333) : AppColors.divider;
}
