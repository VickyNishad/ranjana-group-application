import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ranjana_group/core/seo/seo_page.dart';
import 'package:ranjana_group/features/news/presentation/widgets/news_card.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/responsive_harness.dart';
import '../../helpers/scroll_helpers.dart';

void main() {
  testWidgets('listing shows demo articles newest first', (tester) async {
    setViewport(tester, const Size(1280, 2400));
    await tester.pumpWidget(buildTestApp(location: '/news').app);
    await tester.pumpAndSettle();

    final cards = tester.widgetList<NewsCard>(find.byType(NewsCard)).toList();
    expect(cards.length, 3);
    final dates = cards.map((c) => c.article.publishedOn).toList();
    expect(dates, [...dates]..sort((a, b) => b.compareTo(a)));
    expect(find.text('DEMO DATA'), findsWidgets);
    expect(find.text('1 October 2026'), findsOneWidget);
  });

  testWidgets('card opens the article URL', (tester) async {
    setViewport(tester, const Size(1280, 2400));
    final t = buildTestApp(location: '/news');
    await tester.pumpWidget(t.app);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Demo Article: Sample Industry Insight'));
    await tester.pumpAndSettle();
    expect(currentPath(t.router), '/news/demo-article-industry-insight');
  });

  testWidgets('article page: meta, body, more articles, back link', (
    tester,
  ) async {
    setViewport(tester, const Size(1280, 900));
    final t = buildTestApp(location: '/news/demo-article-company-update');
    await tester.pumpWidget(t.app);
    await tester.pumpAndSettle();

    final seo = tester.widget<SeoPage>(find.byType(SeoPage).last);
    expect(seo.meta.documentTitle, startsWith('Demo Article: Sample Company'));
    // Demo articles are deliberately kept out of search engines.
    expect(seo.meta.noIndex, isTrue);

    await scrollPageTo(tester, find.text('More news & insights'));
    final related = tester
        .widgetList<NewsCard>(find.byType(NewsCard))
        .map((c) => c.article.slug);
    expect(related, isNot(contains('demo-article-company-update')));

    await scrollPageTo(tester, find.text('All News & Insights'));
    await tester.tap(find.text('All News & Insights'));
    await tester.pumpAndSettle();
    expect(currentPath(t.router), '/news');
  });

  testWidgets('unknown article shows not-found, marked noindex', (
    tester,
  ) async {
    setViewport(tester, const Size(1280, 900));
    await tester.pumpWidget(buildTestApp(location: '/news/nope').app);
    await tester.pumpAndSettle();
    expect(find.text('Article not found'), findsOneWidget);
    expect(
      tester.widget<SeoPage>(find.byType(SeoPage).last).meta.noIndex,
      true,
    );
  });
}
