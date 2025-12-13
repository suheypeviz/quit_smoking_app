import 'package:flutter/material.dart';

/// Maps icon keys coming from JSON into typed Flutter IconData.
/// Keep this list small + curated so your UI stays consistent.
class IconMapper {
  static const Map<String, IconData> _map = {
    // Categories
    'grid_view': Icons.grid_view_rounded,
    'bedtime': Icons.bedtime_rounded,
    'pulmonology': Icons.air_rounded,
    'mood': Icons.sentiment_satisfied_alt_rounded,
    'ecg_heart': Icons.monitor_heart_rounded,
    'fitness_center': Icons.fitness_center_rounded,

    // Generic / reusable
    'info': Icons.info_outline_rounded,
    'timeline': Icons.timeline_rounded,
    'savings': Icons.savings_rounded,
    'sleep': Icons.nightlight_round,
    'lungs': Icons.air_rounded,
    'heart': Icons.favorite_rounded,
    'brain': Icons.psychology_alt_rounded,
  };

  /// Returns a safe icon even if the key is unknown.
  static IconData fromKey(String? key, {IconData fallback = Icons.circle_outlined}) {
    if (key == null) return fallback;
    return _map[key] ?? fallback;
  }

  /// Optional: for debugging unknown keys in dev builds.
  static bool isKnown(String? key) => key != null && _map.containsKey(key);
}
