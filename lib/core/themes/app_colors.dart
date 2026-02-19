import 'package:flutter/material.dart';

/// App Color Palette - Professional, Construction, Industrial
class AppColors {
  // Primary Colors
  static const Color deepTeal =
      Color(0xFF0F464C); // Headers, nav, primary actions
  static const Color architecturalBeige =
      Color(0xFFC6A75E); // CTAs, highlights, active states

  // Secondary Colors
  static const Color softMint =
      Color(0xFFC8DFDA); // Accents, tags, subtle highlights

  // Surface & Background
  static const Color surface = Color(0xFFF4F7F6); // Cards, elevated surfaces
  static const Color background = Color(0xFFC8DFDA); // Main background

  // Text Colors
  static const Color textPrimary = Color(0xFF102A2C); // Main text, headings
  static const Color textSecondary =
      Color(0xFF5F7C7E); // Secondary text, labels

  // Neutral Colors
  static const Color white = Color(0xFFFFFFFF);
  static const Color offWhite = Color(0xFFFAFAFA);
  static const Color lightGray = Color(0xFFE0E0E0);
  static const Color mediumGray = Color(0xFF9E9E9E);
  static const Color darkGray = Color(0xFF424242);
  static const Color black = Color(0xFF000000);

  // Semantic Colors
  static const Color success = Color(0xFF2E7D32); // Green for completed states
  static const Color error = Color(0xFFC62828); // Red for errors/warnings
  static const Color warning = Color(0xFFF4A261); // Amber for warnings
  static const Color info = architecturalBeige;

  // Legacy aliases for backward compatibility (will be phased out)
  static const Color adventureOrange = architecturalBeige;
  static const Color deepTravelBlue = deepTeal;
  static const Color softTeal = softMint;
  static const Color sandYellow = surface;
  static const Color coralRed = error;

  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [deepTeal, Color(0xFF1A6A73)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient accentGradient = LinearGradient(
    colors: [architecturalBeige, Color.fromARGB(255, 210, 183, 121)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
