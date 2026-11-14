import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../data/demo_news_data_source.dart';
import '../data/news_data.dart';
import '../domain/news.dart';

/// Swap DemoNewsDataSource for a CMS/API source here.
final newsDataSourceProvider = Provider<NewsDataSource>(
  (ref) => const DemoNewsDataSource(),
);

final newsRepositoryProvider = Provider<NewsRepository>(
  (ref) => NewsRepositoryImpl(ref.watch(newsDataSourceProvider)),
);

/// All articles, newest first.
final newsListProvider = FutureProvider<List<NewsArticle>>((ref) async {
  final result = await ref.watch(newsRepositoryProvider).getArticles();
  return result.getOrThrow();
});

final newsArticleProvider = FutureProvider.family<NewsArticle, String>((
  ref,
  slug,
) async {
  final result = await ref.watch(newsRepositoryProvider).getArticle(slug);
  return result.getOrThrow();
});

/// Display format for publication dates, e.g. "1 October 2026".
String formatNewsDate(DateTime date) => DateFormat('d MMMM yyyy').format(date);
