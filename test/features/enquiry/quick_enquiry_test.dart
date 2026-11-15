import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:ranjana_group/app/theme/app_theme.dart';
import 'package:ranjana_group/core/errors/failure.dart';
import 'package:ranjana_group/core/errors/result.dart';
import 'package:ranjana_group/core/responsive/responsive.dart';
import 'package:ranjana_group/core/state/provider_retry.dart';
import 'package:ranjana_group/core/widgets/labeled_field.dart';
import 'package:ranjana_group/features/enquiry/data/mock_enquiry_repository.dart';
import 'package:ranjana_group/features/enquiry/domain/enquiry.dart';
import 'package:ranjana_group/features/enquiry/domain/enquiry_validators.dart';
import 'package:ranjana_group/features/enquiry/domain/quick_enquiry.dart';
import 'package:ranjana_group/features/enquiry/presentation/enquiry_controller.dart';
import 'package:ranjana_group/features/enquiry/presentation/quick_enquiry_controller.dart';
import 'package:ranjana_group/features/enquiry/presentation/widgets/quick_enquiry_form.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/responsive_harness.dart';
import '../../helpers/scroll_helpers.dart';

/// Controllable repository: records calls, can fail, can hold a submission
/// pending until [release] is called.
class _FakeRepo implements EnquiryRepository {
  bool fail = false;
  bool hold = false;
  int quickCalls = 0;
  QuickEnquiry? last;
  Completer<void>? _gate;

  void release() => _gate?.complete();

  @override
  Future<Result<EnquirySubmission>> submit(Enquiry enquiry) async =>
      const Ok(EnquirySubmission(delivered: false));

  @override
  Future<Result<EnquirySubmission>> submitQuickEnquiry(QuickEnquiry e) async {
    quickCalls++;
    last = e;
    if (hold) {
      _gate = Completer<void>();
      await _gate!.future;
    }
    return fail
        ? const Err(NetworkFailure())
        : const Ok(EnquirySubmission(delivered: false));
  }
}

const _sample = QuickEnquiry(
  name: 'Test Buyer',
  contact: '+91 98765 43210',
  email: 'buyer@example.com',
  message: 'Please share details.',
);

/// The input under the visible label (labels sit above the fields).
Finder _field(String label) => find.descendant(
  of: find.widgetWithText(LabeledField, label),
  matching: find.byType(TextFormField),
);

EditableText _editable(WidgetTester tester, String label) =>
    tester.widget<EditableText>(
      find.descendant(of: _field(label), matching: find.byType(EditableText)),
    );

Future<GoRouter> _pumpForm(
  WidgetTester tester,
  _FakeRepo repo, {
  Size size = const Size(1280, 1400),
  double textScale = 1,
}) async {
  setViewport(tester, size);
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => const Scaffold(
          body: SingleChildScrollView(
            padding: EdgeInsets.all(16),
            child: QuickEnquiryForm(),
          ),
        ),
      ),
      GoRoute(
        path: '/privacy-policy',
        builder: (_, _) => const Text('PRIVACY'),
      ),
    ],
  );
  await tester.pumpWidget(
    ProviderScope(
      retry: noAutomaticRetry,
      overrides: [enquiryRepositoryProvider.overrideWithValue(repo)],
      child: MaterialApp.router(
        theme: AppTheme.forBreakpoint(Breakpoint.fromWidth(size.width)),
        routerConfig: router,
      ),
    ),
  );
  await tester.pumpAndSettle();
  return router;
}

Future<void> _fill(WidgetTester tester) async {
  await tester.enterText(_field('Name'), _sample.name);
  await tester.enterText(_field('Contact number'), _sample.contact);
  await tester.enterText(_field('Email'), _sample.email);
  await tester.enterText(_field('Message'), _sample.message);
}

Future<void> _tapSubmit(WidgetTester tester) async {
  await tester.ensureVisible(find.byKey(const Key('quick-enquiry-submit')));
  await tester.tap(find.byKey(const Key('quick-enquiry-submit')));
}

void main() {
  group('contact number validation', () {
    test('accepts international and national formats', () {
      for (final v in [
        '+91 98765 43210',
        '+971-4-123-4567',
        '(022) 1234 5678',
        '9876543210',
        '+1 (415) 555-0100',
      ]) {
        expect(EnquiryValidators.contactNumber(v), isNull, reason: v);
      }
    });

    test('rejects empty, letters, misplaced + and wrong lengths', () {
      for (final v in [
        '',
        '   ',
        'call me',
        '98765abc',
        '91+98765',
        '123456',
        '1234567890123456',
      ]) {
        expect(EnquiryValidators.contactNumber(v), isNotNull, reason: v);
      }
    });
  });

  group('controller', () {
    test('ignores duplicate submissions while one is in flight', () async {
      final repo = _FakeRepo()..hold = true;
      final container = ProviderContainer(
        retry: noAutomaticRetry,
        overrides: [enquiryRepositoryProvider.overrideWithValue(repo)],
      );
      addTearDown(container.dispose);
      final sub = container.listen(quickEnquiryControllerProvider, (_, _) {});
      addTearDown(sub.close);
      final controller = container.read(
        quickEnquiryControllerProvider.notifier,
      );

      final first = controller.submit(_sample);
      await Future<void>.delayed(Duration.zero);
      unawaited(controller.submit(_sample)); // duplicate
      expect(repo.quickCalls, 1);
      expect(sub.read(), isA<QuickEnquirySubmitting>());

      repo.release();
      await first;
      expect(sub.read(), isA<QuickEnquirySent>());
    });

    test('failure keeps the enquiry; retry resends the same content', () async {
      final repo = _FakeRepo()..fail = true;
      final container = ProviderContainer(
        retry: noAutomaticRetry,
        overrides: [enquiryRepositoryProvider.overrideWithValue(repo)],
      );
      addTearDown(container.dispose);
      final sub = container.listen(quickEnquiryControllerProvider, (_, _) {});
      addTearDown(sub.close);
      final controller = container.read(
        quickEnquiryControllerProvider.notifier,
      );

      await controller.submit(_sample);
      final failed = sub.read() as QuickEnquiryFailed;
      expect(failed.enquiry.email, _sample.email);
      expect(failed.failure, isA<NetworkFailure>());

      repo.fail = false;
      await controller.retry();
      expect(sub.read(), isA<QuickEnquirySent>());
      expect(repo.quickCalls, 2);
      expect(repo.last!.message, _sample.message);
    });

    test('the demo mock never claims delivery', () async {
      final result = await const MockEnquiryRepository().submitQuickEnquiry(
        _sample,
      );
      expect((result as Ok<EnquirySubmission>).value.delivered, isFalse);
    });
  });

  group('form', () {
    testWidgets('empty submit: four specific errors, focus on Name', (
      tester,
    ) async {
      final repo = _FakeRepo();
      await _pumpForm(tester, repo);
      await _tapSubmit(tester);
      await tester.pumpAndSettle();
      expect(find.text('Please enter your name.'), findsOneWidget);
      expect(find.text('Please enter a contact number.'), findsOneWidget);
      expect(find.text('Please enter your business email.'), findsOneWidget);
      expect(find.text('Please enter a message.'), findsOneWidget);
      expect(_editable(tester, 'Name').focusNode.hasFocus, isTrue);
      expect(repo.quickCalls, 0);
    });

    testWidgets('invalid email and phone get helpful messages', (tester) async {
      await _pumpForm(tester, _FakeRepo());
      await _fill(tester);
      await tester.enterText(_field('Email'), 'not-an-email');
      await tester.enterText(_field('Contact number'), '12345');
      await _tapSubmit(tester);
      await tester.pumpAndSettle();
      expect(find.textContaining('valid email address'), findsOneWidget);
      expect(find.textContaining('7–15 digits'), findsOneWidget);
      expect(_editable(tester, 'Contact number').focusNode.hasFocus, isTrue);
    });

    testWidgets('contact field filters out letters', (tester) async {
      await _pumpForm(tester, _FakeRepo());
      await tester.enterText(_field('Contact number'), '+91 abc 98765');
      expect(_editable(tester, 'Contact number').controller.text, '+91  98765');
    });

    testWidgets('valid submit shows the explicit NOT-sent result; reset', (
      tester,
    ) async {
      final repo = _FakeRepo();
      await _pumpForm(tester, repo);
      await _fill(tester);
      await _tapSubmit(tester);
      await tester.pumpAndSettle();
      expect(find.text(QuickEnquiryForm.demoSentTitle), findsOneWidget);
      expect(find.textContaining('has NOT been stored'), findsOneWidget);
      expect(repo.last!.contact, '+91 98765 43210');

      await tester.tap(find.text('Send another message'));
      await tester.pumpAndSettle();
      expect(find.text(QuickEnquiryForm.demoSentTitle), findsNothing);
      expect(_editable(tester, 'Name').controller.text, isEmpty);
    });

    testWidgets('loading state: spinner, disabled button, no duplicates', (
      tester,
    ) async {
      final repo = _FakeRepo()..hold = true;
      await _pumpForm(tester, repo);
      await _fill(tester);
      await _tapSubmit(tester);
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      final button = tester.widget<FilledButton>(
        find.byKey(const Key('quick-enquiry-submit')),
      );
      expect(button.onPressed, isNull);
      await tester.tap(find.byKey(const Key('quick-enquiry-submit')));
      await tester.pump();
      expect(repo.quickCalls, 1);

      repo.release();
      await tester.pumpAndSettle();
      expect(find.text(QuickEnquiryForm.demoSentTitle), findsOneWidget);
    });

    testWidgets('failure shows an error with retry; input is kept', (
      tester,
    ) async {
      final repo = _FakeRepo()..fail = true;
      await _pumpForm(tester, repo);
      await _fill(tester);
      await _tapSubmit(tester);
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('quick-enquiry-error')), findsOneWidget);
      expect(find.textContaining('internet connection'), findsOneWidget);
      expect(_editable(tester, 'Email').controller.text, _sample.email);

      repo.fail = false;
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      expect(find.text(QuickEnquiryForm.demoSentTitle), findsOneWidget);
      expect(repo.quickCalls, 2);
    });

    testWidgets('keyboard "next" moves through the fields in order', (
      tester,
    ) async {
      await _pumpForm(tester, _FakeRepo());
      await tester.tap(_field('Name'));
      await tester.pump();
      for (final next in ['Contact number', 'Email', 'Message']) {
        await tester.testTextInput.receiveAction(TextInputAction.next);
        await tester.pump();
        expect(
          _editable(tester, next).focusNode.hasFocus,
          isTrue,
          reason: next,
        );
      }
    });

    testWidgets('privacy notice links to the Privacy Policy', (tester) async {
      final router = await _pumpForm(tester, _FakeRepo());
      await tester.tap(find.text('Privacy Policy'));
      await tester.pumpAndSettle();
      expect(
        router.routerDelegate.currentConfiguration.uri.path,
        '/privacy-policy',
      );
    });

    testWidgets('320 px at 2x text: form and result without overflow', (
      tester,
    ) async {
      await _pumpForm(
        tester,
        _FakeRepo(),
        size: const Size(320, 3000),
        textScale: 2,
      );
      expect(tester.takeException(), isNull);
      await _fill(tester);
      await _tapSubmit(tester);
      await tester.pumpAndSettle();
      expect(find.text(QuickEnquiryForm.demoSentTitle), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('homepage includes the enquiry section', (tester) async {
    setViewport(tester, const Size(1280, 900));
    await tester.pumpWidget(buildTestApp().app);
    await tester.pumpAndSettle();
    await scrollPageTo(tester, find.byKey(const Key('home-enquiry-section')));
    expect(find.byType(QuickEnquiryForm), findsOneWidget);
  });
}
