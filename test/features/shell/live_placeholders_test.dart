import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ranjana_group/core/constants/app_config.dart';
import 'package:ranjana_group/core/constants/company_info.dart';
import 'package:ranjana_group/core/state/site_links_providers.dart';
import 'package:ranjana_group/core/widgets/social_media_links.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/responsive_harness.dart';
import '../../helpers/scroll_helpers.dart';

/// Production (live site) behaviour with the current configuration: real
/// contact details are clickable links, the WhatsApp button is active,
/// unverified social links are not shown, and the client logos are shown.
void main() {
  final production = [previewBuildProvider.overrideWithValue(false)];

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

  testWidgets('footer shows no social icons while none are verified', (
    tester,
  ) async {
    await pump(tester);
    await scrollToEnd(tester);
    expect(find.text(SocialMediaLinks.pendingNote), findsNothing);
    expect(find.text('Follow us'), findsNothing);
  });

  testWidgets('WhatsApp button is active (real number supplied)', (
    tester,
  ) async {
    await pump(tester);
    expect(find.byKey(const Key('whatsapp-button')), findsOneWidget);
    expect(find.byKey(const Key('whatsapp-placeholder-badge')), findsNothing);
  });

  testWidgets('client logos are shown on the live site', (tester) async {
    await pump(tester);
    await scrollPageTo(tester, find.byKey(const Key('clients-section')));
    expect(find.byKey(const Key('clients-section')), findsOneWidget);
  });

  testWidgets('real email and phone are links, with no DEMO DATA tag', (
    tester,
  ) async {
    await pump(tester, location: '/contact');
    for (final value in [
      CompanyInfo.enquiryEmail!,
      CompanyInfo.businessPhone!,
    ]) {
      expect(CompanyInfo.isDemo(value), isFalse, reason: value);
      final text = find.text(value);
      expect(text, findsWidgets, reason: value);
      expect(
        find.ancestor(of: text.first, matching: find.byType(InkWell)),
        findsWidgets,
        reason: value,
      );
    }
    expect(find.byKey(const Key('contact-demo-tag')), findsNothing);
  });

  test('supplied contact details', () {
    expect(CompanyInfo.enquiryEmail, 'info@rgoipl.com');
    expect(CompanyInfo.businessPhone, '+91 87968 79876');
    expect(CompanyInfo.whatsappNumber, '917897789731');
    expect(CompanyInfo.demoValues, isEmpty);
  });
}
