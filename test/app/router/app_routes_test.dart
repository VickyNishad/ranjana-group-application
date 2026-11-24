import 'package:flutter_test/flutter_test.dart';
import 'package:ranjana_group/app/router/app_routes.dart';

void main() {
  test('all 13 sitemap pages plus 3 detail routes are registered', () {
    // Includes Partner With Us and Career.
    expect(AppRoutes.all.length, 16);
    expect(
      AppRoutes.all,
      containsAll([AppRoutes.partner, AppRoutes.career, AppRoutes.careerJob]),
    );
    expect(AppRoutes.all.where((r) => r.isDynamic).length, 3);
  });

  test('paths are unique, absolute, lowercase and slug-style', () {
    final paths = AppRoutes.all.map((r) => r.path).toList();
    expect(paths.toSet().length, paths.length);
    for (final p in paths) {
      expect(p, startsWith('/'));
      expect(p, matches(RegExp(r'^/([a-z0-9-]+(/:?[a-z]+)?)?$')), reason: p);
    }
  });

  test('every route has a title and a description of 50–160 chars', () {
    for (final r in AppRoutes.all) {
      expect(r.title.trim(), isNotEmpty, reason: r.path);
      expect(r.label.trim(), isNotEmpty, reason: r.path);
      expect(r.description.length, inInclusiveRange(50, 160), reason: r.path);
    }
  });

  test('dynamic routes are excluded from static sitemap entries', () {
    for (final r in AppRoutes.all.where((r) => r.isDynamic)) {
      expect(r.indexable, isFalse, reason: r.path);
    }
  });

  test('path builders produce SEO-friendly URLs', () {
    expect(AppRoutes.productPath('sample-oil'), '/products/sample-oil');
    expect(AppRoutes.newsArticlePath('launch'), '/news/launch');
  });
}
