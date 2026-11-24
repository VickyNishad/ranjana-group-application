import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ranjana_group/app/router/app_routes.dart';

import '../../tool/seo/static_pages.dart';

const _template = '''
<!DOCTYPE html>
<html lang="en">
<head>
  <base href="/">
  <meta charset="UTF-8">
  <meta name="description" content="Original description.">
  <title>Ranjana Group</title>
</head>
<body>
  <script src="flutter_bootstrap.js" async></script>
</body>
</html>
''';

const _site = 'https://www.example.com';

void main() {
  late List<StaticPage> pages;
  setUpAll(() async => pages = await buildStaticPages());

  StaticPage page(String path) => pages.singleWhere((p) => p.path == path);

  group('page list', () {
    test('every static route, every product, every article and the 404', () {
      final paths = pages.map((p) => p.path).toSet();
      for (final r in AppRoutes.all.where((r) => !r.isDynamic)) {
        expect(paths, contains(r.path));
      }
      for (final slug in ['base-oil', 'lubricants', 'grease']) {
        expect(paths, contains('/products/$slug'));
      }
      expect(paths, contains('/news/demo-article-company-update'));
      expect(paths, contains('/404'));
      expect(paths.length, pages.length, reason: 'no duplicates');
    });

    test('file names suit cleanUrls hosting', () {
      expect(page('/').fileName, 'index.html');
      expect(page('/products').fileName, 'products.html');
      expect(page('/products/base-oil').fileName, 'products/base-oil.html');
      expect(page('/404').fileName, '404.html');
    });

    test('demo articles and the 404 page are noindex and not in sitemap', () {
      for (final p in pages.where((p) => p.path.startsWith('/news/'))) {
        expect(p.noIndex, isTrue, reason: p.path);
        expect(p.inSitemap, isFalse, reason: p.path);
      }
      expect(page('/404').noIndex, isTrue);
    });

    test('titles match the app (shared rule)', () {
      expect(
        page('/').documentTitle,
        'Ranjana Group — ${AppRoutes.home.title}',
      );
      expect(page('/about').documentTitle, 'About Us | Ranjana Group');
      expect(
        page('/products/base-oil').documentTitle,
        'Re-Refine Base Oil | Ranjana Group',
      );
    });
  });

  group('rendered HTML', () {
    test('route-specific title, description, robots and h1', () {
      final html = renderPage(_template, page('/about'));
      expect(html, contains('<title>About Us | Ranjana Group</title>'));
      expect(
        html,
        contains(
          '<meta name="description" content="${escapeHtml(AppRoutes.about.description)}">',
        ),
      );
      expect(html, isNot(contains('Original description.')));
      expect('<title>'.allMatches(html), hasLength(1));
      expect('name="description"'.allMatches(html), hasLength(1));
      expect(html, contains('content="index, follow"'));
      expect(html, contains('<h1>About Us</h1>'));
      expect(html, contains('<script src="flutter_bootstrap.js" async>'));
    });

    test('crawlable links to every main page', () {
      final html = renderPage(_template, page('/products'));
      for (final r in primaryRoutes) {
        expect(html, contains('href="${r.path}"'), reason: r.path);
      }
      expect(html, contains('href="/products/base-oil"'));
    });

    test(
      'canonical/og:url only with a production origin, never on noindex',
      () {
        expect(
          renderPage(_template, page('/about')),
          isNot(contains('canonical')),
        );
        final withSite = renderPage(_template, page('/about'), siteUrl: _site);
        expect(
          withSite,
          contains('<link rel="canonical" href="$_site/about">'),
        );
        expect(
          withSite,
          contains('<meta property="og:url" content="$_site/about">'),
        );
        final notFound = renderPage(_template, page('/404'), siteUrl: _site);
        expect(notFound, isNot(contains('canonical')));
        expect(notFound, contains('content="noindex, follow"'));
      },
    );

    test('home page has Organization JSON-LD with verified facts only', () {
      final html = renderPage(_template, page('/'), siteUrl: _site);
      expect(
        html,
        contains(
          '{"@context":"https://schema.org","@type":"Organization",'
          '"name":"Ranjana Group","url":"$_site/"}',
        ),
      );
      expect(html, isNot(contains('telephone')));
      expect(html, isNot(contains('"logo"')));
      expect(renderPage(_template, page('/about')), isNot(contains('ld+json')));
    });

    test('text is HTML-escaped', () {
      final html = renderPage(_template, page('/'));
      expect(html, contains('Terms &amp; Conditions'));
      expect(escapeHtml('<a & "b">'), '&lt;a &amp; &quot;b&quot;&gt;');
    });

    test('refuses to process an already processed file', () {
      final once = renderPage(_template, page('/'));
      expect(() => renderPage(once, page('/about')), throwsStateError);
    });

    test('static block hides once Flutter adds its view', () {
      expect(
        renderPage(_template, page('/')),
        contains('#seo-content:has(~ flutter-view){display:none}'),
      );
    });
  });

  group('robots.txt and sitemap.xml', () {
    test('robots allows crawling; sitemap line only with an origin', () {
      expect(renderRobots(), 'User-agent: *\nAllow: /\n');
      expect(
        renderRobots(siteUrl: _site),
        contains('Sitemap: $_site/sitemap.xml'),
      );
    });

    test('sitemap lists indexable pages only, with absolute URLs', () {
      final xml = renderSitemap(pages, _site);
      expect(xml, startsWith('<?xml version="1.0" encoding="UTF-8"?>'));
      expect(xml, contains('<loc>$_site/</loc>'));
      expect(xml, contains('<loc>$_site/products/base-oil</loc>'));
      expect(xml, isNot(contains('demo-article')));
      expect(xml, isNot(contains('/404')));
      expect(xml, isNot(contains('<loc>$_site/products/:slug</loc>')));
      expect(xml, isNot(contains('lastmod')), reason: 'no invented dates');
    });
  });

  test('hosting config serves the generated files (no SPA catch-all)', () {
    final cfg = File('hosting/firebase/firebase.json').readAsStringSync();
    expect(cfg, contains('"cleanUrls": true'));
    expect(cfg, isNot(contains('"rewrites"')));
  });
}
