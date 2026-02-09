import 'package:flutter/material.dart';

class AppColors {
  // Primary colors - Soft blue gradient from mockup
  static const Color primaryLight = Color(0xFF97C4E0);
  static const Color primaryBlue = Color(0xFF7FB3D5);
  static const Color primaryDark = Color(0xFF5A9DC8);
  
  // Background colors
  static const Color backgroundLight = Color(0xFFF5F7FA);
  static const Color backgroundDark = Color(0xFF1A1D26);
  
  // Card colors
  static const Color cardLight = Color(0xFFFFFFFF);
  static const Color cardDark = Color(0xFF252830);
  
  // Text colors
  static const Color textPrimary = Color(0xFF2C3E50);
  static const Color textSecondary = Color(0xFF7F8C9B);
  static const Color textLight = Color(0xFFFFFFFF);
  static const Color textDark = Color(0xFF1A1D26);
  
  // Accent colors
  static const Color accentGreen = Color(0xFF4CAF50);
  static const Color accentRed = Color(0xFFE74C3C);
  static const Color accentOrange = Color(0xFFFF9800);
  static const Color accentBlue = Color(0xFF2196F3);
  
  // Status colors
  static const Color success = Color(0xFF27AE60);
  static const Color error = Color(0xFFE74C3C);
  static const Color warning = Color(0xFFF39C12);
  static const Color info = Color(0xFF3498DB);
  
  // Difficulty colors
  static const Color difficultyEasy = Color(0xFF27AE60);
  static const Color difficultyMedium = Color(0xFFF39C12);
  static const Color difficultyHard = Color(0xFFE74C3C);
  
  // Gradient
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [primaryLight, primaryBlue],
  );
  
  static const LinearGradient darkGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF2C3E50), backgroundDark],
  );
}
