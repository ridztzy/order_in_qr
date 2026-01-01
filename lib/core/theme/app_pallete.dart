import 'package:flutter/material.dart';

class AppPallete {
  static const Color greenPrimary = Color(0xFF10B981);
  static const Color greenLight = Color(0xFFD1FAE5);
  static const Color greenDark = Color(0xFF059669);

  // Utility Colors
  static const Color redError = Color(0xFFEF4444);
  static const Color orangeWarning = Color(0xFFF59E0B);
  static const Color blueInfo = Color(0xFF3B82F6);

  // Theme-aware Colors
  static Color getBackground(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? Colors.grey[850]!
        : Colors.white;
  }

  static Color getCardColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? Colors.grey[900]!
        : Colors.white;
  }

  static Color getTextPrimary(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? Colors.white
        : Colors.black87;
  }

  static Color getTextSecondary(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? Colors.grey[400]!
        : Colors.grey[600]!;
  }

  static Color getDividerColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? Colors.grey[700]!
        : Colors.grey[300]!;
  }

  static Color getSkeletonBase(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? Colors.grey[800]!
        : Colors.grey[300]!;
  }

  static Color getSkeletonHighlight(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? Colors.grey[600]!
        : Colors.grey[100]!;
  }

  static Color icon(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? Colors.white
        : Colors.black87;
  }

  // Background
  static const Color lightBackground = Color(0xFFF5F9F6);
  static final Color darkBackground = Colors.grey[850]!;

  // Text
  static const Color textLight = Colors.black87;
  static const Color textDark = Colors.white70;
}
