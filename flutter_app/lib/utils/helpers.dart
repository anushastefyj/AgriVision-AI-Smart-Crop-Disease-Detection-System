// ============================================================================
// utils/helpers.dart — Utility functions used across the app
// ============================================================================

import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'constants.dart';

class AppHelpers {
  AppHelpers._();

  // ── Date formatting ────────────────────────────────────────────────────────
  static String formatDate(DateTime dt) {
    final now = DateTime.now();
    final diff = now.difference(dt);
    if (diff.inDays == 0) {
      if (diff.inHours == 0) {
        if (diff.inMinutes == 0) return 'Just now';
        return '${diff.inMinutes}m ago';
      }
      return '${diff.inHours}h ago';
    }
    if (diff.inDays == 1) return 'Yesterday';
    if (diff.inDays < 7) return '${diff.inDays} days ago';
    return DateFormat('dd MMM yyyy').format(dt);
  }

  static String formatDateFull(DateTime dt) =>
      DateFormat('dd MMM yyyy, hh:mm a').format(dt);

  // ── Confidence formatting ──────────────────────────────────────────────────
  static String formatConfidence(double confidence) =>
      '${(confidence * 100).toStringAsFixed(1)}%';

  static Color confidenceColor(double confidence) {
    if (confidence >= 0.80) return AppConstants.lightGreen;
    if (confidence >= 0.60) return AppConstants.accentOrange;
    return AppConstants.severityHigh;
  }

  // ── File size ──────────────────────────────────────────────────────────────
  static String formatFileSize(int bytes) {
    if (bytes < 1024) return '${bytes}B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)}KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)}MB';
  }

  // ── Snackbars ──────────────────────────────────────────────────────────────
  static void showSnack(
    BuildContext context,
    String message, {
    bool isError = false,
    Duration duration = const Duration(seconds: 3),
  }) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(color: Colors.white)),
        backgroundColor: isError ? AppConstants.severityHigh : AppConstants.primaryGreen,
        duration: duration,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusSM),
        ),
      ),
    );
  }

  // ── Dialogs ────────────────────────────────────────────────────────────────
  static Future<bool> showConfirmDialog(
    BuildContext context, {
    required String title,
    required String content,
    String confirmText = 'Confirm',
    String cancelText = 'Cancel',
    Color confirmColor = AppConstants.severityHigh,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        content: Text(content),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusMD),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(cancelText),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: confirmColor),
            child: Text(confirmText, style: const TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  // ── Crop icon helper ──────────────────────────────────────────────────────
  static String cropEmoji(String cropId) {
    switch (cropId.toLowerCase()) {
      case 'cotton':    return '🌾';
      case 'groundnut': return '🥜';
      case 'redgram':   return '🌿';
      case 'chilli':    return '🌶️';
      case 'maize':     return '🌽';
      default:          return '🌱';
    }
  }

  static Color cropColor(String cropId) {
    switch (cropId.toLowerCase()) {
      case 'cotton':    return const Color(0xFF5C6BC0); // Indigo
      case 'groundnut': return const Color(0xFFD4A017); // Golden
      case 'redgram':   return const Color(0xFFE64A19); // Deep orange
      case 'chilli':    return const Color(0xFFD32F2F); // Red
      case 'maize':     return const Color(0xFFF9A825); // Amber
      default:          return AppConstants.lightGreen;
    }
  }

  // ── Build share text ──────────────────────────────────────────────────────
  static String buildShareText({
    required String crop,
    required String disease,
    required String severity,
    required String treatment,
    required bool inTelugu,
  }) {
    if (inTelugu) {
      return '🌿 పంట వ్యాధి నిర్ధారణ\n\n'
          'పంట: $crop\n'
          'వ్యాధి: $disease\n'
          'తీవ్రత: $severity\n\n'
          'చికిత్స: $treatment\n\n'
          '📱 పంట వ్యాధి డాక్టర్ యాప్ ద్వారా';
    }
    return '🌿 Crop Disease Diagnosis\n\n'
        'Crop: $crop\n'
        'Disease: $disease\n'
        'Severity: $severity\n\n'
        'Treatment: $treatment\n\n'
        '📱 via Crop Disease Doctor App';
  }

  // ── Input decoration ──────────────────────────────────────────────────────
  static InputDecoration inputDecoration(String label, {IconData? icon}) =>
      InputDecoration(
        labelText: label,
        prefixIcon: icon != null ? Icon(icon, color: AppConstants.primaryGreen) : null,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusMD),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusMD),
          borderSide: const BorderSide(color: AppConstants.primaryGreen, width: 2),
        ),
      );
}
