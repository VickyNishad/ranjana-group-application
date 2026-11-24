import 'package:flutter/material.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:ranjana_group/features/contact/domain/contact_details.dart';
import 'package:ranjana_group/features/contact/presentation/providers/contact_details_provider.dart';
import 'package:ranjana_group/features/enquiry/domain/enquiry_request.dart';
import 'package:ranjana_group/features/enquiry/presentation/widgets/unified_enquiry_form.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/responsive_harness.dart';

Future<void> _open(
  WidgetTester tester, {
  String location = '/contact',
  Size size = const Size(1280, 3200),
  List<Override> overrides = const [],
}) async {
  setViewport(tester, size);
  await tester.pumpWidget(
    buildTestApp(location: location, overrides: overrides).app,
  );
  await tester.pumpAndSettle();
}

RequestType _type(WidgetTester tester) => tester
    .widget<SegmentedButton<RequestType>>(find.byKey(const Key('enquiry-type')))
    .selected
    .single;

ProductInterest? _product(WidgetTester tester) => tester
    .widget<DropdownButtonFormField<ProductInterest>>(
      find.byKey(const Key('enquiry-product')),
    )
    .initialValue;

void main() {
  group('unified enquiry form on the Contact page', () {
    testWidgets('shows the form with Request a Quote selected by default', (
      tester,
    ) async {
      await _open(tester);
      expect(
        find.descendant(
          of: find.byType(UnifiedEnquiryForm),
          matching: find.text(UnifiedEnquiryForm.heading),
        ),
        findsOneWidget,
      );
      expect(_type(tester), RequestType.quote);
      expect(_product(tester), isNull);
      expect(find.byKey(const Key('enquiry-quantity')), findsOneWidget);
    });

    testWidgets('product and type from the URL are preselected', (
      tester,
    ) async {
      await _open(tester, location: '/contact?product=lubricants&type=general');
      expect(_type(tester), RequestType.general);
      expect(_product(tester), ProductInterest.lubricants);
      expect(find.byKey(const Key('enquiry-quantity')), findsNothing);
    });

    testWidgets('unknown product in the URL is ignored safely', (tester) async {
      await _open(tester, location: '/contact?product=no-such-product');
      expect(_product(tester), isNull);
      expect(tester.takeException(), isNull);
    });
  });

  group('contact channels and map', () {
    testWidgets('supplied details by default: links and a map button', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await _open(tester);
      expect(find.byKey(const Key('contact-Email')), findsWidgets);
      expect(
        find.bySemanticsLabel('Send an email: info@rgoipl.com'),
        findsWidgets,
      );
      // Unsupplied details (office hours) are hidden, not placeholders.
      expect(find.text('Office hours'), findsNothing);
      expect(find.byKey(const Key('open-in-maps')), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('real values render as links and enable the map button', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await _open(
        tester,
        overrides: [
          contactDetailsProvider.overrideWithValue(
            // Test-only values, not real contact details.
            const ContactDetails(
              email: 'test@example.invalid',
              phone: '+91 00000 00000',
              address: 'Test Address',
            ),
          ),
        ],
      );
      expect(find.text('test@example.invalid'), findsWidgets);
      expect(
        find.bySemanticsLabel('Send an email: test@example.invalid'),
        findsWidgets,
      );
      expect(find.byKey(const Key('open-in-maps')), findsOneWidget);
      semantics.dispose();
    });
  });
}
