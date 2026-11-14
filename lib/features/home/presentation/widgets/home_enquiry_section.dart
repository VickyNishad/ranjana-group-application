import 'package:flutter/material.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/arrow_link.dart';
import '../../../../core/widgets/section_heading.dart';
import '../../../../core/widgets/site_section.dart';
import '../../../../core/widgets/split_layout.dart';
import '../../../contact/presentation/widgets/contact_channels.dart';
import '../../../enquiry/presentation/widgets/quick_enquiry_form.dart';

/// Homepage "Request a Quote" section: intro + contact channels beside the
/// quick enquiry form (stacked on phones/tablets).
class HomeEnquirySection extends StatelessWidget {
  const HomeEnquirySection({super.key});

  @override
  Widget build(BuildContext context) {
    return SiteSection(
      key: const Key('home-enquiry-section'),
      tone: SectionTone.grey,
      semanticLabel: 'Enquiry form',
      child: SplitLayout(
        startFlex: 5,
        endFlex: 6,
        crossAxisAlignment: CrossAxisAlignment.start,
        start: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionHeading(
              eyebrow: 'Enquiry',
              title: 'Request a Quote',
              intro:
                  'Send us a short message and our team will get back to you. '
                  'For detailed bulk or export requirements, use the full '
                  'quotation form.',
            ),
            const SizedBox(height: AppSpacing.xs),
            ArrowLink(
              label: 'Full quotation form',
              path: AppRoutes.contactPath(),
            ),
            const SizedBox(height: AppSpacing.lg),
            const ContactChannelList(compact: true),
          ],
        ),
        end: Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: AppColors.white,
            border: Border.all(color: AppColors.border),
          ),
          child: const QuickEnquiryForm(),
        ),
      ),
    );
  }
}
