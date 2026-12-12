import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Exact dark olive-obsidian palette from design
  static const Color background = Color(0xFF0A0F0D);
  static const Color surface = Color(0xFF121A17);
  static const Color surfaceElevated = Color(0xFF18231E);
  static const Color surfaceInput = Color(0xFF141E1A);
  static const Color border = Color(0xFF22322B);
  static const Color borderSubtle = Color(0xFF1B2822);

  // Primary Mint / Emerald
  static const Color mint = Color(0xFF3EE6A8);
  static const Color mintDark = Color(0xFF1DB981);
  static const Color mintSoft = Color(0xFF132E24);

  // Secondary Electric Violet (Warranty Vault)
  static const Color violet = Color(0xFFA855F7);
  static const Color violetBright = Color(0xFFC084FC);
  static const Color violetSoft = Color(0xFF281A38);

  // Status & Category Accents
  static const Color amber = Color(0xFFF59E0B);
  static const Color amberSoft = Color(0xFF2E2212);
  static const Color coral = Color(0xFFEF4444);
  static const Color coralSoft = Color(0xFF2E1518);
  static const Color sky = Color(0xFF38BDF8);
  static const Color teal = Color(0xFF2DD4BF);

  // Typography
  static const Color textPrimary = Color(0xFFF3F7F5);
  static const Color textSecondary = Color(0xFF8A9E95);
  static const Color textMuted = Color(0xFF5D7067);
  static const Color textOnMint = Color(0xFF062118);

  // Gradients
  static const LinearGradient mintButtonGradient = LinearGradient(
    colors: [Color(0xFF47F0B2), Color(0xFF2CD898)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient violetButtonGradient = LinearGradient(
    colors: [Color(0xFFB366FF), Color(0xFF9333EA)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient cardSheenGradient = LinearGradient(
    colors: [Color(0xFF16211D), Color(0xFF111916)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient warningBannerGradient = LinearGradient(
    colors: [Color(0xFF2B2012), Color(0xFF1E170F)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}