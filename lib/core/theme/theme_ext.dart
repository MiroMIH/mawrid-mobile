import 'package:flutter/material.dart';
import 'app_colors.dart';

extension ThemeExt on BuildContext {
  bool get isDark => Theme.of(this).brightness == Brightness.dark;

  Color get bg => isDark ? const Color(0xFF0D0D0D) : AppColors.canvas;
  Color get surface => isDark ? const Color(0xFF181817) : AppColors.white;
  Color get cardBorder => isDark ? const Color(0x12FFFFFF) : AppColors.border;
  Color get dividerColor => isDark ? const Color(0x0FFFFFFF) : AppColors.border;
  Color get textPrimary => isDark ? Colors.white : AppColors.textPrimary;
  Color get textSub => isDark ? Colors.white54 : AppColors.textSecondary;
  Color get textMuted => isDark ? Colors.white30 : AppColors.textTertiary;
  Color get navBg => isDark ? const Color(0xFF0F0F0E) : AppColors.white;
  Color get appBarBg => isDark ? const Color(0xFF0D0D0D) : AppColors.white;
  Color get inputFill => isDark ? Colors.white.withOpacity(0.05) : AppColors.canvas;
  Color get inputBorder => isDark ? Colors.white.withOpacity(0.1) : AppColors.border;
}
