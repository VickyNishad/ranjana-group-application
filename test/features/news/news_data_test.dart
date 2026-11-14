import 'package:flutter_test/flutter_test.dart';
import 'package:ranjana_group/core/errors/failure.dart';
import 'package:ranjana_group/core/errors/result.dart';
import 'package:ranjana_group/features/news/data/demo_news_data_source.dart';
import 'package:ranjana_group/features/news/data/news_data.dart';
import 'package:ranjana_group/features/news/domain/news.dart';

class _FakeSource implements NewsDataSource {
  _FakeSource(this.articles, {this.error});
  final List<Map<String, dynamic>> articles;
  final Object? error;

  @override
  Future<List<Map<String, dynamic>>> fetchArticles() async {
    if (error != null) throw error!;
    return articles;
  }
}

Map<String, dynamic> _json(String slug, String date) => {
  'slug': slug,
  'title': 'Title $slug',
  'summary': 'Summary',
  'publishedOn': date,
  'body': ['Paragraph'],
};

void main() {
  group('NewsJson', () {
    test('parses an article', () {
      final a = NewsJson.fromJson({
        ..._json('x', '2026-01-02'),
        'category': 'Insights',
        'demo': true,
      });
      expect(a.slug, 'x');
      expect(a.publishedOn, DateTime(2026, 1, 2));
      expect(a.category, 'Insights');
      expect(a.isDemo, isTrue);
    });

    test('rejects bad dates, missing fields and bad body', () {
      expect(
        () => NewsJson.fromJson(_json('x', 'not-a-date')),
        throwsFormatException,
      );
      expect(() => NewsJson.fromJson({'slug': 'x'}), throwsFormatException);
      expect(
        () => NewsJson.fromJson({..._json('x', '2026-01-01'), 'body': 'text'}),
        throwsFormatException,
      );
    });
  });

  group('NewsRepositoryImpl', () {
    test('sorts newest first', () async {
      final repo = NewsRepositoryImpl(
        _FakeSource([
          _json('old', '2025-01-01'),
          _json('new', '2026-05-01'),
          _json('mid', '2025-09-01'),
        ]),
      );
      final list = (await repo.getArticles()).getOrThrow();
      expect(list.map((a) => a.slug), ['new', 'mid', 'old']);
    });

    test('unknown slug is NotFoundFailure', () async {
      final repo = NewsRepositoryImpl(_FakeSource([_json('a', '2026-01-01')]));
      final r = await repo.getArticle('nope');
      expect((r as Err).failure, isA<NotFoundFailure>());
    });

    test('source exceptions become typed failures (no crash)', () async {
      final repo = NewsRepositoryImpl(
        _FakeSource(const [], error: StateError('backend down')),
      );
      expect(
        (await repo.getArticles() as Err).failure,
        isA<UnexpectedFailure>(),
      );
      expect(
        (await repo.getArticle('x') as Err).failure,
        isA<UnexpectedFailure>(),
      );
    });

    test('malformed data becomes UnexpectedFailure', () async {
      final repo = NewsRepositoryImpl(
        _FakeSource([
          {'slug': 'broken'},
        ]),
      );
      expect(
        (await repo.getArticles() as Err).failure,
        isA<UnexpectedFailure>(),
      );
    });
  });

  group('DEMO news content rules', () {
    late List<NewsArticle> articles;

    setUpAll(() async {
      articles = (await NewsRepositoryImpl(
        const DemoNewsDataSource(),
      ).getArticles()).getOrThrow();
    });

    test('every article is flagged demo with a "Demo Article" title', () {
      expect(articles, isNotEmpty);
      for (final a in articles) {
        expect(a.isDemo, isTrue, reason: a.slug);
        expect(a.title, startsWith('Demo Article:'), reason: a.slug);
        expect(a.slug, matches(RegExp(r'^[a-z0-9-]+$')));
      }
    });

    test('summaries are usable meta descriptions (50–160 chars)', () {
      for (final a in articles) {
        expect(a.summary.length, inInclusiveRange(50, 160), reason: a.slug);
      }
    });

    test('images are tagged sample photos with alt text', () {
      for (final a in articles) {
        expect(a.imageUrl, startsWith('assets/images/sample/'));
        expect(a.imageAlt, isNotNull);
      }
    });
  });
}
