import 'package:flutter/material.dart';

/// Refined minimalist light palette inspired by modern high-contrast SaaS UI.
class AppColors {
  AppColors._();

  // Brand / primary (crisp indigo)
  static const Color primary = Color(0xFF4F46E5);
  static const Color primaryLight = Color(0xFFEEF2FF);

  // Semantic directions
  static const Color give = Color(0xFF059669); // Emerald
  static const Color giveLight = Color(0xFFECFDF5);

  static const Color take = Color(0xFF2563EB); // Electric blue
  static const Color takeLight = Color(0xFFEFF6FF);

  static const Color exchange = Color(0xFF7C3AED);
  static const Color exchangeLight = Color(0xFFF5F3FF);

  static const Color pending = Color(0xFFD97706); // Warm amber
  static const Color pendingLight = Color(0xFFFFFBEB);

  static const Color danger = Color(0xFFDC2626);
  static const Color dangerLight = Color(0xFFFEF2F2);

  static const Color emptyStock = Color(0xFF475569); // Slate
  static const Color emptyStockLight = Color(0xFFF1F5F9);

  // Surfaces & borders (ultra-clean zinc/slate)
  static const Color surface = Color(0xFFF8FAFC);
  static const Color card = Colors.white;
  static const Color border = Color(0xFFE2E8F0);
  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF64748B);
}
