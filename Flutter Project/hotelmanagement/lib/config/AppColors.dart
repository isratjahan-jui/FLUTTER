import 'package:flutter/material.dart';

class AppColors {
  // Brand Colors
  static const Color primary = Color(0xFF6366F1); // Indigo
  static const Color secondary = Color(0xFFF59E0B); // Amber
  static const Color accent = Color(0xFF10B981); // Emerald
  static const Color background = Color(0xFFF8FAFC);
  static const Color surface = Colors.white;
  static const Color error = Color(0xFFEF4444); // Rose
  
  // Text Colors
  static const Color textPrimary = Color(0xFF1E293B);
  static const Color textSecondary = Color(0xFF64748B);
  static const Color textLight = Colors.white;
  
  // Dashboard Gradients
  static const List<Color> gradientBlue = [Color(0xFF3B82F6), Color(0xFF2563EB)];
  static const List<Color> gradientGreen = [Color(0xFF10B981), Color(0xFF059669)];
  static const List<Color> gradientOrange = [Color(0xFFF59E0B), Color(0xFFD97706)];
  static const List<Color> gradientPurple = [Color(0xFF8B5CF6), Color(0xFF7C3AED)];
  static const List<Color> gradientRose = [Color(0xFFF43F5E), Color(0xFFE11D48)];

  // Role Specific
  static const Color adminColor = Color(0xFF8B5CF6);
  static const Color ownerColor = Color(0xFFF59E0B);
  static const Color customerColor = Color(0xFF3B82F6);
  
  // Helper for Status Backgrounds
  static Color statusBg(Color color) => color.withValues(alpha: 0.1);
}
