import 'package:flutter/material.dart';

import '../../../../core/widgets/page_header.dart';
import '../../../../core/widgets/planned_content_section.dart';
import '../../../shell/presentation/widgets/site_page.dart';

/// Phase 2 stub. In Phase 4 this resolves [slug] via the products
/// repository and shows a not-found state for unknown slugs.
class ProductDetailsPage extends StatelessWidget {
  const ProductDetailsPage({super.key, required this.slug});

  final String slug;

  @override
  Widget build(BuildContext context) {
    return SitePage(
      sections: [
        PageHeader(eyebrow: 'Product', title: 'Product: $slug'),
        const PlannedContentSection(
          phase: 'Phase 4',
          sections: [
            'Product hero and description',
            'Available grades',
            'Technical specifications table',
            'Applications and packaging options',
            'TDS / SDS downloads',
            'Related products and enquiry CTA',
          ],
        ),
      ],
    );
  }
}
