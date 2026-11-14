import 'package:flutter/material.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/widgets/cta_band.dart';
import '../content/home_content.dart';

/// Closing call-to-action band leading to the enquiry form.
class EnquiryCtaSection extends StatelessWidget {
  const EnquiryCtaSection({super.key});

  @override
  Widget build(BuildContext context) {
    return CtaBand(
      title: HomeContent.ctaTitle,
      body: HomeContent.ctaBody,
      primaryLabel: HomeContent.ctaPrimary,
      primaryPath: AppRoutes.contactPath(),
      secondaryLabel: HomeContent.ctaSecondary,
      secondaryPath: AppRoutes.products.path,
    );
  }
}
