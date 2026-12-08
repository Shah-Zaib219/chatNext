import 'package:flutter/material.dart';

/// Every colour in the app lives here. Change a colour once, it changes

class AppColors {
  AppColors._(); // no one can create an object of this class
  // Brand
  static const Color primary = Color(0xFF2F6BFF);
  static const Color primaryDark = Color(0xFF1E4FD8);
  static const Color secondary = Color(0xFF12B5A6);
  static const Color accent = Color(0xFFFFB020);
  // Backgrounds
  static const Color background = Color(0xFFF5F7FB);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color border = Color(0xFFE4E7EC);
  // Text
  static const Color textPrimary = Color(0xFF101828);
  static const Color textSecondary = Color(0xFF667085);

  static const Color textOnPrimary = Color(0xFFFFFFFF);
  // Chat bubbles
  static const Color bubbleMe = primary;
  static const Color bubbleOther = Color(0xFFEEF2F7);
  // Status
  static const Color online = Color(0xFF12B76A);
  static const Color error = Color(0xFFF04438);
}
