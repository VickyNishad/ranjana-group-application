/// Phase 7 — static, crawlable HTML per route.
///
/// After `flutter build web`, every known route gets its own HTML file with
/// route-specific `<title>`, meta description, robots, Open Graph, canonical
/// (only when the production origin is known) and a plain-HTML content block
/// (heading, description, links) that crawlers can read without JavaScript.
/// The Flutter app still boots from the same file and replaces the block.
///
/// Pure Dart: uses only Flutter-free sources (route registry, catalogue and
/// demo news data, company info) so it runs with `dart run`.
library;

import 'package:ranjana_group/app/router/app_routes.dart';
import 'package:ranjana_group/core/constants/company_info.dart';
import 'package:ranjana_group/core/seo/seo_text.dart';
import 'package:ranjana_group/features/news/data/demo_news_articles.dart';
import 'package:ranjana_group/features/products/data/datasources/catalogue_data_source.dart';

/// Marker proving a file has already been processed.
const seoContentId = 'seo-content';

class StaticPage {
  const StaticPage({
    required this.path,
    required this.title,
    required this.description,
    this.isHome = false,
    this.noIndex = false,
    this.inSitemap = true,
    this.links = const [],
  });

  final String path;
  final String title;
  final String description;
  final bool isHome;
  final bool noIndex;
  final bool inSitemap;

  /// Extra page-specific links (e.g. product pages from the catalogue).
  final List<({String label, String href})> links;

  String get documentTitle => documentTitleFor(this);

  /// Output file relative to the build directory (`cleanUrls` hosting:
  /// `/products` → `products.html`).
  String get fileName => switch (path) {
    '/' => 'index.html',
    '/404' => '404.html',
    _ => '${path.substring(1)}.html',
  };
}

String documentTitleFor(StaticPage p) =>
    documentTitle(p.title, isHome: p.isHome);

/// Navigation links rendered in every static page.
const primaryRoutes = [
  AppRoutes.home,
  AppRoutes.about,
  AppRoutes.products,
  AppRoutes.manufacturing,
  AppRoutes.quality,
  AppRoutes.sustainability,
  AppRoutes.industries,
  AppRoutes.news,
  AppRoutes.contact,
];

/// Every page to generate: static routes, catalogue products, news articles
/// and the 404 page.
Future<List<StaticPage>> buildStaticPages() async {
  final products = await const CatalogueProductDataSource().fetchProducts();
  final productLinks = [
    for (final p in products)
      (
        label: p['name'] as String,
        href: AppRoutes.productPath(p['slug'] as String),
      ),
  ];
  final articleLinks = [
    for (final a in demoNewsArticles)
      if (a['demo'] != true)
        (
          label: a['title'] as String,
          href: AppRoutes.newsArticlePath(a['slug'] as String),
        ),
  ];

  return [
    for (final r in AppRoutes.all.where((r) => !r.isDynamic))
      StaticPage(
        path: r.path,
        title: r.title,
        description: r.description,
        isHome: r == AppRoutes.home,
        inSitemap: r.indexable,
        links: switch (r) {
          AppRoutes.products || AppRoutes.home => productLinks,
          AppRoutes.news => articleLinks,
          _ => const [],
        },
      ),
    for (final p in products)
      StaticPage(
        path: AppRoutes.productPath(p['slug'] as String),
        title: p['name'] as String,
        description: p['shortDescription'] as String,
        links: [(label: 'All products', href: AppRoutes.products.path)],
      ),
    for (final a in demoNewsArticles)
      StaticPage(
        path: AppRoutes.newsArticlePath(a['slug'] as String),
        title: a['title'] as String,
        description: a['summary'] as String,
        // Demo/sample articles are never indexed or listed.
        noIndex: a['demo'] == true,
        inSitemap: a['demo'] != true,
        links: [(label: 'All news', href: AppRoutes.news.path)],
      ),
    const StaticPage(
      path: '/404',
      title: 'Page Not Found',
      description: 'The requested page could not be found.',
      noIndex: true,
      inSitemap: false,
    ),
  ];
}

String escapeHtml(String s) => s
    .replaceAll('&', '&amp;')
    .replaceAll('<', '&lt;')
    .replaceAll('>', '&gt;')
    .replaceAll('"', '&quot;')
    .replaceAll("'", '&#39;');

/// Renders [page] from the Flutter build's `index.html` [template].
String renderPage(String template, StaticPage page, {String? siteUrl}) {
  if (template.contains('id="$seoContentId"')) {
    throw StateError(
      'index.html was already processed — run `flutter build web` first.',
    );
  }
  final title = escapeHtml(page.documentTitle);
  final description = escapeHtml(page.description);
  final canonical = (siteUrl == null || page.noIndex)
      ? null
      : absoluteUrl(siteUrl, page.path);

  final head = StringBuffer()
    ..writeln('<title>$title</title>')
    ..writeln('  <meta name="description" content="$description">')
    ..writeln(
      '  <meta name="robots" content="${page.noIndex ? 'noindex, follow' : 'index, follow'}">',
    )
    ..writeln(
      '  <meta property="og:site_name" content="${CompanyInfo.brandName}">',
    )
    ..writeln('  <meta property="og:title" content="$title">')
    ..writeln('  <meta property="og:description" content="$description">')
    ..writeln('  <meta property="og:type" content="website">')
    ..writeln('  <meta name="twitter:card" content="summary">');
  if (canonical != null) {
    head
      ..writeln('  <link rel="canonical" href="${escapeHtml(canonical)}">')
      ..writeln(
        '  <meta property="og:url" content="${escapeHtml(canonical)}">',
      );
  }
  if (page.isHome) {
    // Only verified facts: the brand name (and URL once the domain exists).
    head.writeln(
      '  <script type="application/ld+json">{"@context":"https://schema.org",'
      '"@type":"Organization","name":"${CompanyInfo.brandName}"'
      '${siteUrl == null ? '' : ',"url":"$siteUrl/"'}}</script>',
    );
  }
  head.writeln(_style);

  final nav = primaryRoutes
      .map((r) => '<a href="${r.path}">${escapeHtml(r.label)}</a>')
      .join('\n        ');
  final links = page.links.isEmpty
      ? ''
      : '\n      <ul>\n${page.links.map((l) => '        <li><a href="${escapeHtml(l.href)}">${escapeHtml(l.label)}</a></li>').join('\n')}\n      </ul>';

  final body =
      '''
  <div id="$seoContentId">
    <header>
      <a class="brand" href="/">${CompanyInfo.brandName}</a>
      <nav aria-label="Main">
        $nav
      </nav>
    </header>
    <main>
      <h1>${escapeHtml(page.isHome ? CompanyInfo.brandName : page.title)}</h1>
      <p>$description</p>$links
    </main>
    <footer>
      <a href="${AppRoutes.privacy.path}">${escapeHtml(AppRoutes.privacy.label)}</a>
      <a href="${AppRoutes.terms.path}">${escapeHtml(AppRoutes.terms.label)}</a>
    </footer>
  </div>
  <noscript>This website needs JavaScript for the full experience.</noscript>
''';

  return template
      .replaceFirst(
        RegExp(r'<title>.*?</title>', dotAll: true),
        head.toString().trimRight(),
      )
      .replaceFirst(RegExp(r'\s*<meta name="description"[^>]*>'), '')
      .replaceFirst('<body>', '<body>\n$body');
}

/// Readable pre-render styling; hidden as soon as Flutter adds its view.
const _style = '''
  <style>
    body{margin:0}
    noscript{display:block;font-family:system-ui,sans-serif;padding:16px 24px;color:#5B6B80}
    #seo-content{font-family:Poppins,system-ui,-apple-system,"Segoe UI",Roboto,sans-serif;color:#46566B;max-width:960px;margin:0 auto;padding:0 24px}
    #seo-content header{background:#071D3A;margin:0 -24px;padding:16px 24px}
    #seo-content header a{color:#fff;margin-right:16px;text-decoration:none;line-height:2}
    #seo-content .brand{font-weight:700;display:block}
    #seo-content h1{color:#152B4A}
    #seo-content a{color:#C2410C}
    #seo-content footer a{margin-right:16px}
    #seo-content:has(~ flutter-view){display:none}
  </style>''';

/// `sitemap.xml` listing indexable pages (requires the production origin).
String renderSitemap(List<StaticPage> pages, String siteUrl) {
  final urls = pages
      .where((p) => p.inSitemap && !p.noIndex)
      .map(
        (p) =>
            '  <url><loc>${escapeHtml(absoluteUrl(siteUrl, p.path))}</loc></url>',
      )
      .join('\n');
  return '<?xml version="1.0" encoding="UTF-8"?>\n'
      '<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">\n'
      '$urls\n</urlset>\n';
}

/// `robots.txt`; references the sitemap only when the origin is known.
String renderRobots({String? siteUrl}) =>
    'User-agent: *\nAllow: /\n'
    '${siteUrl == null ? '' : 'Sitemap: $siteUrl/sitemap.xml\n'}';
