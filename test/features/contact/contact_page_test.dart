import 'package:flutter/material.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:ranjana_group/core/errors/failure.dart';
import 'package:ranjana_group/core/errors/result.dart';
import 'package:ranjana_group/core/widgets/labeled_field.dart';
import 'package:ranjana_group/features/contact/domain/contact_details.dart';
import 'package:ranjana_group/features/contact/presentation/providers/contact_details_provider.dart';
import 'package:ranjana_group/features/enquiry/domain/enquiry.dart';
import 'package:ranjana_group/features/enquiry/domain/quick_enquiry.dart';
import 'package:ranjana_group/features/enquiry/presentation/enquiry_controller.dart';
import 'package:ranjana_group/features/enquiry/presentation/widgets/enquiry_result_view.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/responsive_harness.dart';

class _FailingRepository implements EnquiryRepository {
  @override
  Future<Result<EnquirySubmission>> submit(Enquiry enquiry) async =>
      const Err(NetworkFailure());

  @override
  Future<Result<EnquirySubmission>> submitQuickEnquiry(QuickEnquiry e) async =>
      const Err(NetworkFailure());
}

class _RecordingRepository implements EnquiryRepository {
  Enquiry? last;

  @override
  Future<Result<EnquirySubmission>> submit(Enquiry enquiry) async {
    last = enquiry;
    return const Ok(EnquirySubmission(delivered: false));
  }

  @override
  Future<Result<EnquirySubmission>> submitQuickEnquiry(QuickEnquiry e) async =>
      const Ok(EnquirySubmission(delivered: false));
}

/// The input under the visible label (labels sit above the fields).
Finder _field(String label) => find.descendant(
  of: find.widgetWithText(LabeledField, label),
  matching: find.byType(TextFormField),
);

EditableText _editable(WidgetTester tester, String label) =>
    tester.widget<EditableText>(
      find.descendant(of: _field(label), matching: find.byType(EditableText)),
    );

Future<GoRouter> _open(
  WidgetTester tester, {
  String location = '/contact',
  Size size = const Size(1280, 3200),
  List<Override> overrides = const [],
}) async {
  setViewport(tester, size);
  final t = buildTestApp(location: location, overrides: overrides);
  await tester.pumpWidget(t.app);
  await tester.pumpAndSettle();
  return t.router;
}

Future<void> _fillValid(WidgetTester tester) async {
  await tester.enterText(_field('Contact person *'), 'Test Buyer');
  await tester.enterText(_field('Company name *'), 'Test Company Ltd');
  await tester.enterText(_field('Business email *'), 'buyer@example.com');
  await tester.enterText(_field('Mobile number *'), '98765 43210');
  await tester.enterText(_field('Required quantity *'), '500');
  await tester.enterText(_field('Delivery location *'), 'Mumbai');
  await tester.tap(
    find.descendant(
      of: find.widgetWithText(LabeledField, 'Unit *'),
      matching: find.byType(DropdownButtonFormField<String>),
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.text('Kilolitres (KL)').last);
  await tester.pumpAndSettle();
  await tester.ensureVisible(find.byKey(const Key('enquiry-consent')));
  await tester.tap(find.byKey(const Key('enquiry-consent')));
  await tester.pump();
}

Future<void> _submit(WidgetTester tester) async {
  // Centre the button (clear of the floating header) before tapping.
  final submit = find.byKey(const Key('enquiry-submit'));
  await tester.ensureVisible(submit);
  await Scrollable.ensureVisible(tester.element(submit), alignment: 0.5);
  await tester.pumpAndSettle();
  await tester.tap(submit);
  await tester.pumpAndSettle();
}

void main() {
  group('enquiry form', () {
    testWidgets('shows the demo-mode banner', (tester) async {
      await _open(tester);
      expect(find.byKey(const Key('enquiry-demo-banner')), findsOneWidget);
      expect(find.textContaining('not sent or stored'), findsOneWidget);
    });

    testWidgets('empty submit shows required errors and focuses the first', (
      tester,
    ) async {
      await _open(tester);
      await _submit(tester);
      expect(find.text('Please enter the contact person.'), findsOneWidget);
      expect(find.text('Please enter your company name.'), findsOneWidget);
      expect(find.text('Please enter your business email.'), findsOneWidget);
      expect(find.text('Please enter your mobile number.'), findsOneWidget);
      expect(find.text('Please enter the required quantity.'), findsOneWidget);
      expect(find.text('Please select a unit.'), findsOneWidget);
      expect(find.text('Please enter the delivery location.'), findsOneWidget);
      expect(
        find.text('Please agree so that we can respond to your enquiry.'),
        findsOneWidget,
      );
      expect(_editable(tester, 'Contact person *').focusNode.hasFocus, isTrue);
      expect(find.text(EnquiryResultView.demoTitle), findsNothing);
    });

    testWidgets('invalid email and mobile get specific messages', (
      tester,
    ) async {
      await _open(tester);
      await _fillValid(tester);
      await tester.enterText(_field('Business email *'), 'not-an-email');
      await tester.enterText(_field('Mobile number *'), '123');
      await _submit(tester);
      expect(find.textContaining('valid email address'), findsOneWidget);
      expect(find.textContaining('valid mobile number'), findsOneWidget);
      expect(_editable(tester, 'Business email *').focusNode.hasFocus, isTrue);
    });

    testWidgets('mobile field only accepts digits and separators', (
      tester,
    ) async {
      await _open(tester);
      await tester.enterText(_field('Mobile number *'), 'abc98-76');
      expect(_editable(tester, 'Mobile number *').controller.text, '98-76');
    });

    testWidgets('valid submit shows explicit NOT-sent result and summary', (
      tester,
    ) async {
      final repo = _RecordingRepository();
      await _open(
        tester,
        overrides: [enquiryRepositoryProvider.overrideWithValue(repo)],
      );
      await _fillValid(tester);
      await _submit(tester);

      expect(find.text(EnquiryResultView.demoTitle), findsOneWidget);
      expect(find.textContaining('were NOT sent'), findsOneWidget);
      expect(
        find.textContaining('+91 98765 43210', findRichText: true),
        findsOneWidget,
      );
      expect(repo.last!.quantity, 500);
      expect(repo.last!.unit, 'Kilolitres (KL)');
      expect(repo.last!.country.iso2, 'IN');
      expect(repo.last!.productSlug, isNull);
    });

    testWidgets('start a new enquiry resets the form', (tester) async {
      await _open(tester);
      await _fillValid(tester);
      await _submit(tester);
      await tester.tap(find.text('Start a new enquiry'));
      await tester.pumpAndSettle();
      expect(find.text(EnquiryResultView.demoTitle), findsNothing);
      expect(_editable(tester, 'Contact person *').controller.text, isEmpty);
    });

    testWidgets('product from URL is pre-selected and submitted', (
      tester,
    ) async {
      final repo = _RecordingRepository();
      await _open(
        tester,
        location: '/contact?product=lubricants',
        overrides: [enquiryRepositoryProvider.overrideWithValue(repo)],
      );
      expect(
        find.descendant(
          of: find.byType(DropdownButtonFormField<String>).first,
          matching: find.text('Lubricant Oil'),
        ),
        findsOneWidget,
      );
      // Grades not yet supplied: no grade hint is invented.
      expect(find.textContaining('Available:'), findsNothing);
      await _fillValid(tester);
      await _submit(tester);
      expect(repo.last!.productSlug, 'lubricants');
      expect(repo.last!.productName, 'Lubricant Oil');
    });

    testWidgets('unknown product in URL is ignored safely', (tester) async {
      await _open(tester, location: '/contact?product=not-real');
      expect(tester.takeException(), isNull);
      expect(find.text('Product interested in'), findsOneWidget);
    });

    testWidgets('country selection sets the dialling code', (tester) async {
      final repo = _RecordingRepository();
      await _open(
        tester,
        overrides: [enquiryRepositoryProvider.overrideWithValue(repo)],
      );
      final countryField = find.descendant(
        of: find.byKey(const Key('enquiry-country')),
        matching: find.byType(TextField),
      );
      await tester.tap(countryField);
      await tester.pumpAndSettle();
      await tester.enterText(countryField, 'Germany');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Germany').last);
      await tester.pumpAndSettle();

      await _fillValid(tester);
      await _submit(tester);
      expect(repo.last!.country.dialCode, '+49');
      expect(repo.last!.internationalMobile, '+49 98765 43210');
    });

    testWidgets('submission failure shows an error and keeps the input', (
      tester,
    ) async {
      await _open(
        tester,
        overrides: [
          enquiryRepositoryProvider.overrideWithValue(_FailingRepository()),
        ],
      );
      await _fillValid(tester);
      await _submit(tester);
      expect(find.textContaining('internet connection'), findsOneWidget);
      expect(
        _editable(tester, 'Contact person *').controller.text,
        'Test Buyer',
      );
    });

    testWidgets('narrow phone at 2x text: fill, submit, result — no overflow', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2.0;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await _open(tester, size: const Size(320, 6000));
      expect(tester.takeException(), isNull);
      await _fillValid(tester);
      await _submit(tester);
      expect(find.text(EnquiryResultView.demoTitle), findsOneWidget);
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
