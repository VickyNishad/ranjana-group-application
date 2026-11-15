import 'package:flutter/material.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/constants/site_images.dart';
import '../../../../core/responsive/responsive.dart';
import '../../../../core/widgets/page_header.dart';
import '../../../../core/widgets/section_heading.dart';
import '../../../../core/widgets/site_section.dart';
import '../../../../core/widgets/split_layout.dart';
import '../../../enquiry/presentation/widgets/enquiry_form.dart';
import '../../../shell/presentation/widgets/site_page.dart';
import '../widgets/contact_channels.dart';
import '../widgets/location_map_panel.dart';

/// Contact & enquiry page. `/contact?product=<slug>` pre-selects a product.
class ContactPage extends StatelessWidget {
  const ContactPage({super.key, this.productSlug});

  final String? productSlug;

  @override
  Widget build(BuildContext context) {
    return SitePage(
      sections: [
        PageHeader(
          image: SiteImages.productionLine,
          eyebrow: 'Get in touch',
          title: AppRoutes.contact.title,
          intro:
              'Request a quotation or send a bulk purchase enquiry. We '
              'welcome buyers from India and international markets.',
        ),
        SiteSection(
          reveal: false,
          verticalScale: 0.75,
          semanticLabel: 'Enquiry form and contact details',
          child: SplitLayout(
            startFlex: 7,
            endFlex: 4,
            crossAxisAlignment: CrossAxisAlignment.start,
            start: Container(
              padding: EdgeInsets.all(_panelPadding(context)),
              decoration: SectionTone.white.cardDecoration(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SectionHeading(
                    eyebrow: 'Business Enquiry',
                    title: 'Request a quote',
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  EnquiryForm(initialProductSlug: productSlug),
                ],
              ),
            ),
            end: const _ContactInfoCard(),
          ),
        ),
        const SiteSection(
          tone: SectionTone.grey,
          semanticLabel: 'Business location',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionHeading(eyebrow: 'Location', title: 'Find us'),
              SizedBox(height: AppSpacing.lg),
              LocationMapPanel(),
            ],
          ),
        ),
      ],
    );
  }
}

/// Inner padding of the contact page panels (20 px phones, 32 px wider).
double _panelPadding(BuildContext context) =>
    context.breakpoint.isMobile ? AppSpacing.lg - 4 : AppSpacing.xl;

class _ContactInfoCard extends StatelessWidget {
  const _ContactInfoCard();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.all(Radius.circular(AppSpacing.radiusLg)),
      ),
      child: Padding(
        padding: EdgeInsets.all(_panelPadding(context)),
        child: const SectionToneScope(
          tone: SectionTone.navy,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionHeading(eyebrow: 'Contact', title: 'Talk to our team'),
              SizedBox(height: AppSpacing.lg),
              ContactChannelList(),
            ],
          ),
        ),
      ),
    );
  }
}
