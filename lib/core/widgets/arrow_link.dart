import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme/app_spacing.dart';
import 'site_section.dart';

/// "Learn more →" style internal link. Colour follows the [SectionTone].
class ArrowLink extends StatelessWidget {
  const ArrowLink({super.key, required this.label, required this.path});

  final String label;
  final String path;

  @override
  Widget build(BuildContext context) {
    final tone = SectionTone.of(context);
    return TextButton(
      onPressed: () => context.go(path),
      style: TextButton.styleFrom(
        foregroundColor: tone.accent,
        padding: const EdgeInsets.symmetric(horizontal: 0),
        alignment: Alignment.centerLeft,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(child: Text(label)),
          const SizedBox(width: AppSpacing.xs),
          const Icon(Icons.arrow_forward, size: 18),
        ],
      ),
    );
  }
}
