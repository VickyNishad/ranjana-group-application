import 'package:flutter/material.dart';

import '../../../achievements/presentation/widgets/achievements_section.dart';
import '../../../clients/presentation/widgets/clients_section.dart';
import '../../../shell/presentation/widgets/site_page.dart';
import '../widgets/hero_carousel_section.dart';
import '../widgets/home_enquiry_section.dart';
import '../widgets/intro_section.dart';
import '../widgets/leadership_section.dart';
import '../widgets/manufacturing_quality_section.dart';
import '../widgets/products_section.dart';

/// Home page: composition only — each section is its own widget.
///
/// Order (agreed): hero carousel → introduction → products → major clients
/// → leadership → achievements → manufacturing &
/// quality → enquiry form. The shared header and footer come from the
/// site shell / [SitePage].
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
        LeadershipSection(),
        AchievementsSection(),
        ManufacturingQualitySection(),
        HomeEnquirySection(),
      ],
    );
  }
}
