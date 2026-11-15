import 'package:flutter/material.dart';

import 'site_footer.dart';
import 'site_shell.dart';

/// Scrollable page body used by every page: the page's sections followed by
/// the site footer. Each page owns its scroll, so navigation always starts
/// at the top.
///
/// The header floats over the page. Unless the page's first section is a
/// cinematic image that runs underneath it ([HeaderScope.extendBehindHeader]),
/// a spacer of the header's measured height keeps content clear of it.
class SitePage extends StatelessWidget {
  const SitePage({super.key, required this.sections});

  final List<Widget> sections;

  @override
  Widget build(BuildContext context) {
    final header = HeaderScope.maybeOf(context);
    return CustomScrollView(
      slivers: [
        if (header != null && !header.extendBehindHeader)
          SliverToBoxAdapter(
            child: ValueListenableBuilder<double>(
              valueListenable: header.height,
              builder: (_, h, _) =>
                  SizedBox(key: const Key('header-spacer'), height: h),
            ),
          ),
        SliverList.list(children: sections),
        const SliverToBoxAdapter(child: SiteFooter()),
      ],
    );
  }
}
