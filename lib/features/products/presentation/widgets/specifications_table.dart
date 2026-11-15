import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/responsive/responsive.dart';
import '../../../../core/widgets/site_section.dart';
import '../../domain/entities/product.dart';

/// Technical specifications. A real table on tablet and up; stacked
/// label/value cards on phones (no horizontal scrolling).
///
/// Missing values show "Pending" — values are never guessed.
class SpecificationsTable extends StatelessWidget {
  const SpecificationsTable({super.key, required this.rows});

  final List<SpecRow> rows;

  static const pending = 'Pending';
  static const _headers = ['Property', 'Unit', 'Test method', 'Typical value'];

  @override
  Widget build(BuildContext context) {
    if (rows.isEmpty) {
      return Text(
        'Specifications will be published once verified data is available.',
        style: Theme.of(context).textTheme.bodyMedium,
      );
    }
    return context.breakpoint.isMobile ? _stacked(context) : _table(context);
  }

  Widget _cellText(BuildContext context, String? value, {bool bold = false}) {
    final text = Theme.of(context).textTheme;
    final missing = value == null;
    return Text(
      value ?? pending,
      semanticsLabel: missing ? 'Pending, not yet provided' : null,
      style: (bold ? text.titleSmall : text.bodyMedium)?.copyWith(
        color: missing ? AppColors.textMuted : AppColors.textSecondary,
        fontStyle: missing ? FontStyle.italic : null,
      ),
    );
  }

  Widget _table(BuildContext context) {
    final text = Theme.of(context).textTheme;
    const pad = EdgeInsets.symmetric(
      horizontal: AppSpacing.md,
      vertical: AppSpacing.sm,
    );
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: SectionTone.white.cardDecoration(radius: AppSpacing.radiusMd),
      child: Table(
        key: const Key('spec-table'),
        columnWidths: const {
          0: FlexColumnWidth(3),
          1: FlexColumnWidth(1.4),
          2: FlexColumnWidth(1.8),
          3: FlexColumnWidth(1.8),
        },
        border: const TableBorder(
          horizontalInside: BorderSide(color: AppColors.border),
        ),
        defaultVerticalAlignment: TableCellVerticalAlignment.middle,
        children: [
          TableRow(
            decoration: const BoxDecoration(color: AppColors.surfaceMuted),
            children: [
              for (final h in _headers)
                Semantics(
                  container: true,
                  header: true,
                  child: Padding(
                    padding: pad,
                    child: Text(
                      h,
                      style: text.titleSmall?.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          for (var i = 0; i < rows.length; i++)
            TableRow(
              decoration: const BoxDecoration(color: AppColors.white),
              children: [
                Padding(
                  padding: pad,
                  child: _cellText(context, rows[i].property, bold: true),
                ),
                Padding(padding: pad, child: _cellText(context, rows[i].unit)),
                Padding(
                  padding: pad,
                  child: _cellText(context, rows[i].testMethod),
                ),
                Padding(
                  padding: pad,
                  child: _cellText(context, rows[i].typicalValue),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _stacked(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      key: const Key('spec-cards'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final row in rows)
          Container(
            margin: const EdgeInsets.only(bottom: AppSpacing.sm),
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: SectionTone.white.cardDecoration(
              radius: AppSpacing.radiusMd,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(row.property, style: text.titleMedium),
                const SizedBox(height: AppSpacing.xs),
                for (final (label, value) in [
                  (_headers[1], row.unit),
                  (_headers[2], row.testMethod),
                  (_headers[3], row.typicalValue),
                ])
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.xxs),
                    child: Wrap(
                      spacing: AppSpacing.xs,
                      children: [
                        Text('$label:', style: text.bodySmall),
                        _cellText(context, value),
                      ],
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
