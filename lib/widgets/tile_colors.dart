import 'package:flutter/material.dart';

/// Color scheme for tiles in the 2048 game
/// Provides soft, pastel colors for a modern look
class TileColors {
  // Pastel color palette
  static const Map<int, Color> _lightModeColors = {
    2: Color(0xFFEEE4DA), // Soft beige
    4: Color(0xFFEDE0C8), // Warm beige
    8: Color(0xFFF2B179), // Soft orange
    16: Color(0xFFF59563), // Peachy orange
    32: Color(0xFFF67C5F), // Coral
    64: Color(0xFFF65E3B), // Deep coral
    128: Color(0xFFEDCF72), // Soft gold
    256: Color(0xFFEDCC61), // Golden
    512: Color(0xFFEDC850), // Bright gold
    1024: Color(0xFFEDC53F), // Deep gold
    2048: Color(0xFFEDC22E), // Vibrant gold
    4096: Color(0xFF3C3C2F), // Dark slate
    8192: Color(0xFF3C3C2F), // Dark slate
  };

  // Dark mode colors
  static const Map<int, Color> _darkModeColors = {
    2: Color(0xFF403D35),
    4: Color(0xFF524B45),
    8: Color(0xFFF2B179),
    16: Color(0xFFF59563),
    32: Color(0xFFF67C5F),
    64: Color(0xFFF65E3B),
    128: Color(0xFFEDCF72),
    256: Color(0xFFEDCC61),
    512: Color(0xFFEDC850),
    1024: Color(0xFFEDC53F),
    2048: Color(0xFFEDC22E),
    4096: Color(0xFFD4C157),
    8192: Color(0xFFC4B94D),
  };

  /// Gets the background color for a tile based on its value
  static Color getColor(int value, {bool isDarkMode = false}) {
    if (value == 0) {
      return isDarkMode ? const Color(0xFF2C2C2C) : const Color(0xFFBBBBBB);
    }

    final colorMap = isDarkMode ? _darkModeColors : _lightModeColors;
    return colorMap[value] ?? colorMap[2048]!;
  }

  /// Gets the text color for a tile based on its background color
  static Color getTextColor(int value, {bool isDarkMode = false}) {
    if (value == 0) return Colors.transparent;
    if (value <= 4) {
      return const Color(0xFF776E65); // Dark text for light tiles
    }
    return Colors.white; // Light text for dark tiles
  }

  /// Gets the grid background color
  static Color getGridColor(bool isDarkMode) =>
      isDarkMode ? const Color(0xFF1A1A1A) : const Color(0xFF999999);

  /// Gets the app background color
  static Color getBackgroundColor(bool isDarkMode) =>
      isDarkMode ? const Color(0xFF121212) : const Color(0xFFEFEFEF);
}
