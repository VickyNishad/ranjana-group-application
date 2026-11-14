import 'package:flutter/material.dart';

import '../../../achievements/presentation/widgets/achievements_section.dart';
import '../../../clients/presentation/widgets/clients_section.dart';
import '../../../shell/presentation/widgets/site_page.dart';
import '../widgets/capabilities_section.dart';
import '../widgets/enquiry_cta_section.dart';
import '../widgets/hero_carousel_section.dart';
import '../widgets/home_enquiry_section.dart';
import '../widgets/industries_section.dart';
import '../widgets/infrastructure_section.dart';
import '../widgets/intro_section.dart';
import '../widgets/products_section.dart';
import '../widgets/quality_section.dart';
import '../widgets/sustainability_section.dart';

/// Home page: composition only — each section is its own widget.
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return const SitePage(
      sections: [
        HeroCarouselSection(),
        IntroSection(),
        ProductsSection(),
        ClientsSection(),
        AchievementsSection(),
        CapabilitiesSection(),
        InfrastructureSection(),
        QualitySection(),
        IndustriesSection(),
        SustainabilitySection(),
        HomeEnquirySection(),
        EnquiryCtaSection(),
      ],
    );
  }
}
