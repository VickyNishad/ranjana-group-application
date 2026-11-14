import '../../../core/errors/failure.dart';
import '../../../core/errors/guard.dart';
import '../../../core/errors/result.dart';
import '../domain/news.dart';

/// Raw news source (JSON-shaped maps): demo now, CMS/API later.
abstract interface class NewsDataSource {
  Future<List<Map<String, dynamic>>> fetchArticles();
}

/// JSON ⇄ entity mapping shared by all news sources.
abstract final class NewsJson {
  static NewsArticle fromJson(Map<String, dynamic> json) {
    String req(String key) {
      final v = json[key];
      if (v is String && v.trim().isNotEmpty) return v;
      throw FormatException('Missing or invalid "$key"');
    }

    String? opt(String key) {
      final v = json[key];
      if (v == null) return null;
      if (v is String) return v.trim().isEmpty ? null : v;
      throw FormatException('Invalid "$key"');
    }

    final body = json['body'];
    if (body is! List || body.any((p) => p is! String)) {
      throw const FormatException('Invalid "body"');
    }
    final date = DateTime.tryParse(req('publishedOn'));
    if (date == null) throw const FormatException('Invalid "publishedOn"');

    return NewsArticle(
      slug: req('slug'),
      title: req('title'),
      summary: req('summary'),
      body: List.unmodifiable(body.cast<String>()),
      publishedOn: date,
      category: opt('category'),
      imageUrl: opt('image'),
      imageAlt: opt('imageAlt'),
      isDemo: json['demo'] == true,
    );
  }
}

class NewsRepositoryImpl implements NewsRepository {
  NewsRepositoryImpl(this._source);

  final NewsDataSource _source;
  List<NewsArticle>? _cache;

  @override
  Future<Result<List<NewsArticle>>> getArticles() => guardResult(() async {
    return _cache ??=
        (await _source.fetchArticles()).map(NewsJson.fromJson).toList()
          ..sort((a, b) => b.publishedOn.compareTo(a.publishedOn));
  });

  @override
  Future<Result<NewsArticle>> getArticle(String slug) async {
    final all = await getArticles();
    return switch (all) {
      Err(:final failure) => Err(failure),
      Ok(:final value) => _find(value, slug),
    };
  }

  Result<NewsArticle> _find(List<NewsArticle> articles, String slug) {
    for (final a in articles) {
      if (a.slug == slug) return Ok(a);
    }
    return Err(NotFoundFailure('No article with slug "$slug"'));
  }
}
