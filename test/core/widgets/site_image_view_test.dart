import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ranjana_group/core/constants/site_images.dart';
import 'package:ranjana_group/core/widgets/image_placeholder.dart';
import 'package:ranjana_group/core/widgets/site_image_view.dart';

Widget _host(Widget child) => MaterialApp(
  home: Scaffold(body: SizedBox(width: 400, child: child)),
);

void main() {
  group('SiteImages registry', () {
    final credits = File('assets/images/sample/CREDITS.md').readAsStringSync();

    for (final image in SiteImages.all) {
      test('${image.asset} exists, has alt text and a credit entry', () {
        expect(File(image.asset).existsSync(), isTrue);
        expect(image.alt.trim(), isNotEmpty);
        if (image.isSample) {
          expect(
            image.alt.toLowerCase(),
            isNot(contains('ranjana')),
            reason: 'stock photos must not be described as company facilities',
          );
          expect(credits, contains(image.asset.split('/').last));
        }
      });
    }

    test('every sample image file is registered (no orphans)', () {
      final files = Directory('assets/images/sample')
          .listSync()
          .whereType<File>()
          .map((f) => f.uri.pathSegments.last)
          .where((n) => n.endsWith('.webp'));
      final registered = SiteImages.all
          .expand((i) => i.files)
          .where((path) => path.contains('/sample/'))
          .map((path) => path.split('/').last);
      expect(files.toSet(), registered.toSet());
    });
  });

  group('SiteImageView', () {
    testWidgets('sample photo shows the SAMPLE IMAGE tag', (tester) async {
      await tester.pumpWidget(
        _host(
          const SiteImageView(semanticLabel: 'x', image: SiteImages.laboratory),
        ),
      );
      expect(find.text(SiteImageView.sampleTag), findsOneWidget);
      expect(find.byType(Image), findsOneWidget);
    });

    testWidgets('real (non-sample) photo has no tag', (tester) async {
      await tester.pumpWidget(
        _host(
          SiteImageView(
            semanticLabel: 'x',
            image: SiteImage(
              SiteImages.laboratory.asset,
              alt: 'Real photo',
              isSample: false,
            ),
          ),
        ),
      );
      expect(find.text(SiteImageView.sampleTag), findsNothing);
    });

    testWidgets('no image falls back to the branded placeholder', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(const SiteImageView(semanticLabel: 'Intended photo')),
      );
      expect(find.byType(ImagePlaceholder), findsOneWidget);
    });

    testWidgets('missing asset falls back to the placeholder', (tester) async {
      await tester.pumpWidget(
        _host(
          const SiteImageView(
            semanticLabel: 'x',
            image: SiteImage('assets/images/does-not-exist.jpg', alt: 'x'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(ImagePlaceholder), findsOneWidget);
    });
  });
}
