import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/constants/company_info.dart';
import '../../../../core/constants/site_images.dart';
import '../../../../core/responsive/responsive.dart';
import '../../../../core/widgets/site_image_view.dart';
import '../../domain/news.dart';
import '../news_providers.dart';

/// Article teaser: image, category, date, title, summary, "Read article".
class NewsCard extends StatelessWidget {
  const NewsCard({super.key, required this.article});

  final NewsArticle article;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final path = AppRoutes.newsArticlePath(article.slug);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.go(path),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            NewsImage(article: article, aspectRatio: 16 / 9),
            Padding(
              padding: EdgeInsets.all(
                AppSpacing.cardPadding.resolve(context.breakpoint),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  NewsMetaLine(article: article),
                  const SizedBox(height: AppSpacing.xs),
                  Semantics(
                    container: true,
                    header: true,
                    child: Text(article.title, style: text.titleLarge),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(article.summary, style: text.bodyMedium),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          'Read article',
                          semanticsLabel: 'Read article: ${article.title}',
                          style: text.labelLarge?.copyWith(
                            color: AppColors.accentText,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      const Icon(
                        Icons.arrow_forward,
                        size: 18,
                        color: AppColors.accentText,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Article image (sample photos tagged) or labelled placeholder.
class NewsImage extends StatelessWidget {
  const NewsImage({
    super.key,
    required this.article,
    this.aspectRatio = 16 / 9,
  });

  final NewsArticle article;
  final double aspectRatio;

  @override
  Widget build(BuildContext context) {
    final url = article.imageUrl;
    return SiteImageView(
      semanticLabel: 'Featured image for ${article.title}',
      icon: Icons.article_outlined,
      aspectRatio: aspectRatio,
      image: url == null
          ? null
          : SiteImage(
              url,
              alt: article.imageAlt ?? 'Featured image for ${article.title}',
              isSample: article.isDemo,
            ),
    );
  }
}

/// "CATEGORY · 1 October 2026 · DEMO DATA".
class NewsMetaLine extends StatelessWidget {
  const NewsMetaLine({super.key, required this.article});

  final NewsArticle article;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Wrap(
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xxs,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (article.category != null)
          Text(article.category!.toUpperCase(), style: text.labelSmall),
        Text(formatNewsDate(article.publishedOn), style: text.bodySmall),
        if (article.isDemo)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: const BoxDecoration(
              color: AppColors.noticeBg,
              borderRadius: BorderRadius.all(
                Radius.circular(AppSpacing.radiusXs),
              ),
            ),
            child: Text(
              kDemoDataLabel,
              style: text.labelSmall?.copyWith(
                color: AppColors.noticeText,
                fontSize: 11,
                letterSpacing: 0.8,
              ),
            ),
          ),
      ],
    );
  }
}
