import 'package:flutter/material.dart';

import '../../domain/achievement.dart';

/// Achievements / Our Strength — centralised, configurable figures.
///
/// CONTENT RULES: only verified values. Currently the single verified figure
/// is "3 Product Categories" (Base Oil, Lubricants, Grease — supplied by
/// Ranjana Group). It counts categories, NOT individual products. All other
/// figures stay null (shown as placeholders) until Ranjana Group supplies
/// verified data.
abstract final class AchievementsContent {
  static const eyebrow = 'Our Strength';
  static const title = 'Ranjana Group at a glance';

  static const productCategoriesCount = 3;

  static const items = <Achievement>[
    Achievement(icon: Icons.history_toggle_off, label: 'Years of Experience'),
    Achievement(
      icon: Icons.category_outlined,
      label: 'Product Categories',
      value: productCategoriesCount,
    ),
    Achievement(icon: Icons.handshake_outlined, label: 'Clients Served'),
    Achievement(
      icon: Icons.precision_manufacturing_outlined,
      label: 'Production Capacity',
    ),
    Achievement(
      icon: Icons.workspace_premium_outlined,
      label: 'Quality Certifications',
    ),
  ];
}
