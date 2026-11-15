// Generates static, crawlable HTML per route into a Flutter web build.
//
//   dart run tool/seo/generate_static_pages.dart <build-dir> [--site-url=https://…]
//
// Run right after `flutter build web` (hosting/firebase/build.ps1 does both).
import 'dart:io';

import 'static_pages.dart';

Future<void> main(List<String> args) async {
  if (args.isEmpty) {
    stderr.writeln(
      'usage: generate_static_pages.dart <build-dir> [--site-url=https://…]',
    );
    exit(64);
  }
  final dir = Directory(args.first);
  String? siteUrl;
  for (final a in args.skip(1)) {
    if (a.startsWith('--site-url=')) {
      final v = a.substring('--site-url='.length).trim();
      if (v.isNotEmpty) {
        final uri = Uri.tryParse(v);
        if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) {
          stderr.writeln('--site-url must be an https origin, got "$v"');
          exit(64);
        }
        siteUrl = v.endsWith('/') ? v.substring(0, v.length - 1) : v;
      }
    }
  }

  final template = File('${dir.path}/index.html').readAsStringSync();
  final pages = await buildStaticPages();
  for (final page in pages) {
    final file = File('${dir.path}/${page.fileName}');
    file.parent.createSync(recursive: true);
    file.writeAsStringSync(renderPage(template, page, siteUrl: siteUrl));
    stdout.writeln(
      '  ${page.fileName.padRight(44)} ${page.noIndex ? 'noindex' : 'index'}',
    );
  }

  File(
    '${dir.path}/robots.txt',
  ).writeAsStringSync(renderRobots(siteUrl: siteUrl));
  final sitemap = File('${dir.path}/sitemap.xml');
  if (siteUrl != null) {
    sitemap.writeAsStringSync(renderSitemap(pages, siteUrl));
    stdout.writeln('  sitemap.xml');
  } else if (sitemap.existsSync()) {
    sitemap.deleteSync();
  }
  stdout.writeln(
    'Generated ${pages.length} pages'
    '${siteUrl == null ? ' (no SITE_URL: no canonical URLs, no sitemap.xml)' : ''}.',
  );
}
