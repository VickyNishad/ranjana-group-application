import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/constants/site_images.dart';
import '../../../../core/responsive/responsive.dart';
import '../../../../core/widgets/page_header.dart';
import '../../../../core/widgets/placeholder_notice.dart';
import '../../../../core/widgets/site_section.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../shell/presentation/widgets/site_page.dart';
import '../news_providers.dart';
import '../widgets/news_card.dart';

class NewsPage extends ConsumerWidget {
  const NewsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final articles = ref.watch(newsListProvider);

    return SitePage(
      sections: [
        PageHeader(
          image: SiteImages.usedOilDrums,
          eyebrow: 'Insights',
          title: AppRoutes.news.title,
          intro: 'Company news, product updates and industry insights.',
        ),
        SiteSection(
          reveal: false,
          verticalScale: 0.75,
          semanticLabel: 'Articles',
          child: switch (articles) {
            AsyncData(:final value) when value.isEmpty => const EmptyView(
              title: 'No articles yet',
              message: 'News and insights will be published here soon.',
            ),
            AsyncData(:final value) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (value.any((a) => a.isDemo)) ...[
                  const PlaceholderNotice.demo(),
                  const SizedBox(height: AppSpacing.lg),
                ],
                ResponsiveGrid(
                  columns: GridPresets.features,
                  minItemWidth: 260,
                  children: [for (final a in value) NewsCard(article: a)],
                ),
              ],
            ),
            AsyncError(:final error) => ErrorView(
              error: error,
              onRetry: () => ref.invalidate(newsListProvider),
            ),
            _ => const LoadingView(label: 'Loading articles'),
          },
        ),
      ],
    );
  }
}
