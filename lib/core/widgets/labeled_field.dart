import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_spacing.dart';

/// Form field with its label ABOVE the input (13 px, medium weight).
///
/// The label and the field are merged into one semantics node, so screen
/// readers still announce the field by its label ("Name, text field").
/// Use with inputs that have no `labelText` in their decoration.
class LabeledField extends StatelessWidget {
  const LabeledField({super.key, required this.label, required this.child});

  final String label;
  final Widget child;

  /// Gap between the label and the input.
  static const double gap = 6;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.labelMedium?.copyWith(
      color: AppColors.textPrimary,
      fontWeight: FontWeight.w500,
    );
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: AppSpacing.xxs / 2),
            child: Text(label, style: style),
          ),
          const SizedBox(height: gap),
          child,
        ],
      ),
    );
  }
}
