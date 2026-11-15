import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/responsive/responsive.dart';
import '../../../../core/seo/page_meta.dart';
import '../../../../core/seo/seo_page.dart';
import '../../../../core/widgets/breadcrumbs.dart';
import '../../../../core/widgets/placeholder_notice.dart';
import '../../../../core/widgets/section_heading.dart';
import '../../../../core/widgets/site_section.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../shell/presentation/widgets/site_page.dart';
import '../../domain/news.dart';
import '../news_providers.dart';
import '../widgets/news_card.dart';

/// `/news/<slug>`: loading, not-found (noindex), error, or the article.
class NewsArticlePage extends ConsumerWidget {
  const NewsArticlePage({super.key, required this.slug});

  final String slug;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return switch (ref.watch(newsArticleProvider(slug))) {
      AsyncData(:final value) => _ArticleView(article: value),
      AsyncError(:final error) when error is NotFoundFailure => SeoPage(
        meta: PageMeta(
          title: 'Article Not Found',
          description:
              'The requested article could not be found in Ranjana Group '
              'News & Insights.',
          path: AppRoutes.newsArticlePath(slug),
          noIndex: true,
        ),
        child: SitePage(
          sections: [
            SiteSection(
              reveal: false,
              child: EmptyView(
                title: 'Article not found',
                message: 'This article does not exist or may have moved.',
                action: FilledButton(
                  onPressed: () => context.go(AppRoutes.news.path),
                  child: const Text('All News & Insights'),
                ),
              ),
            ),
          ],
        ),
      ),
      AsyncError(:final error) => SitePage(
        sections: [
          ErrorView(
            error: error,
            onRetry: () => ref.invalidate(newsListProvider),
          ),
        ],
      ),
      _ => const SitePage(sections: [LoadingView(label: 'Loading article')]),
    };
  }
}

class _ArticleView extends ConsumerWidget {
  const _ArticleView({required this.article});

  final NewsArticle article;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final others = (ref.watch(newsListProvider).value ?? const [])
        .where((a) => a.slug != article.slug)
        .take(3)
        .toList();

    return SeoPage(
      meta: PageMeta(
        title: article.title,
        description: article.summary,
        path: AppRoutes.newsArticlePath(article.slug),
        // Demo/sample articles must never be indexed by search engines.
        noIndex: article.isDemo,
      ),
      child: SitePage(
        sections: [
          SiteSection(
            reveal: false,
            verticalScale: 0.75,
            semanticLabel: 'Article',
            child: Align(
              alignment: Alignment.topLeft,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppSpacing.readingWidth,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Breadcrumbs(
                      crumbs: [
                        Crumb('Home', AppRoutes.home.path),
                        Crumb('News & Insights', AppRoutes.news.path),
                        Crumb(article.title),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    NewsMetaLine(article: article),
                    const SizedBox(height: AppSpacing.sm),
                    Semantics(
                      container: true,
                      header: true,
                      child: Text(article.title, style: text.headlineLarge),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(article.summary, style: text.bodyLarge),
                    if (article.isDemo) ...[
                      const SizedBox(height: AppSpacing.md),
                      const PlaceholderNotice.demo(),
                    ],
                    const SizedBox(height: AppSpacing.xl),
                    ClipRRect(
                      borderRadius: const BorderRadius.all(
                        Radius.circular(AppSpacing.radiusMd),
                      ),
                      child: NewsImage(article: article),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    for (final p in article.body)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.md),
                        child: Text(p, style: text.bodyLarge),
                      ),
                    const SizedBox(height: AppSpacing.md),
                    OutlinedButton.icon(
                      onPressed: () => context.go(AppRoutes.news.path),
                      icon: const Icon(Icons.arrow_back),
                      label: const Text('All News & Insights'),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (others.isNotEmpty)
            SiteSection(
              tone: SectionTone.grey,
              semanticLabel: 'More articles',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SectionHeading(
                    eyebrow: 'Keep Reading',
                    title: 'More news & insights',
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  ResponsiveGrid(
                    columns: GridPresets.features,
                    minItemWidth: 260,
                    children: [for (final a in others) NewsCard(article: a)],
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
