import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/utils/link_launcher.dart';
import '../../../../core/widgets/site_section.dart';
import '../../domain/entities/product.dart';

/// TDS / SDS download list. Documents without a file show a disabled
/// button and "Document pending" — no fake download links.
class ProductDocuments extends StatelessWidget {
  const ProductDocuments({super.key, required this.documents});

  final List<ProductDocument> documents;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    if (documents.isEmpty) {
      return Text(
        'Documents will be published once available.',
        style: text.bodyMedium,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final doc in documents)
          Container(
            margin: const EdgeInsets.only(bottom: AppSpacing.sm),
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: SectionTone.white.cardDecoration(
              radius: AppSpacing.radiusMd,
            ),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSpacing.md,
              runSpacing: AppSpacing.sm,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.picture_as_pdf_outlined,
                      color: AppColors.accentText,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Flexible(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '${doc.type.label} (${doc.type.code})',
                            style: text.titleMedium,
                          ),
                          Text(
                            doc.isAvailable
                                ? 'PDF document'
                                : 'Document pending',
                            style: text.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                OutlinedButton.icon(
                  onPressed: doc.isAvailable
                      ? () => openExternalUrl(doc.url!)
                      : null,
                  icon: const Icon(Icons.download),
                  label: Text(
                    'Download ${doc.type.code}',
                    semanticsLabel: doc.isAvailable
                        ? 'Download ${doc.type.label}'
                        : '${doc.type.label} not yet available',
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
