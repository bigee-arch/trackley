import 'package:flutter/material.dart';

class CrystalShadows {
  /// The signature multi-layered soft shadow for Crystal Clarity design.
  static List<BoxShadow> low() => [
    BoxShadow(
      color: const Color(0xFF191C1E).withValues(alpha: 0.08),
      offset: const Offset(0, 4),
      blurRadius: 20,
      spreadRadius: 0,
    ),
    BoxShadow(
      color: const Color(0xFF191C1E).withValues(alpha: 0.08),
      offset: const Offset(0, 8),
      blurRadius: 40,
      spreadRadius: 0,
    ),
  ];

  /// A more pronounced shadow for floating elements (Navigation Docks, FABs).
  static List<BoxShadow> high() => [
    BoxShadow(
      color: const Color(0xFF0058BC).withValues(alpha: 0.08), // Hint of primary tint
      offset: const Offset(0, 4),
      blurRadius: 12,
      spreadRadius: 0,
    ),
    BoxShadow(
      color: const Color(0xFF191C1E).withValues(alpha: 0.08),
      offset: const Offset(0, 16),
      blurRadius: 32,
      spreadRadius: 0,
    ),
  ];
}
