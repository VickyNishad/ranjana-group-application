import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_effects.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/constants/site_images.dart';
import '../../../../core/responsive/responsive.dart';
import '../../../../core/widgets/section_heading.dart';
import '../../../../core/widgets/site_section.dart';
import '../../../../core/widgets/split_layout.dart';
import '../../../contact/presentation/widgets/contact_channels.dart';
import '../../../enquiry/domain/enquiry_request.dart';
import '../../../enquiry/presentation/widgets/unified_enquiry_form.dart';

/// Homepage "Request a Quote" section: intro + contact channels beside the
/// quick enquiry form (stacked on phones/tablets).
class HomeEnquirySection extends StatelessWidget {
  const HomeEnquirySection({super.key});

  @override
  Widget build(BuildContext context) {
    return SiteSection(
      key: const Key('home-enquiry-section'),
      // Dark photo band; the form itself sits on a solid white card.
      backgroundImage: SiteImages.productionLine,
      semanticLabel: 'Enquiry form',
      child: SplitLayout(
        startFlex: 5,
        endFlex: 6,
        crossAxisAlignment: CrossAxisAlignment.start,
        start: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeading(
              eyebrow: 'Enquiry',
              title: 'Request a Quote',
              intro:
                  'Send a general enquiry or request a quotation using the '
                  'form, or reach our team directly.',
            ),
            SizedBox(height: AppSpacing.lg),
            ContactChannelList(compact: true),
          ],
        ),
        end: SectionToneScope(
          // Light card inside the dark band: content uses light-tone colours.
          tone: SectionTone.white,
          child: Container(
            padding: EdgeInsets.all(
              context.breakpoint.isMobile ? AppSpacing.lg - 4 : AppSpacing.xl,
            ),
            decoration: const BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.all(
                Radius.circular(AppSpacing.radiusLg),
              ),
              boxShadow: AppEffects.cardShadowRaised,
            ),
            child: const UnifiedEnquiryForm(
              formId: 'home',
              initialType: RequestType.quote,
            ),
          ),
        ),
      ),
    );
  }
}
