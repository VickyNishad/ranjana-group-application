import '../../../core/errors/result.dart';

class NewsArticle {
  const NewsArticle({
    required this.slug,
    required this.title,
    required this.summary,
    required this.body,
    required this.publishedOn,
    this.category,
    this.imageUrl,
    this.imageAlt,
    this.isDemo = false,
  });

  /// URL-safe identifier used in `/news/<slug>`.
  final String slug;
  final String title;

  /// One- or two-sentence summary (also used as the meta description).
  final String summary;

  /// Article paragraphs.
  final List<String> body;
  final DateTime publishedOn;
  final String? category;
  final String? imageUrl;
  final String? imageAlt;

  /// Sample article; the UI labels it DEMO DATA.
  final bool isDemo;
}

abstract interface class NewsRepository {
  /// Newest first.
  Future<Result<List<NewsArticle>>> getArticles();

  /// `Err(NotFoundFailure)` for unknown slugs.
  Future<Result<NewsArticle>> getArticle(String slug);
}
