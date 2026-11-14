import 'dart:io';

import 'package:flutter/material.dart' show Icons;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ranjana_group/app/router/app_routes.dart';
import 'package:ranjana_group/core/constants/site_images.dart';
import 'package:ranjana_group/features/achievements/domain/achievement.dart';
import 'package:ranjana_group/features/achievements/presentation/content/achievements_content.dart';
import 'package:ranjana_group/features/clients/domain/client.dart';
import 'package:ranjana_group/features/clients/presentation/content/clients_content.dart';
import 'package:ranjana_group/features/clients/presentation/providers/clients_provider.dart';
import 'package:ranjana_group/features/home/presentation/content/hero_slides.dart';

void main() {
  group('Major Clients', () {
    test('the five supplied names, all unverified, names only', () {
      expect(ClientsContent.clients.map((c) => c.name), [
        'BPCL',
        'IOCL',
        'HPCL',
        'Jio-bp',
        'Gulf Oil',
      ]);
      for (final c in ClientsContent.clients) {
        expect(c.verified, isFalse, reason: c.name);
        expect(c.logoAsset, isNull, reason: '${c.name}: no logo permission');
        expect(c.description, isNull, reason: c.name);
        expect(c.website, isNull, reason: c.name);
      }
    });

    test(
      'public profiles are neutral: no relationship or endorsement claims',
      () {
        const banned = [
          'ranjana',
          'client',
          'customer',
          'partner',
          'supplier',
          'supplies',
          'trusted',
          'works with',
        ];
        for (final c in ClientsContent.clients) {
          expect(c.legalName, isNotNull, reason: c.name);
          expect(c.profile, isNotNull, reason: c.name);
          final p = c.profile!.toLowerCase();
          for (final word in banned) {
            expect(p, isNot(contains(word)), reason: '${c.name}: "$word"');
          }
        }
      },
    );

    test('production hides every unverified client', () {
      expect(
        ClientVisibility.visible(ClientsContent.clients, preview: false),
        isEmpty,
      );
    });

    test('preview shows all, and requires the warning banner', () {
      final shown = ClientVisibility.visible(
        ClientsContent.clients,
        preview: true,
      );
      expect(shown.length, 5);
      expect(ClientVisibility.needsUnverifiedBanner(shown), isTrue);
      expect(
        ClientVisibility.unverifiedBanner,
        'UNVERIFIED — NOT FOR PUBLICATION',
      );
    });

    test('verified clients are shown in production without banner', () {
      // Test-only sample; not a real client.
      const verified = Client(name: 'Sample Verified Co', verified: true);
      final shown = ClientVisibility.visible([
        verified,
        const Client(name: 'Unverified Co'),
      ], preview: false);
      expect(shown.map((c) => c.name), ['Sample Verified Co']);
      expect(ClientVisibility.needsUnverifiedBanner(shown), isFalse);
    });

    test('logo/description/website never leak for unverified clients', () {
      const premature = Client(
        name: 'X',
        logoAsset: 'logo.png',
        description: 'd',
        website: 'https://example.invalid',
      );
      expect(premature.publicLogo, isNull);
      expect(premature.publicDescription, isNull);
      expect(premature.publicWebsite, isNull);
    });

    test('provider respects preview mode', () {
      final production = ProviderContainer(
        overrides: [clientsPreviewModeProvider.overrideWithValue(false)],
      );
      addTearDown(production.dispose);
      expect(production.read(visibleClientsProvider), isEmpty);

      final preview = ProviderContainer(
        overrides: [clientsPreviewModeProvider.overrideWithValue(true)],
      );
      addTearDown(preview.dispose);
      expect(preview.read(visibleClientsProvider).length, 5);
    });

    test('tests run in debug mode, which counts as a preview build', () {
      expect(ClientVisibility.isPreviewBuild, isTrue);
    });
  });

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
    test('wide variant is used only above the threshold', () {
      const img = SiteImages.refinery;
      expect(img.assetFor(1280), img.asset);
      expect(img.assetFor(1281), img.wideAsset);
      expect(SiteImages.laboratory.assetFor(4000), SiteImages.laboratory.asset);
    });
  });
}
