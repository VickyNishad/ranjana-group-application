import 'dart:io';

import 'package:flutter/material.dart' show Icons;

import 'package:flutter_test/flutter_test.dart';
import 'package:ranjana_group/app/router/app_routes.dart';
import 'package:ranjana_group/core/constants/site_images.dart';
import 'package:ranjana_group/features/achievements/domain/achievement.dart';
import 'package:ranjana_group/features/achievements/presentation/content/achievements_content.dart';
import 'package:ranjana_group/features/home/presentation/content/hero_slides.dart';

void main() {
  group('Achievements', () {
    test('the five agreed items, in order', () {
      expect(AchievementsContent.items.map((a) => a.label), [
        'Years of Experience',
        'Product Categories',
        'Clients Served',
        'Production Capacity',
        'Quality Certifications',
      ]);
    });

    test(
      'only Product Categories has a value (3); the rest are placeholders',
      () {
        for (final a in AchievementsContent.items) {
          if (a.label == 'Product Categories') {
            expect(a.value, 3);
            expect(a.formatValue(), '3');
          } else {
            expect(a.isPlaceholder, isTrue, reason: a.label);
            expect(a.formatValue(), '—', reason: a.label);
          }
        }
      },
    );

    test('labels never call the categories "products"', () {
      final label = AchievementsContent.items[1].label.toLowerCase();
      expect(label, contains('categories'));
    });

    test('formatting supports suffixes and decimals', () {
      const a = Achievement(
        icon: Icons.star_outline,
        label: 'x',
        value: 25,
        suffix: '+',
      );
      expect(a.formatValue(), '25+');
      expect(a.formatValue(12.5), '12.5+');
    });
  });

  group('Hero slides', () {
    test('three slides; slide 1 uses the brief headline', () {
      expect(HeroSlides.slides.length, 3);
      expect(
        HeroSlides.slides.first.headline,
        'Transforming Used Oil Into Refined Value.',
      );
    });

    test('every action goes to an existing route', () {
      final known = {for (final r in AppRoutes.all) r.path};
      for (final s in HeroSlides.slides) {
        for (final a in [s.primary, ?s.secondary]) {
          expect(known, contains(a.path), reason: a.label);
          expect(HeroSlides.actionPaths, contains(a.path));
        }
      }
    });

    test('slide images are registered with a wide variant on disk', () {
      for (final s in HeroSlides.slides) {
        expect(SiteImages.all, contains(s.image));
        expect(s.image.wideAsset, isNotNull, reason: s.image.asset);
        expect(File(s.image.wideAsset!).existsSync(), isTrue);
        expect(s.image.ultraWideAsset, isNotNull, reason: s.image.asset);
        expect(File(s.image.ultraWideAsset!).existsSync(), isTrue);
      }
    });

    test('copy contains no figures or certifications', () {
      for (final s in HeroSlides.slides) {
        final text = '${s.headline} ${s.body}'.toLowerCase();
        expect(text, isNot(matches(RegExp(r'\d'))), reason: s.headline);
        for (final word in ['iso', 'certified', 'leading', 'largest', '#1']) {
          expect(text, isNot(contains(word)), reason: '${s.headline}: $word');
        }
      }
    });
  });

  group('SiteImage variants', () {
    test('wide / ultra-wide variants are used only above their thresholds', () {
      const img = SiteImages.refinery;
      expect(img.assetFor(1280), img.asset);
      expect(img.assetFor(1281), img.wideAsset);
      expect(img.assetFor(1920), img.wideAsset);
      expect(img.assetFor(1921), img.ultraWideAsset);
      expect(SiteImages.laboratory.assetFor(4000), SiteImages.laboratory.asset);
    });
  });
}
