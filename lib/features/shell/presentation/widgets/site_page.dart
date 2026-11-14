import 'package:flutter/material.dart';

import 'site_footer.dart';

/// Scrollable page body used by every page: the page's sections followed by
/// the site footer. Each page owns its scroll, so navigation always starts
/// at the top.
class SitePage extends StatelessWidget {
  const SitePage({super.key, required this.sections});

  final List<Widget> sections;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverList.list(children: sections),
        const SliverToBoxAdapter(child: SiteFooter()),
      ],
    );
  }
}
