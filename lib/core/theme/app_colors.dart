import 'package:flutter/material.dart';

/// Lito color palette — premium dark theme.
abstract final class AppColors {
  // ── Background layers ──
  static const Color backgroundPrimary = Color(0xFF0F0F13);
  static const Color backgroundCard = Color(0xFF1A1A23);
  static const Color backgroundElevated = Color(0xFF22222E);
  static const Color backgroundSubtle = Color(0xFF16161E);

  // ── Accent ──
  static const Color accentPrimary = Color(0xFF6366F1);
  static const Color accentSecondary = Color(0xFF8B5CF6);
  static const Color accentPrimaryMuted = Color(0x336366F1);

  // ── Semantic ──
  static const Color priorityHigh = Color(0xFFEF4444);
  static const Color priorityMedium = Color(0xFFF59E0B);
  static const Color priorityLow = Color(0xFF10B981);
  static const Color overdue = Color(0xFFEF4444);
  static const Color streakFire = Color(0xFFF97316);
  static const Color success = Color(0xFF22C55E);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);

  // ── Text ──
  static const Color textPrimary = Color(0xFFF1F1F5);
  static const Color textSecondary = Color(0xFF9090A8);
  static const Color textMuted = Color(0xFF52526A);

  // ── Borders & Dividers ──
  static const Color border = Color(0xFF2E2E3E);
  static const Color divider = Color(0xFF23232F);

  // ── Preset habit colors ──
  static const List<Color> habitColorPresets = [
    Color(0xFF6366F1), // Indigo
    Color(0xFF8B5CF6), // Violet
    Color(0xFFEC4899), // Pink
    Color(0xFFEF4444), // Red
    Color(0xFFF97316), // Orange
    Color(0xFFF59E0B), // Amber
    Color(0xFF10B981), // Emerald
    Color(0xFF06B6D4), // Cyan
  ];
}
