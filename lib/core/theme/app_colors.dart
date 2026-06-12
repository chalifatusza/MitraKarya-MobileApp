import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Primary Palette (from design)
  static const Color primaryDarkest = Color(0xFF001B48);
  static const Color primaryDark = Color(0xFF02457A);
  static const Color primaryAccent = Color(0xFF018ABE);
  static const Color primaryLight = Color(0xFF97CADB);
  static const Color primarySurface = Color(0xFFD6E8EE);

  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [primaryDarkest, primaryDark],
  );

  static const LinearGradient accentGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primaryDark, primaryAccent],
  );

  static const LinearGradient lightGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [primarySurface, Colors.white],
  );

  static const LinearGradient cardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF02457A), Color(0xFF018ABE)],
  );

  // Semantic Colors
  static const Color success = Color(0xFF10B981);
  static const Color successLight = Color(0xFFD1FAE5);
  static const Color warning = Color(0xFFF59E0B);
  static const Color warningLight = Color(0xFFFEF3C7);
  static const Color error = Color(0xFFEF4444);
  static const Color errorLight = Color(0xFFFEE2E2);
  static const Color info = Color(0xFF018ABE);
  static const Color infoLight = Color(0xFFD6E8EE);

  // Neutral Colors (Light Mode)
  static const Color textPrimary = Color(0xFF1A1A2E);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color textTertiary = Color(0xFF9CA3AF);
  static const Color textOnPrimary = Colors.white;
  static const Color divider = Color(0xFFE5E7EB);
  static const Color background = Color(0xFFF8FAFC);
  static const Color surface = Colors.white;
  static const Color surfaceVariant = Color(0xFFF1F5F9);

  // Rating
  static const Color starFilled = Color(0xFFFBBF24);
  static const Color starEmpty = Color(0xFFD1D5DB);

  // Status Colors
  static const Color statusActive = Color(0xFF10B981);
  static const Color statusPending = Color(0xFFF59E0B);
  static const Color statusCompleted = Color(0xFF018ABE);
  static const Color statusDraft = Color(0xFF9CA3AF);

  // ==================== DARK MODE COLORS ====================
  static const Color darkBackground = Color(0xFF0F0F14);
  static const Color darkSurface = Color(0xFF1A1A24);
  static const Color darkCard = Color(0xFF242430);
  static const Color darkDivider = Color(0xFF2E2E3A);
  static const Color darkTextPrimary = Color(0xFFE8E8ED);
  static const Color darkTextSecondary = Color(0xFFA0A0B0);
  static const Color darkTextTertiary = Color(0xFF6B6B80);
  static const Color darkSurfaceVariant = Color(0xFF1E1E2A);
  static const Color darkPrimarySurface = Color(0xFF0D2A40);

  // ==================== ADAPTIVE HELPERS ====================
  // Use these to get theme-aware colors based on current brightness

  static bool _isDark(BuildContext context) => Theme.of(context).brightness == Brightness.dark;

  static Color bg(BuildContext context) => _isDark(context) ? darkBackground : background;
  static Color card(BuildContext context) => _isDark(context) ? darkCard : surface;
  static Color cardBorder(BuildContext context) => _isDark(context) ? darkDivider : divider;
  static Color text1(BuildContext context) => _isDark(context) ? darkTextPrimary : textPrimary;
  static Color text2(BuildContext context) => _isDark(context) ? darkTextSecondary : textSecondary;
  static Color text3(BuildContext context) => _isDark(context) ? darkTextTertiary : textTertiary;
  static Color surfVar(BuildContext context) => _isDark(context) ? darkSurfaceVariant : surfaceVariant;
  static Color priSurface(BuildContext context) => _isDark(context) ? darkPrimarySurface : primarySurface;
  static Color appBarBg(BuildContext context) => _isDark(context) ? darkSurface : Colors.white;
  static Color dividerC(BuildContext context) => _isDark(context) ? darkDivider : divider;
}
