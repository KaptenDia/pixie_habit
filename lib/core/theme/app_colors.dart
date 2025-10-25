import 'package:flutter/material.dart';

/// Pixie Habit Color Palette - Black & White Minimalist Theme
class AppColors {
  // Primary Colors - Black & White Minimalist
  static const Color primary = Color(0xFF1A1A1A); // Deep Black
  static const Color primaryLight = Color(0xFF4A4A4A); // Medium Gray
  static const Color primaryDark = Color(0xFF000000); // Pure Black

  static const Color secondary = Color(0xFF757575); // Medium Gray
  static const Color secondaryLight = Color(0xFFBDBDBD); // Light Gray
  static const Color secondaryDark = Color(0xFF424242); // Dark Gray

  // Accent Colors - Monochrome Grayscale
  static const Color accent1 = Color(0xFF212121); // Almost Black
  static const Color accent2 = Color(0xFF424242); // Dark Gray
  static const Color accent3 = Color(0xFF616161); // Medium Dark Gray
  static const Color accent4 = Color(0xFF9E9E9E); // Medium Gray
  static const Color accent5 = Color(0xFFBDBDBD); // Light Gray

  // Light Mode Background Colors - White & Light Grays
  static const Color background = Color(0xFFFFFFFF); // Pure White
  static const Color backgroundDark = Color(0xFFFAFAFA); // Off White
  static const Color surface = Color(0xFFFFFFFF); // Pure White
  static const Color surfaceVariant = Color(0xFFF5F5F5); // Very Light Gray

  // Light Mode Text Colors - Black Variations
  static const Color textPrimary = Color(0xFF000000); // Pure Black
  static const Color textSecondary = Color(0xFF424242); // Dark Gray
  static const Color textLight = Color(0xFF757575); // Medium Gray
  static const Color textOnPrimary = Color(0xFFFFFFFF); // White

  // Dark Mode Background Colors - Black & Dark Grays
  static const Color darkBackground = Color(0xFF000000); // Pure Black
  static const Color darkBackgroundSecondary =
      Color(0xFF121212); // Almost Black
  static const Color darkSurface = Color(0xFF1E1E1E); // Dark Gray
  static const Color darkSurfaceVariant = Color(0xFF2C2C2C); // Medium Dark Gray

  // Dark Mode Text Colors - White Variations
  static const Color darkTextPrimary = Color(0xFFFFFFFF); // Pure White
  static const Color darkTextSecondary = Color(0xFFE0E0E0); // Off White
  static const Color darkTextLight = Color(0xFF9E9E9E); // Medium Gray

  // Functional Colors - Monochrome Grayscale
  static const Color success = Color(0xFF424242); // Dark Gray
  static const Color warning = Color(0xFF616161); // Medium Gray
  static const Color error = Color(0xFF1A1A1A); // Almost Black
  static const Color info = Color(0xFF757575); // Medium Gray

  // Habit Icon Colors - Grayscale Spectrum
  static const List<Color> habitColors = [
    Color(0xFF000000), // Pure Black
    Color(0xFF212121), // Almost Black
    Color(0xFF424242), // Dark Gray
    Color(0xFF616161), // Medium Dark Gray
    Color(0xFF757575), // Medium Gray
    Color(0xFF9E9E9E), // Light Medium Gray
    Color(0xFFBDBDBD), // Light Gray
    Color(0xFFE0E0E0), // Very Light Gray
  ];

  // Light Mode Shadow & Borders
  static const Color shadow = Color(0x1A000000); // Soft Black Shadow
  static const Color border = Color(0xFFE0E0E0); // Light Gray Border
  static const Color divider = Color(0xFFEEEEEE); // Very Light Gray Divider

  // Dark Mode Shadow & Borders
  static const Color darkShadow = Color(0x40000000); // Darker Shadow
  static const Color darkBorder = Color(0xFF424242); // Dark Gray Border
  static const Color darkDivider =
      Color(0xFF2C2C2C); // Medium Dark Gray Divider
}
