// ============================================================================
// utils/constants.dart — App-wide constants, colors, and configuration
// ============================================================================

import 'package:flutter/material.dart';

// ── Language enum ────────────────────────────────────────────────────────────
enum AppLanguage { telugu, english }

// ── App constants ─────────────────────────────────────────────────────────────
class AppConstants {
  AppConstants._();

  // ── API Configuration ──────────────────────────────────────────────────────
  // Android emulator → localhost of host machine = 10.0.2.2
  // Real device     → your machine's local IP (run `ipconfig` on Windows)
  // Production      → https://your-app.onrender.com
  static const String apiBaseUrl = 'http://10.0.2.2:8000';
  static const String apiKey = 'agritech-dev-key-2024';
  static const Duration apiTimeout = Duration(seconds: 30);

  // ── Color Palette ──────────────────────────────────────────────────────────
  static const Color primaryGreen      = Color(0xFF2E7D32); // Deep forest green
  static const Color lightGreen        = Color(0xFF4CAF50); // Material green
  static const Color accentOrange      = Color(0xFFFF9800); // Harvest orange
  static const Color backgroundLight   = Color(0xFFF1F8E9); // Pale green tint
  static const Color surfaceWhite      = Colors.white;
  static const Color textDark          = Color(0xFF1B5E20); // Very dark green
  static const Color textGrey          = Color(0xFF757575);
  static const Color dividerColor      = Color(0xFFE8F5E9);

  // Severity colors
  static const Color severityHigh      = Color(0xFFD32F2F); // Red
  static const Color severityMedium    = Color(0xFFF57C00); // Deep orange
  static const Color severityLow       = Color(0xFF388E3C); // Green
  static const Color severityNone      = Color(0xFF1976D2); // Blue (healthy)

  // ── Typography ─────────────────────────────────────────────────────────────
  static const double fontXL   = 26.0;
  static const double fontLG   = 20.0;
  static const double fontMD   = 16.0;
  static const double fontSM   = 13.0;
  static const double fontXS   = 11.0;

  // ── Layout ─────────────────────────────────────────────────────────────────
  static const double radiusLG   = 20.0;
  static const double radiusMD   = 12.0;
  static const double radiusSM   = 8.0;
  static const double paddingLG  = 20.0;
  static const double paddingMD  = 16.0;
  static const double paddingSM  = 10.0;
  static const double buttonHeight = 56.0;
  static const double iconSizeLG   = 40.0;
  static const double iconSizeMD   = 28.0;

  // ── SharedPreferences keys ─────────────────────────────────────────────────
  static const String keyLanguage   = 'app_language';
  static const String keyDiagnoses  = 'diagnoses_list';
  static const String keyTtsSpeed   = 'tts_speed';
  static const String keyFirstLaunch = 'first_launch';

  // ── Crop IDs ───────────────────────────────────────────────────────────────
  static const String cropCotton    = 'cotton';
  static const String cropGroundnut = 'groundnut';
  static const String cropRedGram   = 'redgram';
  static const String cropChilli    = 'chilli';
  static const String cropMaize     = 'maize';
  static const String cropAll       = 'all';

  // ── TTS ────────────────────────────────────────────────────────────────────
  static const double ttsSpeedDefault = 0.5;
  static const double ttsPitchDefault = 1.0;
  static const String ttsLanguageTelugu  = 'te-IN';
  static const String ttsLanguageEnglish = 'en-IN';

  // ── Validation ─────────────────────────────────────────────────────────────
  static const int maxImageSizeBytes = 5 * 1024 * 1024; // 5 MB
  static const int maxHistoryCount   = 100;
}

// ── Severity helpers ──────────────────────────────────────────────────────────
extension SeverityExtension on String {
  Color get severityColor {
    switch (toLowerCase()) {
      case 'high':   return AppConstants.severityHigh;
      case 'medium': return AppConstants.severityMedium;
      case 'low':    return AppConstants.severityLow;
      case 'none':   return AppConstants.severityNone;
      default:       return AppConstants.textGrey;
    }
  }

  String get severityIcon {
    switch (toLowerCase()) {
      case 'high':   return '🔴';
      case 'medium': return '🟠';
      case 'low':    return '🟡';
      case 'none':   return '🟢';
      default:       return '⚪';
    }
  }
}
