import 'demo_news_articles.dart';
import 'news_data.dart';

/// ===========================================================================
/// DEMO DATA — NOT REAL RANJANA GROUP NEWS.
///
/// Sample articles used only to build and test the News & Insights pages.
/// Titles, dates and text are placeholders, flagged `demo: true`, and
/// labelled "DEMO DATA" on screen. Images are SAMPLE stock photos.
/// Replace with real articles (or a CMS/API data source) before launch.
/// ===========================================================================
class DemoNewsDataSource implements NewsDataSource {
  const DemoNewsDataSource();

  @override
  Future<List<Map<String, dynamic>>> fetchArticles() async => demoNewsArticles;
}
