import 'package:flutter/material.dart';

class AppColors {
  const AppColors._();

  // Dark theme palette (primary theme as specified)
  static const Color darkBackground = Color(0xFF101014);
  static const Color darkSurface = Color(0xFF16161D);
  static const Color darkCard = Color(0xFF1C1C24);
  static const Color darkCardElevated = Color(0xFF252531);
  static const Color darkBorder = Color(0xFF2C2C3A);

  // Light theme palette (optional switch in Profile)
  static const Color lightBackground = Color(0xFFF6F6FA);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightBorder = Color(0xFFE3E3EE);

  // Brand colors
  static const Color primary = Color(0xFFE50914);
  static const Color primaryDark = Color(0xFFB20710);
  static const Color secondary = Color(0xFFF5C518);

  // Text colors
  static const Color textPrimaryDark = Color(0xFFFFFFFF);
  static const Color textSecondaryDark = Color(0xFFA0A0AA);
  static const Color textTertiaryDark = Color(0xFF6E6E7B);

  static const Color textPrimaryLight = Color(0xFF121218);
  static const Color textSecondaryLight = Color(0xFF5D5D6C);

  // Semantic colors
  static const Color success = Color(0xFF22C55E);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);
  static const Color info = Color(0xFF38BDF8);

  // TMDB brand accent for attribution badge
  static const Color tmdbPrimary = Color(0xFF0D253F);
  static const Color tmdbSecondary = Color(0xFF01B4E4);
  static const Color tmdbTertiary = Color(0xFF90CEA1);

  // Shimmer colors
  static const Color shimmerBaseDark = Color(0xFF1C1C24);
  static const Color shimmerHighlightDark = Color(0xFF2C2C3A);
  static const Color shimmerBaseLight = Color(0xFFE6E6EE);
  static const Color shimmerHighlightLight = Color(0xFFF4F4F9);
}
