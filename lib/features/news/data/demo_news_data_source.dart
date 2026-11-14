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
  Future<List<Map<String, dynamic>>> fetchArticles() async => _articles;

  static const _body = [
    'This is demonstration content used to preview the article layout. It '
        'does not describe a real Ranjana Group event, product or '
        'announcement.',
    'Real news and insights — such as company updates, product information '
        'and industry perspectives — will be published here once supplied by '
        'Ranjana Group.',
    'Each article supports a title, publication date, category, featured '
        'image, summary and multiple paragraphs of body text.',
  ];

  static const _articles = <Map<String, dynamic>>[
    {
      'slug': 'demo-article-company-update',
      'title': 'Demo Article: Sample Company Update',
      'summary':
          'Sample article showing how company updates will appear in News & '
          'Insights. Real content pending.',
      'category': 'Company News',
      'publishedOn': '2026-10-01',
      'image': 'assets/images/sample/refinery-columns.jpg',
      'imageAlt': 'Refinery distillation columns against a blue sky',
      'demo': true,
      'body': _body,
    },
    {
      'slug': 'demo-article-industry-insight',
      'title': 'Demo Article: Sample Industry Insight',
      'summary':
          'Sample article showing how industry insights will appear in News '
          '& Insights. Real content pending.',
      'category': 'Insights',
      'publishedOn': '2026-08-15',
      'image': 'assets/images/sample/used-drums.jpg',
      'imageAlt': 'Stacked used oil drums',
      'demo': true,
      'body': _body,
    },
    {
      'slug': 'demo-article-quality-update',
      'title': 'Demo Article: Sample Quality Update',
      'summary':
          'Sample article showing how quality and laboratory updates will '
          'appear in News & Insights. Real content pending.',
      'category': 'Quality',
      'publishedOn': '2026-06-20',
      'image': 'assets/images/sample/laboratory.jpg',
      'imageAlt': 'Laboratory technician holding a test tube sample',
      'demo': true,
      'body': _body,
    },
  ];
}
