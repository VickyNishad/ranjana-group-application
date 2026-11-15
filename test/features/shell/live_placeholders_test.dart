import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ranjana_group/core/constants/app_config.dart';
import 'package:ranjana_group/core/constants/company_info.dart';
import 'package:ranjana_group/core/constants/social_links.dart';
import 'package:ranjana_group/core/state/site_links_providers.dart';
import 'package:ranjana_group/core/widgets/social_media_links.dart';
import 'package:ranjana_group/features/clients/presentation/providers/clients_provider.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/responsive_harness.dart';

/// Production (live site) behaviour with the current configuration:
/// pending social icons and the WhatsApp button are visible but not
/// clickable; dummy contact values are tagged DEMO DATA and never linked;
/// unverified clients stay hidden.
void main() {
  final production = [
    previewBuildProvider.overrideWithValue(false),
    clientsPreviewModeProvider.overrideWithValue(false),
  ];

  Future<void> pump(WidgetTester tester, {String location = '/'}) async {
    setViewport(tester, const Size(1280, 900));
    await tester.pumpWidget(
      buildTestApp(location: location, overrides: production).app,
    );
    await tester.pumpAndSettle();
  }

  test('pending links are switched on for the live site', () {
    expect(AppConfig.showPendingLinksInProduction, isTrue);
  });

  testWidgets('footer shows the social icons, greyed and not clickable', (
    tester,
  ) async {
    await pump(tester);
    await scrollToEnd(tester);
    for (final p in SocialPlatform.values) {
      expect(
        find.byKey(Key('social-${p.name}')),
        findsWidgets,
        reason: p.label,
      );
    }
    expect(find.text(SocialMediaLinks.pendingNote), findsWidgets);
    final buttons = tester.widgetList<IconButton>(
      find.descendant(
        of: find.byType(SocialMediaLinks),
        matching: find.byType(IconButton),
      ),
    );
    expect(buttons, isNotEmpty);
    expect(buttons.every((b) => b.onPressed == null), isTrue);
  });

  testWidgets('WhatsApp button is visible but disabled (no number yet)', (
    tester,
  ) async {
    await pump(tester);
    expect(find.byKey(const Key('whatsapp-button')), findsOneWidget);
    expect(find.byKey(const Key('whatsapp-placeholder-badge')), findsOneWidget);
  });

  testWidgets('unverified clients stay hidden on the live site', (
    tester,
  ) async {
    await pump(tester);
    expect(find.byKey(const Key('clients-section')), findsNothing);
  });

  testWidgets('dummy email and phone are tagged DEMO DATA and not links', (
    tester,
  ) async {
    await pump(tester, location: '/contact');
    for (final value in [
      CompanyInfo.enquiryEmail!,
      CompanyInfo.businessPhone!,
    ]) {
      expect(CompanyInfo.isDemo(value), isTrue, reason: value);
      final text = find.text(value);
      expect(text, findsWidgets, reason: value);
      // Not wrapped in a tappable link.
      expect(
        find.ancestor(of: text.first, matching: find.byType(InkWell)),
        findsNothing,
        reason: value,
      );
    }
    expect(find.byKey(const Key('contact-demo-tag')), findsWidgets);
  });

  test('dummy values cannot reach a real person or inbox', () {
    // example.com is reserved (RFC 2606); Indian mobiles start with 6-9.
    expect(CompanyInfo.enquiryEmail, endsWith('@example.com'));
    final digits = CompanyInfo.businessPhone!.replaceAll(RegExp(r'\D'), '');
    expect(digits.startsWith('91'), isTrue);
    expect(int.parse(digits[2]), lessThan(6));
  });
}
