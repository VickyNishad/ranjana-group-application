import 'package:flutter/material.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/widgets/page_header.dart';
import '../../../../core/widgets/planned_content_section.dart';
import '../../../shell/presentation/widgets/site_page.dart';

class ProductsPage extends StatelessWidget {
  const ProductsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return SitePage(
      sections: [
        PageHeader(
          eyebrow: 'Product Catalogue',
          title: AppRoutes.products.title,
        ),
        const PlannedContentSection(
          phase: 'Phase 4',
          sections: [
            'Category filters',
            'Product search',
            'Product cards with grades',
            'Request a quote',
          ],
        ),
      ],
    );
  }
}
