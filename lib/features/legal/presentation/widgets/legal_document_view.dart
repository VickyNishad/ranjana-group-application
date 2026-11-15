import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/page_header.dart';
import '../../../../core/widgets/site_section.dart';
import '../../../shell/presentation/widgets/site_page.dart';
import '../content/legal_content.dart';

/// Renders a [LegalDocument] in a narrow reading column with a prominent
/// draft notice. Section guidance is styled as editorial notes, not as
/// policy text.
class LegalDocumentView extends StatelessWidget {
  const LegalDocumentView({super.key, required this.document});

  final LegalDocument document;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return SitePage(
      sections: [
        PageHeader(eyebrow: 'Legal', title: document.title),
        SiteSection(
          reveal: false,
          verticalScale: 0.75,
          semanticLabel: document.title,
          child: Align(
            alignment: Alignment.topLeft,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppSpacing.readingWidth,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    key: const Key('legal-draft-notice'),
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: const BoxDecoration(
                      color: AppColors.noticeBg,
                      border: Border(
                        left: BorderSide(color: AppColors.accent, width: 4),
                      ),
                    ),
                    child: Text(
                      LegalContent.draftNotice,
                      style: text.bodyMedium?.copyWith(
                        color: AppColors.noticeText,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'Last updated: ${document.lastUpdated ?? 'Not yet published'}',
                    style: text.bodySmall,
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  for (var i = 0; i < document.sections.length; i++) ...[
                    Semantics(
                      container: true,
                      header: true,
                      child: Text(
                        '${i + 1}. ${document.sections[i].heading}',
                        style: text.headlineSmall,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'To be completed: ${document.sections[i].guidance}',
                      style: text.bodyMedium?.copyWith(
                        color: AppColors.textMuted,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                  ],
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
