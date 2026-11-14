import 'package:flutter/material.dart';

import '../../../../core/widgets/page_header.dart';
import '../../../../core/widgets/planned_content_section.dart';
import '../../../shell/presentation/widgets/site_page.dart';

/// Phase 2 stub. In Phase 6 this resolves [slug] via the news repository.
class NewsArticlePage extends StatelessWidget {
  const NewsArticlePage({super.key, required this.slug});

  final String slug;

  @override
  Widget build(BuildContext context) {
    return SitePage(
      sections: [
        PageHeader(eyebrow: 'News & Insights', title: 'Article: $slug'),
        const PlannedContentSection(
          phase: 'Phase 6',
          sections: ['Featured image', 'Publication date', 'Article body'],
        ),
      ],
    );
  }
}
