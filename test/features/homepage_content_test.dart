import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ranjana_group/app/router/app_routes.dart';
import 'package:ranjana_group/core/constants/site_images.dart';
import 'package:ranjana_group/features/achievements/presentation/content/award_content.dart';
import 'package:ranjana_group/features/home/presentation/content/hero_slides.dart';

void main() {
  group('Award', () {
    test('National Award 2022 details, as supplied', () {
      expect(AwardContent.awardName, contains('2022'));
      expect(AwardContent.description, contains('Droupadi Murmu'));
      expect(AwardContent.facts.map((f) => f.label), [
        'Awarded to',
        'Organisation',
        'Presented by',
        'Issued by',
        'Date',
      ]);
    });

    test('ceremony, certificate and gallery images exist on disk', () {
      for (final path in [
        AwardContent.ceremonyImage,
        AwardContent.certificateImage,
        ...AwardContent.gallery,
      ]) {
        expect(File(path).existsSync(), isTrue, reason: path);
      }
      expect(AwardContent.gallery, hasLength(9));
    });
  });

  group('Hero slides', () {
    test('the three supplied banner images, image-only', () {
      expect(HeroSlides.slides.map((s) => s.image), [
        SiteImages.carouselBanner1,
        SiteImages.carouselBanner2,
        SiteImages.carouselBanner3,
      ]);
      for (final s in HeroSlides.slides) {
        expect(s.imageOnly, isTrue, reason: s.headline);
        expect(s.canvasSize, isNotNull, reason: s.headline);
      }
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

    test('slide images exist on disk', () {
      for (final s in HeroSlides.slides) {
        expect(File(s.image.asset).existsSync(), isTrue, reason: s.image.asset);
      }
    });
  });

  group('SiteImage variants', () {
    test('wide / ultra-wide variants are used only above their thresholds', () {
      const img = SiteImages.usedOilDrums;
      expect(img.assetFor(1280), img.asset);
      expect(img.assetFor(1281), img.wideAsset);
      expect(img.assetFor(1920), img.wideAsset);
      expect(img.assetFor(1921), img.ultraWideAsset);
      expect(SiteImages.laboratory.assetFor(4000), SiteImages.laboratory.asset);
    });

    test('every registered image file exists on disk', () {
      for (final img in SiteImages.all) {
        for (final f in img.files) {
          expect(File(f).existsSync(), isTrue, reason: f);
        }
      }
    });
  });
}
