import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Primary
  static const Color primaryYellow = Color(0xFFF7B731);
  static const Color white = Color(0xFFFFFFFF);
  static const Color teal = Color(0xFF26A69A);

  // Secondary
  static const Color coral = Color(0xFFFF6B6B);
  static const Color cream = Color(0xFFFFF8F0);

  // Gradient
  static const Color gradientTop = Color(0xFFF7B731);
  static const Color gradientMiddle = Color(0xFFE8B732);
  static const Color gradientBottom = Color(0xFF4ECDC4);

  // Decorative dots
  static const Color dotPink = Color(0xFFFF6B6B);
  static const Color dotGreen = Color(0xFF26A69A);
  static const Color dotPurple = Color(0xFF7B68EE);
  static const Color dotYellow = Color(0xFFF7B731);
  static const Color dotOrange = Color(0xFFFF9F43);

  // Priority
  static const Color priorityHigh = Color(0xFFFF6B6B);
  static const Color priorityMedium = Color(0xFFF7B731);
  static const Color priorityLow = Color(0xFF26A69A);

  // Neutrals
  static const Color textPrimary = Color(0xFF2D3436);
  static const Color textSecondary = Color(0xFF636E72);
  static const Color textHint = Color(0xFFB2BEC3);
  static const Color border = Color(0xFFE0E0E0);
  static const Color background = Color(0xFFF5F5F5);
  static const Color cardBackground = Color(0xFFFFFFFF);
  static const Color inputBackground = Color(0xFFF8F9FA);

  // Status
  static const Color success = Color(0xFF26A69A);
  static const Color error = Color(0xFFFF6B6B);
  static const Color warning = Color(0xFFF7B731);

  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [gradientTop, gradientBottom],
    stops: [0.0, 1.0],
  );

  static const LinearGradient welcomeGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFFF7B731),
      Color(0xFFE8B732),
      Color(0xFF4ECDC4),
    ],
    stops: [0.0, 0.5, 1.0],
  );

  static const LinearGradient registerGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF4ECDC4),
      Color(0xFF44B4AA),
      Color(0xFFF7B731),
    ],
    stops: [0.0, 0.5, 1.0],
  );
}
