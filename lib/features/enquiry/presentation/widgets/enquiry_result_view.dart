import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../domain/enquiry.dart';

/// Shown after submit. In demo mode (`delivered == false`) it states plainly
/// that NOTHING was sent — the site must never imply otherwise.
class EnquiryResultView extends StatelessWidget {
  const EnquiryResultView({
    super.key,
    required this.enquiry,
    required this.submission,
    required this.onNewEnquiry,
  });

  final Enquiry enquiry;
  final EnquirySubmission submission;
  final VoidCallback onNewEnquiry;

  static const demoTitle = 'Demo mode — your enquiry was NOT sent';

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final delivered = submission.delivered;

    final rows = <(String, String?)>[
      ('Contact person', enquiry.contactPerson),
      ('Company', enquiry.companyName),
      ('Email', enquiry.email),
      ('Country', enquiry.country.name),
      ('Mobile', enquiry.internationalMobile),
      ('Product', enquiry.productName ?? 'Other / not listed'),
      ('Grade', enquiry.grade),
      ('Quantity', '${_formatQty(enquiry.quantity)} ${enquiry.unit}'),
      ('Packaging', enquiry.packaging),
      ('Delivery location', enquiry.deliveryLocation),
      ('Message', enquiry.message),
    ].where((r) => r.$2 != null);

    return Semantics(
      liveRegion: true,
      container: true,
      child: Column(
        key: const Key('enquiry-result'),
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: delivered ? AppColors.white : AppColors.noticeBg,
              border: Border(
                left: BorderSide(
                  color: delivered ? AppColors.success : AppColors.accent,
                  width: 4,
                ),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  delivered ? Icons.check_circle_outline : Icons.info_outline,
                  size: 32,
                  color: delivered ? AppColors.success : AppColors.noticeText,
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Semantics(
                        container: true,
                        header: true,
                        child: Text(
                          delivered
                              ? 'Thank you — your enquiry has been received'
                              : demoTitle,
                          style: text.titleLarge?.copyWith(
                            color: delivered
                                ? AppColors.primary
                                : AppColors.noticeText,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        delivered
                            ? 'Our team will contact you shortly.'
                                  '${submission.reference == null ? '' : ' Reference: ${submission.reference}.'}'
                            : 'This website is not yet connected to an '
                                  'enquiry system. Your details were NOT sent '
                                  'to Ranjana Group and have NOT been stored. '
                                  'Please contact Ranjana Group directly using '
                                  'the contact details on this page.',
                        style: text.bodyMedium?.copyWith(
                          color: delivered
                              ? AppColors.textSecondary
                              : AppColors.noticeText,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text('What you entered', style: text.titleMedium),
          const SizedBox(height: AppSpacing.xs),
          for (final (label, value) in rows)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(text: '$label: ', style: text.bodySmall),
                    TextSpan(text: value, style: text.bodyMedium),
                  ],
                ),
              ),
            ),
          const SizedBox(height: AppSpacing.lg),
          OutlinedButton(
            onPressed: onNewEnquiry,
            child: const Text('Start a new enquiry'),
          ),
        ],
      ),
    );
  }

  static String _formatQty(double q) =>
      q == q.roundToDouble() ? q.toStringAsFixed(0) : q.toString();
}
