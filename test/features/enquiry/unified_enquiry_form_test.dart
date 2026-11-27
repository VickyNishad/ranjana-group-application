import 'dart:async';

import 'package:dio/dio.dart';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:ranjana_group/core/constants/company_info.dart';
import 'package:ranjana_group/core/constants/emailjs_config.dart';
import 'package:ranjana_group/core/state/site_links_providers.dart';
import 'package:ranjana_group/features/enquiry/data/enquiry_email_sender.dart';
import 'package:ranjana_group/features/enquiry/domain/enquiry_request.dart';
import 'package:ranjana_group/features/enquiry/presentation/enquiry_form_controller.dart';
import 'package:ranjana_group/features/enquiry/presentation/widgets/unified_enquiry_form.dart';
import 'package:ranjana_group/features/products/presentation/widgets/product_card.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/responsive_harness.dart';
import '../../helpers/scroll_helpers.dart';

/// Captures the URLs the form asks to open (instead of launching them).
class _Opener {
  _Opener({this.result = true});
  final bool result;
  final urls = <String>[];
  Completer<bool>? pending;

  Future<bool> call(String url) {
    urls.add(url);
    return pending?.future ?? Future.value(result);
  }
}

/// Answers Dio requests without a network.
class _Adapter implements HttpClientAdapter {
  _Adapter(this.respond);
  final ResponseBody Function(RequestOptions) respond;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async => respond(options);

  @override
  void close({bool force = false}) {}
}

/// Records EmailJS sends instead of making network requests.
class _Sender implements EnquiryEmailSender {
  _Sender({this.error});
  final Object? error;
  final sent = <({EnquiryRequest request, String templateId})>[];
  Completer<void>? pending;

  @override
  Future<void> send(EnquiryRequest request, {required String templateId}) {
    sent.add((request: request, templateId: templateId));
    if (pending != null) return pending!.future;
    if (error != null) return Future.error(error!);
    return Future.value();
  }
}

/// No EmailJS templates: every request falls back to the email app.
const _emailAppOnly = <RequestType, String?>{
  RequestType.general: null,
  RequestType.quote: null,
};

/// Hosts one form (no app shell) so form behaviour is tested in isolation.
/// [templates] overrides the configured EmailJS templates.
Future<void> _pumpForm(
  WidgetTester tester, {
  required _Opener opener,
  _Sender? sender,
  Map<RequestType, String?>? templates,
  RequestType type = RequestType.general,
  ProductInterest? product,
  Size size = const Size(800, 2000),
}) async {
  setViewport(tester, size);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        externalUrlOpenerProvider.overrideWithValue(opener.call),
        enquiryEmailSenderProvider.overrideWithValue(sender ?? _Sender()),
        if (templates != null)
          enquiryTemplateIdsProvider.overrideWithValue(templates),
      ],
      child: MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: UnifiedEnquiryForm(
              formId: 'test',
              initialType: type,
              initialProduct: product,
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _enter(WidgetTester tester, String key, String value) async {
  final f = find.byKey(Key(key));
  await tester.ensureVisible(f);
  await tester.enterText(f, value);
}

Future<void> _choose<T>(WidgetTester tester, String key, String label) async {
  final f = find.byKey(Key(key));
  await tester.ensureVisible(f);
  await tester.tap(f);
  await tester.pumpAndSettle();
  await tester.tap(find.text(label).last);
  await tester.pumpAndSettle();
}

Future<void> _fillCommon(WidgetTester tester) async {
  await _enter(tester, 'enquiry-name', 'Test Buyer');
  await _enter(tester, 'enquiry-email', 'buyer@example.com');
  await _enter(tester, 'enquiry-mobile', '+91 98765 43210');
}

Future<void> _submit(WidgetTester tester) async {
  final b = find.byKey(const Key('enquiry-submit'));
  await tester.ensureVisible(b);
  await tester.tap(b);
  await tester.pump();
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
  group('request model', () {
    test('product options and catalogue slugs', () {
      expect(ProductInterest.values.map((p) => p.label), [
        'Recycled Re-Refined Base Oil (RRBO)',
        'Lubricants',
        'Grease',
        'Other',
      ]);
      expect(ProductInterest.fromSlug('base-oil'), ProductInterest.rrbo);
      expect(ProductInterest.fromSlug('grease'), ProductInterest.grease);
      expect(ProductInterest.fromSlug('unknown'), isNull);
      expect(QuantityUnit.values.map((u) => u.label), ['MT', 'KG', 'Litres']);
    });

    test('quote email lists every supplied detail', () {
      const r = EnquiryRequest(
        type: RequestType.quote,
        fullName: 'Test Buyer',
        companyName: 'Test Co',
        email: 'buyer@example.com',
        mobile: '+91 98765 43210',
        product: ProductInterest.grease,
        quantity: '500',
        unit: QuantityUnit.kg,
        deliveryLocation: 'Pune',
        message: 'Monthly supply',
      );
      expect(r.subject, 'Request a Quote – Grease – Test Buyer');
      for (final line in [
        'Request type: Request a Quote',
        'Company: Test Co',
        'Product of interest: Grease',
        'Required quantity: 500 KG',
        'Delivery location: Pune',
        'Monthly supply',
      ]) {
        expect(r.emailBody, contains(line));
      }
    });

    test('general enquiry email has no quote fields or empty lines', () {
      const r = EnquiryRequest(
        type: RequestType.general,
        fullName: 'Test Buyer',
        email: 'buyer@example.com',
        mobile: '9876543210',
        product: ProductInterest.other,
        message: 'Hello',
      );
      expect(r.emailBody, isNot(contains('Required quantity')));
      expect(r.emailBody, isNot(contains('Company:')));
    });

    test('mailto goes to the enquiry address with subject and body', () {
      const r = EnquiryRequest(
        type: RequestType.general,
        fullName: 'A',
        email: 'a@example.com',
        mobile: '9876543210',
        product: ProductInterest.rrbo,
        message: 'Hi',
      );
      final uri = enquiryMailto(r)!;
      expect(uri.scheme, 'mailto');
      expect(uri.path, CompanyInfo.enquiryEmail);
      expect(uri.queryParameters['subject'], r.subject);
      expect(uri.queryParameters['body'], r.emailBody);
    });
  });

  group('form', () {
    testWidgets('General Enquiry shows only the common fields', (tester) async {
      await _pumpForm(tester, opener: _Opener());
      expect(_type(tester), RequestType.general);
      for (final k in ['name', 'company', 'email', 'mobile', 'product']) {
        expect(find.byKey(Key('enquiry-$k')), findsOneWidget, reason: k);
      }
      expect(find.byKey(const Key('enquiry-message')), findsOneWidget);
      for (final k in ['quantity', 'unit', 'delivery']) {
        expect(find.byKey(Key('enquiry-$k')), findsNothing, reason: k);
      }
    });

    testWidgets('switching to Request a Quote adds the quote fields', (
      tester,
    ) async {
      await _pumpForm(tester, opener: _Opener());
      await tester.tap(find.byKey(const Key('enquiry-type-quote')));
      await tester.pumpAndSettle();
      expect(_type(tester), RequestType.quote);
      for (final k in ['quantity', 'unit', 'delivery']) {
        expect(find.byKey(Key('enquiry-$k')), findsOneWidget, reason: k);
      }
    });

    testWidgets('empty submit shows clear errors; nothing is opened', (
      tester,
    ) async {
      final opener = _Opener();
      await _pumpForm(tester, opener: opener, type: RequestType.quote);
      await _submit(tester);
      await tester.pumpAndSettle();
      for (final msg in [
        'Please enter your name.',
        'Please enter your business email.',
        'Please enter a contact number.',
        'Please select a product.',
        'Please enter the required quantity.',
        'Please select a unit.',
        'Please enter the delivery location.',
      ]) {
        expect(find.text(msg), findsOneWidget, reason: msg);
      }
      expect(opener.urls, isEmpty);
    });

    testWidgets('invalid email and mobile get specific messages', (
      tester,
    ) async {
      await _pumpForm(tester, opener: _Opener());
      await _enter(tester, 'enquiry-email', 'not-an-email');
      await _enter(tester, 'enquiry-mobile', 'abc');
      await _submit(tester);
      await tester.pumpAndSettle();
      expect(find.textContaining('valid email address'), findsOneWidget);
      expect(find.textContaining('Use digits only'), findsOneWidget);
    });

    testWidgets('quote without a template falls back to the email app', (
      tester,
    ) async {
      final opener = _Opener();
      await _pumpForm(
        tester,
        opener: opener,
        templates: const {RequestType.general: null, RequestType.quote: null},
        type: RequestType.quote,
        product: ProductInterest.grease,
      );
      await _fillCommon(tester);
      await _enter(tester, 'enquiry-quantity', '500');
      await _choose(tester, 'enquiry-unit', 'MT');
      await _enter(tester, 'enquiry-delivery', 'Mumbai');
      await _submit(tester);
      await tester.pumpAndSettle();

      expect(opener.urls, hasLength(1));
      final uri = Uri.parse(opener.urls.single);
      expect(uri.scheme, 'mailto');
      expect(uri.path, 'info@rgoipl.com');
      final body = uri.queryParameters['body']!;
      expect(body, contains('Required quantity: 500 MT'));
      expect(body, contains('Delivery location: Mumbai'));
      expect(body, contains('Product of interest: Grease'));
      expect(find.text(UnifiedEnquiryForm.openedTitle), findsOneWidget);
    });

    testWidgets('general enquiry requires a message', (tester) async {
      final opener = _Opener();
      await _pumpForm(
        tester,
        opener: opener,
        templates: _emailAppOnly,
        product: ProductInterest.rrbo,
      );
      await _fillCommon(tester);
      await _submit(tester);
      await tester.pumpAndSettle();
      expect(find.text('Please enter your message.'), findsOneWidget);
      expect(opener.urls, isEmpty);
      await _enter(tester, 'enquiry-message', 'Please share prices.');
      await _submit(tester);
      await tester.pumpAndSettle();
      expect(opener.urls, hasLength(1));
    });

    testWidgets('no duplicate submissions while the email app is opening', (
      tester,
    ) async {
      final opener = _Opener()..pending = Completer<bool>();
      await _pumpForm(
        tester,
        opener: opener,
        templates: _emailAppOnly,
        product: ProductInterest.other,
      );
      await _fillCommon(tester);
      await _enter(tester, 'enquiry-message', 'Hello');
      await _submit(tester);
      // The button is disabled while in flight; tapping again does nothing.
      final button = tester.widget<ButtonStyleButton>(
        find.byKey(const Key('enquiry-submit')),
      );
      expect(button.onPressed, isNull);
      await tester.tap(find.byKey(const Key('enquiry-submit')));
      await tester.pump();
      expect(opener.urls, hasLength(1));
      opener.pending!.complete(true);
      await tester.pumpAndSettle();
      expect(find.text(UnifiedEnquiryForm.openedTitle), findsOneWidget);
    });

    testWidgets('failure to open the email app shows a helpful message', (
      tester,
    ) async {
      final opener = _Opener(result: false);
      await _pumpForm(
        tester,
        opener: opener,
        templates: _emailAppOnly,
        product: ProductInterest.other,
      );
      await _fillCommon(tester);
      await _enter(tester, 'enquiry-message', 'Hello');
      await _submit(tester);
      await tester.pumpAndSettle();
      expect(find.text(UnifiedEnquiryForm.failedTitle), findsOneWidget);
      expect(find.textContaining(CompanyInfo.enquiryEmail!), findsWidgets);
    });

    testWidgets('start a new request resets the form', (tester) async {
      await _pumpForm(
        tester,
        opener: _Opener(),
        product: ProductInterest.other,
      );
      await _fillCommon(tester);
      await _enter(tester, 'enquiry-message', 'Hello');
      await _submit(tester);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('enquiry-new')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('enquiry-submit')), findsOneWidget);
      final name = tester.widget<EditableText>(
        find.descendant(
          of: find.byKey(const Key('enquiry-name')),
          matching: find.byType(EditableText),
        ),
      );
      expect(name.controller.text, isEmpty);
    });

    testWidgets('320 px at 2x text: no overflow in form or result', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2.0;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await _pumpForm(
        tester,
        opener: _Opener(),
        type: RequestType.quote,
        product: ProductInterest.grease,
        size: const Size(320, 4000),
      );
      expect(tester.takeException(), isNull);
      await _fillCommon(tester);
      await _enter(tester, 'enquiry-quantity', '5');
      await _choose(tester, 'enquiry-unit', 'KG');
      await _enter(tester, 'enquiry-delivery', 'Pune');
      await _submit(tester);
      await tester.pumpAndSettle();
      expect(find.text(UnifiedEnquiryForm.sentTitle), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('EmailJS', () {
    test('configured IDs are exactly the ones supplied', () {
      expect(EmailJsConfig.serviceId, 'service_imutji8');
      expect(EmailJsConfig.publicKey, 'KiYLzHpKx76rKb9gs');
      expect(EmailJsConfig.quoteTemplateId, 'template_opolzjl');
      // Separate templates: General Enquiry never uses the quote one.
      expect(EmailJsConfig.generalEnquiryTemplateId, 'template_gmblfab');
    });

    test('templates per request type', () {
      final c = ProviderContainer();
      addTearDown(c.dispose);
      final ids = c.read(enquiryTemplateIdsProvider);
      expect(ids[RequestType.quote], 'template_opolzjl');
      expect(ids[RequestType.general], 'template_gmblfab');
    });

    test('quote template variables map every form field', () {
      const r = EnquiryRequest(
        type: RequestType.quote,
        fullName: ' Asha Patil ',
        companyName: 'Patil Traders',
        email: 'asha@example.com',
        mobile: '+91 98765 43210',
        product: ProductInterest.grease,
        message: 'Need monthly supply',
        quantity: '500',
        unit: QuantityUnit.mt,
        deliveryLocation: 'Mumbai',
      );
      expect(enquiryTemplateParams(r), {
        'from_name': 'Asha Patil',
        'company_name': 'Patil Traders',
        'from_email': 'asha@example.com',
        'mobile_number': '+91 98765 43210',
        'product_name': 'Grease',
        'message': 'Need monthly supply',
        'quantity': '500',
        'unit': 'MT',
        'delivery_location': 'Mumbai',
      });
    });

    test('general template variables: no quote fields, no blanks', () {
      const r = EnquiryRequest(
        type: RequestType.general,
        fullName: 'Asha',
        email: 'asha@example.com',
        mobile: '9876543210',
        product: ProductInterest.other,
        message: 'Hello',
        companyName: '  ',
      );
      expect(enquiryTemplateParams(r), {
        'from_name': 'Asha',
        'company_name': notProvided,
        'from_email': 'asha@example.com',
        'mobile_number': '9876543210',
        'product_name': 'Other',
        'message': 'Hello',
      });
    });

    Future<void> fillQuote(WidgetTester tester) async {
      await _fillCommon(tester);
      await _enter(tester, 'enquiry-quantity', '500');
      await _choose(tester, 'enquiry-unit', 'MT');
      await _enter(tester, 'enquiry-delivery', 'Mumbai');
    }

    testWidgets('quote is sent with template_opolzjl; success after confirm', (
      tester,
    ) async {
      final opener = _Opener();
      final sender = _Sender()..pending = Completer<void>();
      await _pumpForm(
        tester,
        opener: opener,
        sender: sender,
        type: RequestType.quote,
        product: ProductInterest.grease,
      );
      expect(
        find.text('Your request will be sent directly to our team.'),
        findsOneWidget,
      );
      await fillQuote(tester);
      await _submit(tester);

      // In flight: button disabled, no success yet, extra taps ignored.
      expect(
        tester
            .widget<ButtonStyleButton>(find.byKey(const Key('enquiry-submit')))
            .onPressed,
        isNull,
      );
      await tester.tap(find.byKey(const Key('enquiry-submit')));
      await tester.pump();
      expect(sender.sent, hasLength(1));
      expect(find.text(UnifiedEnquiryForm.sentTitle), findsNothing);

      sender.pending!.complete();
      await tester.pumpAndSettle();
      expect(sender.sent.single.templateId, 'template_opolzjl');
      expect(sender.sent.single.request.quantity, '500');
      expect(sender.sent.single.request.deliveryLocation, 'Mumbai');
      expect(find.text(UnifiedEnquiryForm.sentTitle), findsOneWidget);
      expect(opener.urls, isEmpty);
    });

    testWidgets('general enquiry is sent with template_gmblfab (not quote)', (
      tester,
    ) async {
      final opener = _Opener();
      final sender = _Sender();
      await _pumpForm(
        tester,
        opener: opener,
        sender: sender,
        product: ProductInterest.rrbo,
      );
      await _fillCommon(tester);
      await _enter(tester, 'enquiry-message', 'Prices please');
      await _submit(tester);
      await tester.pumpAndSettle();
      expect(sender.sent.single.templateId, 'template_gmblfab');
      expect(sender.sent.single.request.type, RequestType.general);
      expect(opener.urls, isEmpty);
      expect(find.text(UnifiedEnquiryForm.sentTitle), findsOneWidget);
    });

    testWidgets('general enquiry without a template opens the email app', (
      tester,
    ) async {
      final opener = _Opener();
      final sender = _Sender();
      await _pumpForm(
        tester,
        opener: opener,
        sender: sender,
        templates: const {
          RequestType.general: null,
          RequestType.quote: 'template_opolzjl',
        },
        product: ProductInterest.rrbo,
      );
      await _fillCommon(tester);
      await _enter(tester, 'enquiry-message', 'Prices please');
      await _submit(tester);
      await tester.pumpAndSettle();
      expect(sender.sent, isEmpty);
      expect(opener.urls, hasLength(1));
    });

    testWidgets('general enquiry uses its own template once configured', (
      tester,
    ) async {
      final sender = _Sender();
      await _pumpForm(
        tester,
        opener: _Opener(),
        sender: sender,
        templates: const {
          RequestType.general: 'template_general_test',
          RequestType.quote: 'template_opolzjl',
        },
        product: ProductInterest.rrbo,
      );
      await _fillCommon(tester);
      await _enter(tester, 'enquiry-message', 'Prices please');
      await _submit(tester);
      await tester.pumpAndSettle();
      expect(sender.sent.single.templateId, 'template_general_test');
      expect(find.text(UnifiedEnquiryForm.sentTitle), findsOneWidget);
    });

    for (final network in [true, false]) {
      testWidgets('failed send (network: $network): error, no success, '
          'details kept, retry works', (tester) async {
        final sender = _Sender(error: EnquirySendException(network: network));
        await _pumpForm(
          tester,
          opener: _Opener(),
          sender: sender,
          type: RequestType.quote,
          product: ProductInterest.grease,
        );
        await fillQuote(tester);
        await _submit(tester);
        await tester.pumpAndSettle();

        expect(find.text(UnifiedEnquiryForm.sentTitle), findsNothing);
        expect(find.byKey(const Key('enquiry-send-error')), findsOneWidget);
        expect(
          find.text(
            network
                ? UnifiedEnquiryForm.sendFailedNetwork
                : UnifiedEnquiryForm.sendFailedRejected,
          ),
          findsOneWidget,
        );
        final name = tester.widget<EditableText>(
          find.descendant(
            of: find.byKey(const Key('enquiry-name')),
            matching: find.byType(EditableText),
          ),
        );
        expect(name.controller.text, 'Test Buyer');

        await _submit(tester);
        await tester.pumpAndSettle();
        expect(sender.sent, hasLength(2));
      });
    }

    testWidgets('unexpected errors never show success', (tester) async {
      await _pumpForm(
        tester,
        opener: _Opener(),
        sender: _Sender(error: StateError('boom')),
        type: RequestType.quote,
        product: ProductInterest.grease,
      );
      await fillQuote(tester);
      await _submit(tester);
      await tester.pumpAndSettle();
      expect(find.text(UnifiedEnquiryForm.sentTitle), findsNothing);
      expect(find.byKey(const Key('enquiry-send-error')), findsOneWidget);
    });

    group('EmailJsEnquirySender', () {
      const request = EnquiryRequest(
        type: RequestType.quote,
        fullName: 'Asha',
        email: 'asha@example.com',
        mobile: '9876543210',
        product: ProductInterest.lubricants,
        quantity: '2',
        unit: QuantityUnit.kg,
        deliveryLocation: 'Pune',
      );

      Dio dioReturning(int status, String body, {List<RequestOptions>? log}) =>
          Dio()
            ..httpClientAdapter = _Adapter((o) {
              log?.add(o);
              return ResponseBody.fromString(body, status);
            });

      test('posts service, template, key and params to EmailJS', () async {
        final log = <RequestOptions>[];
        await EmailJsEnquirySender(
          dioReturning(200, 'OK', log: log),
        ).send(request, templateId: 'template_opolzjl');
        final o = log.single;
        expect(o.uri.toString(), EmailJsConfig.endpoint);
        final data = o.data as Map<String, dynamic>;
        expect(data['service_id'], 'service_imutji8');
        expect(data['template_id'], 'template_opolzjl');
        expect(data['user_id'], 'KiYLzHpKx76rKb9gs');
        expect(data['template_params'], enquiryTemplateParams(request));
      });

      test('non-200 is a rejection', () async {
        expect(
          EmailJsEnquirySender(
            dioReturning(400, 'The template ID is invalid'),
          ).send(request, templateId: 'x'),
          throwsA(
            isA<EnquirySendException>().having(
              (e) => e.network,
              'network',
              false,
            ),
          ),
        );
      });

      test('connection failure is a network error', () async {
        final dio = Dio()
          ..httpClientAdapter = _Adapter(
            (o) => throw DioException.connectionError(
              requestOptions: o,
              reason: 'offline',
            ),
          );
        expect(
          EmailJsEnquirySender(dio).send(request, templateId: 'x'),
          throwsA(
            isA<EnquirySendException>().having(
              (e) => e.network,
              'network',
              true,
            ),
          ),
        );
      });
    });
  });

  group('entry points', () {
    Future<GoRouter> open(
      WidgetTester tester,
      String location, {
      Size size = const Size(1280, 900),
      List<Override> overrides = const [],
    }) async {
      setViewport(tester, size);
      final t = buildTestApp(location: location, overrides: overrides);
      await tester.pumpWidget(t.app);
      await tester.pumpAndSettle();
      return t.router;
    }

    Future<void> openFloating(WidgetTester tester) async {
      await tester.tap(find.byKey(const Key('enquiry-button')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('enquiry-dialog')), findsOneWidget);
    }

    for (final size in const [Size(1280, 900), Size(375, 812)]) {
      testWidgets(
        'button sits next to WhatsApp on every page (${size.width.toInt()}px)',
        (tester) async {
          for (final page in ['/', '/about', '/products', '/contact']) {
            await open(tester, page, size: size);
            final enquiry = tester.getRect(
              find.byKey(const Key('enquiry-button')),
            );
            final wa = tester.getRect(find.byKey(const Key('whatsapp-button')));
            expect(enquiry.overlaps(wa), isFalse, reason: page);
            // Side by side: same row, enquiry to the left.
            expect(enquiry.center.dy, closeTo(wa.center.dy, 2), reason: page);
            expect(enquiry.right, lessThanOrEqualTo(wa.left), reason: page);
          }
        },
      );
    }

    testWidgets('very narrow screens stack the buttons vertically', (
      tester,
    ) async {
      await open(tester, '/', size: const Size(320, 640));
      final enquiry = tester.getRect(find.byKey(const Key('enquiry-button')));
      final wa = tester.getRect(find.byKey(const Key('whatsapp-button')));
      expect(enquiry.overlaps(wa), isFalse);
      expect(enquiry.bottom, lessThanOrEqualTo(wa.top));
    });

    testWidgets('floating button: General Enquiry on ordinary pages', (
      tester,
    ) async {
      await open(tester, '/about');
      await openFloating(tester);
      expect(_type(tester), RequestType.general);
      expect(_product(tester), isNull);
    });

    testWidgets('floating button on a product page preselects it (quote)', (
      tester,
    ) async {
      await open(tester, '/products/base-oil');
      await openFloating(tester);
      expect(_type(tester), RequestType.quote);
      expect(_product(tester), ProductInterest.rrbo);
    });

    testWidgets('header Get a Quote opens the form as a quote request', (
      tester,
    ) async {
      final router = await open(tester, '/about');
      await tester.tap(find.widgetWithText(FilledButton, 'Get a Quote'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('enquiry-dialog')), findsOneWidget);
      expect(_type(tester), RequestType.quote);
      expect(currentPath(router), '/about'); // stays on the page
    });

    testWidgets('phone menu Get a Quote opens the form as a quote request', (
      tester,
    ) async {
      await open(tester, '/about', size: const Size(375, 812));
      await tester.tap(find.byTooltip('Open menu'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(Drawer),
          matching: find.widgetWithText(FilledButton, 'Get a Quote'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(Drawer), findsNothing);
      expect(find.byKey(const Key('enquiry-dialog')), findsOneWidget);
      expect(_type(tester), RequestType.quote);
    });

    testWidgets('product card enquiry preselects that product', (tester) async {
      await open(tester, '/products', size: const Size(1280, 1400));
      final button = find
          .widgetWithText(OutlinedButton, ProductCard.enquiryLabel)
          .last;
      await tester.ensureVisible(button);
      await tester.pumpAndSettle();
      await tester.tap(button);
      await tester.pumpAndSettle();
      expect(_type(tester), RequestType.general);
      expect(_product(tester), ProductInterest.grease);
    });

    testWidgets('product page Request a Quote preselects the product', (
      tester,
    ) async {
      await open(tester, '/products/lubricants', size: const Size(1280, 1400));
      await tester.tap(find.widgetWithText(FilledButton, 'Request a Quote'));
      await tester.pumpAndSettle();
      expect(_type(tester), RequestType.quote);
      expect(_product(tester), ProductInterest.lubricants);
    });

    testWidgets('homepage section: inline form with Request a Quote', (
      tester,
    ) async {
      await open(tester, '/');
      await scrollPageTo(tester, find.byKey(const Key('home-enquiry-section')));
      expect(
        find.descendant(
          of: find.byType(UnifiedEnquiryForm),
          matching: find.text(UnifiedEnquiryForm.heading),
        ),
        findsOneWidget,
      );
      expect(_type(tester), RequestType.quote);
    });

    testWidgets('dialog closes with the close button and with Escape', (
      tester,
    ) async {
      await open(tester, '/');
      await openFloating(tester);
      await tester.tap(find.byKey(const Key('enquiry-dialog-close')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('enquiry-dialog')), findsNothing);

      await openFloating(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('enquiry-dialog')), findsNothing);
    });

    testWidgets('dialog quote is sent through EmailJS; Close dismisses', (
      tester,
    ) async {
      final opener = _Opener();
      final sender = _Sender();
      await open(
        tester,
        '/products/grease',
        overrides: [
          externalUrlOpenerProvider.overrideWithValue(opener.call),
          enquiryEmailSenderProvider.overrideWithValue(sender),
        ],
      );
      await openFloating(tester);
      await _fillCommon(tester);
      await _enter(tester, 'enquiry-quantity', '2');
      await _choose(tester, 'enquiry-unit', 'MT');
      await _enter(tester, 'enquiry-delivery', 'Nagpur');
      await _submit(tester);
      await tester.pumpAndSettle();
      expect(opener.urls, isEmpty);
      expect(sender.sent.single.templateId, 'template_opolzjl');
      expect(find.text(UnifiedEnquiryForm.sentTitle), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, 'Close'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('enquiry-dialog')), findsNothing);
    });
  });
}
