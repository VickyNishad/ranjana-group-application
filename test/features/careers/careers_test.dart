import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:ranjana_group/core/constants/emailjs_config.dart';
import 'package:ranjana_group/features/careers/data/application_sender.dart';
import 'package:ranjana_group/features/careers/data/job_openings.dart';
import 'package:ranjana_group/features/careers/data/resume_picker.dart';
import 'package:ranjana_group/features/careers/domain/job_application.dart';
import 'package:ranjana_group/features/careers/domain/job_opening.dart';
import 'package:ranjana_group/features/careers/presentation/application_controller.dart';
import 'package:ranjana_group/features/careers/presentation/widgets/application_form.dart';
import 'package:ranjana_group/features/careers/presentation/widgets/job_openings_section.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/responsive_harness.dart';
import '../../helpers/scroll_helpers.dart';

// ---------------------------------------------------------------- fixtures

const _qc = JobOpening(
  slug: 'qc-chemist',
  title: 'QC Chemist',
  department: 'Quality & Laboratory',
  location: 'Plant A',
  employmentType: 'Full-time',
  experience: '2+ years',
  summary: 'Test base oil samples.',
  responsibilities: ['Run viscosity tests'],
  qualifications: ['BSc Chemistry'],
);

const _operator = JobOpening(
  slug: 'operator',
  title: 'Plant Operator',
  department: 'Manufacturing & Operations',
  summary: 'Operate equipment.',
);

Uint8List _pdf([int size = 1000]) {
  final b = Uint8List(size);
  b.setAll(0, ascii.encode('%PDF-1.7'));
  return b;
}

ResumeFile _cv([int size = 1000]) =>
    ResumeFile(name: 'cv.pdf', bytes: _pdf(size));

JobApplication _application() => JobApplication(
  position: 'QC Chemist',
  jobSlug: 'qc-chemist',
  fullName: 'Test Person',
  email: 'test@example.com',
  mobile: '+91 98765 43210',
  resume: _cv(),
);

class _FakeSender implements ApplicationSender {
  final sent = <JobApplication>[];
  Completer<void>? pending;
  SendException? error;

  @override
  Future<void> send(JobApplication application) async {
    sent.add(application);
    if (pending != null) await pending!.future;
    if (error != null) throw error!;
  }
}

class _FakePicker implements ResumePicker {
  _FakePicker(this.file);
  ResumeFile? file;

  @override
  Future<ResumeFile?> pick() async => file;
}

List<Override> _overrides({
  List<JobOpening> jobs = const [_qc, _operator],
  _FakeSender? sender,
  _FakePicker? picker,
}) => [
  jobOpeningsProvider.overrideWithValue(jobs),
  applicationSenderProvider.overrideWithValue(sender ?? _FakeSender()),
  resumePickerProvider.overrideWithValue(picker ?? _FakePicker(_cv())),
];

Future<({GoRouter router})> _pump(
  WidgetTester tester, {
  String location = '/career',
  Size size = const Size(1280, 900),
  List<Override> overrides = const [],
}) async {
  setViewport(tester, size);
  final t = buildTestApp(location: location, overrides: overrides);
  await tester.pumpWidget(t.app);
  await tester.pumpAndSettle();
  return (router: t.router);
}

Future<void> _fillForm(WidgetTester tester) async {
  await tester.enterText(find.byKey(const Key('application-name')), 'Test');
  await tester.enterText(
    find.byKey(const Key('application-email')),
    'test@example.com',
  );
  await tester.enterText(
    find.byKey(const Key('application-mobile')),
    '+91 98765 43210',
  );
  await tester.tap(find.byKey(const Key('application-resume')));
  await tester.pumpAndSettle();
  await tester.ensureVisible(find.byKey(const Key('application-consent')));
  await tester.tap(find.byKey(const Key('application-consent')));
  await tester.pumpAndSettle();
}

Future<void> _submit(WidgetTester tester) async {
  await tester.ensureVisible(find.byKey(const Key('application-submit')));
  await tester.tap(find.byKey(const Key('application-submit')));
  await tester.pump();
}

String _position(WidgetTester tester) => tester
    .widget<DropdownButtonFormField<String>>(
      find.byKey(const Key('application-position')),
    )
    .initialValue!;

// ------------------------------------------------------------------- tests

void main() {
  group('application model and validation', () {
    test('resume must be a real, non-empty PDF within the size limit', () {
      String? v(ResumeFile? f) =>
          ApplicationValidators.resume(f, maxBytes: 2000);
      expect(v(null), contains('attach your CV'));
      expect(
        v(ResumeFile(name: 'cv.docx', bytes: _pdf())),
        contains('Only PDF'),
      );
      expect(
        v(ResumeFile(name: 'cv.pdf', bytes: Uint8List.fromList([1, 2, 3]))),
        contains('Only PDF'),
      );
      expect(v(_cv(3000)), contains('at most'));
      expect(v(_cv(1500)), isNull);
    });

    test('default CV limit is 10 MB (fits the EmailJS Business plan)', () {
      expect(EmailJsConfig.maxResumeBytes, 10 * 1024 * 1024);
      // ~13.4 MB as Base64, under the Business plan's 30 MB attachment cap.
      expect(EmailJsConfig.maxResumeBytes * 4 / 3, lessThan(30 * 1024 * 1024));
    });

    test('template params carry every field; CV only as a data URL', () {
      final p = _application().toTemplateParams();
      expect(p['position'], 'QC Chemist');
      expect(p['full_name'], 'Test Person');
      expect(p['email'], 'test@example.com');
      expect(p['reply_to'], 'test@example.com');
      expect(p['mobile'], '+91 98765 43210');
      expect(p['current_location'], 'Not provided');
      expect(p['resume_filename'], 'cv.pdf');
      expect(p['resume'], startsWith('data:application/pdf;base64,JVBERi0'));
      // No other parameter contains the file data.
      for (final e in p.entries.where((e) => e.key != 'resume')) {
        expect(e.value, isNot(contains('base64')), reason: e.key);
      }
    });

    test('email and phone are validated', () {
      expect(ApplicationValidators.email(''), isNotNull);
      expect(ApplicationValidators.email('not-an-email'), isNotNull);
      expect(ApplicationValidators.email('a@b.com'), isNull);
      expect(ApplicationValidators.mobile('12ab'), isNotNull);
      expect(ApplicationValidators.mobile('+91 98765 43210'), isNull);
    });
  });

  group('sending', () {
    test('unconfigured EmailJS fails clearly and makes no request', () async {
      expect(EmailJsConfig.isConfigured, isFalse);
      var requests = 0;
      final dio = Dio()
        ..interceptors.add(
          InterceptorsWrapper(onRequest: (o, h) => requests++),
        );
      await expectLater(
        EmailJsApplicationSender(dio).send(_application()),
        throwsA(
          isA<SendException>().having(
            (e) => e.reason,
            'reason',
            SendFailure.notConfigured,
          ),
        ),
      );
      expect(requests, 0);
    });

    test(
      'success only after the sender confirms; duplicates ignored',
      () async {
        final sender = _FakeSender()..pending = Completer();
        final c = ProviderContainer(
          overrides: [applicationSenderProvider.overrideWithValue(sender)],
        );
        addTearDown(c.dispose);
        final sub = c.listen(applicationControllerProvider('t'), (_, _) {});
        addTearDown(sub.close);
        final ctrl = c.read(applicationControllerProvider('t').notifier);

        final first = ctrl.submit(_application());
        await ctrl.submit(_application()); // while sending: ignored
        expect(
          c.read(applicationControllerProvider('t')),
          isA<ApplicationSending>(),
        );
        expect(sender.sent, hasLength(1));

        sender.pending!.complete();
        await first;
        expect(
          c.read(applicationControllerProvider('t')),
          isA<ApplicationSent>(),
        );
      },
    );

    test('failures map to an error state, never success', () async {
      final sender = _FakeSender()
        ..error = const SendException(SendFailure.rejected, '400');
      final c = ProviderContainer(
        overrides: [applicationSenderProvider.overrideWithValue(sender)],
      );
      addTearDown(c.dispose);
      final sub = c.listen(applicationControllerProvider('t'), (_, _) {});
      addTearDown(sub.close);
      await c
          .read(applicationControllerProvider('t').notifier)
          .submit(_application());
      final s = c.read(applicationControllerProvider('t'));
      expect(s, isA<ApplicationFailed>());
      expect((s as ApplicationFailed).reason, ApplicationFailure.rejected);
    });

    test(
      'honeypot and repeat submissions are refused without sending',
      () async {
        final sender = _FakeSender();
        var now = DateTime(2026, 1, 1, 10);
        final c = ProviderContainer(
          overrides: [
            applicationSenderProvider.overrideWithValue(sender),
            clockProvider.overrideWithValue(() => now),
          ],
        );
        addTearDown(c.dispose);
        final sub = c.listen(applicationControllerProvider('t'), (_, _) {});
        addTearDown(sub.close);
        final ctrl = c.read(applicationControllerProvider('t').notifier);

        await ctrl.submit(_application(), honeypot: 'http://spam');
        expect(sender.sent, isEmpty);
        expect(
          c.read(applicationControllerProvider('t')),
          isA<ApplicationFailed>(),
        );

        await ctrl.submit(_application());
        expect(sender.sent, hasLength(1));
        ctrl.reset();
        now = now.add(const Duration(seconds: 10));
        await ctrl.submit(_application());
        expect(sender.sent, hasLength(1), reason: 'throttled');
        expect(
          (c.read(applicationControllerProvider('t')) as ApplicationFailed)
              .reason,
          ApplicationFailure.throttled,
        );
        now = now.add(applicationCooldown);
        await ctrl.submit(_application());
        expect(sender.sent, hasLength(2));
      },
    );
  });

  group('careers page', () {
    testWidgets('hero, career areas and CTAs', (tester) async {
      await _pump(tester, overrides: _overrides());
      expect(find.text('CAREERS AT RANJANA'), findsOneWidget);
      expect(find.text('Build your career with us'), findsOneWidget);
      expect(find.text('View Open Positions'), findsOneWidget);
      await scrollPageTo(tester, find.text('Areas you can work in'));
      expect(find.text('OPPORTUNITIES'), findsWidgets);
      for (final a in [
        'Manufacturing & Operations',
        'Quality & Laboratory',
        'Sales & Business Development',
        'Administration & Accounts',
      ]) {
        expect(find.text(a), findsWidgets, reason: a);
      }
    });

    testWidgets('View Open Positions scrolls to Current Openings', (
      tester,
    ) async {
      await _pump(tester, overrides: _overrides());
      await tester.tap(find.byKey(const Key('careers-view-openings')));
      await tester.pumpAndSettle();
      final top = tester.getTopLeft(find.text('Current Openings')).dy;
      expect(top, inInclusiveRange(0, 900));
      expect(pageScrollOffset(tester), greaterThan(0));
    });

    testWidgets('no published openings: clear empty state', (tester) async {
      await _pump(tester, overrides: _overrides(jobs: const []));
      await scrollPageTo(tester, find.byKey(const Key('jobs-empty')));
      expect(find.text(JobOpeningsSection.noOpeningsText), findsOneWidget);
      expect(find.byKey(const Key('jobs-search')), findsNothing);
      await tester.tap(find.byKey(const Key('jobs-empty-submit-profile')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('application-dialog')), findsOneWidget);
      expect(_position(tester), generalApplication);
    });

    testWidgets('production builds never include sample openings', (
      tester,
    ) async {
      expect(publishedJobOpenings.where((j) => j.isSample), isEmpty);
      expect(sampleJobOpenings.every((j) => j.isSample), isTrue);
    });

    testWidgets('search and filters narrow the list; clear restores it', (
      tester,
    ) async {
      await _pump(tester, overrides: _overrides());
      await scrollPageTo(tester, find.byKey(const Key('jobs-search')));
      expect(find.byKey(const Key('job-card-qc-chemist')), findsOneWidget);
      expect(find.byKey(const Key('job-card-operator')), findsOneWidget);

      await tester.enterText(find.byKey(const Key('jobs-search')), 'viscosity');
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('job-card-qc-chemist')), findsOneWidget);
      expect(find.byKey(const Key('job-card-operator')), findsNothing);

      await tester.enterText(find.byKey(const Key('jobs-search')), 'zzz');
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('jobs-no-match')), findsOneWidget);
      await tester.tap(find.byKey(const Key('jobs-clear')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('job-card-operator')), findsOneWidget);

      await tester.tap(find.byKey(const Key('jobs-department')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Manufacturing & Operations').last);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('job-card-qc-chemist')), findsNothing);
      expect(find.byKey(const Key('job-card-operator')), findsOneWidget);
    });

    testWidgets('Apply Now preselects that position', (tester) async {
      await _pump(tester, overrides: _overrides());
      await scrollPageTo(tester, find.byKey(const Key('job-apply-qc-chemist')));
      await tester.tap(find.byKey(const Key('job-apply-qc-chemist')));
      await tester.pumpAndSettle();
      expect(_position(tester), 'QC Chemist');
    });

    testWidgets('Submit Your Profile opens a General Application', (
      tester,
    ) async {
      await _pump(tester, overrides: _overrides());
      await tester.tap(find.byKey(const Key('careers-submit-profile')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('application-dialog')), findsOneWidget);
      expect(_position(tester), generalApplication);
      // Escape closes the dialog.
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('application-dialog')), findsNothing);
    });
  });

  group('job details', () {
    testWidgets('View Details opens the job page with all given fields', (
      tester,
    ) async {
      final t = await _pump(tester, overrides: _overrides());
      await scrollPageTo(
        tester,
        find.byKey(const Key('job-details-qc-chemist')),
      );
      await tester.tap(find.byKey(const Key('job-details-qc-chemist')));
      await tester.pumpAndSettle();
      expect(currentPath(t.router), '/career/qc-chemist');
      expect(find.text('QC Chemist'), findsWidgets);
      expect(find.text('Plant A'), findsOneWidget);
      expect(find.text('Full-time'), findsOneWidget);
      expect(find.text('Experience: 2+ years'), findsOneWidget);
      await scrollPageTo(tester, find.text('Run viscosity tests'));
      expect(find.text('Responsibilities'), findsOneWidget);
      expect(find.text('BSc Chemistry'), findsOneWidget);

      await tester.tap(find.byKey(const Key('job-detail-apply')).last);
      await tester.pumpAndSettle();
      expect(_position(tester), 'QC Chemist');
    });

    testWidgets('missing fields are not shown as empty labels', (tester) async {
      await _pump(
        tester,
        location: '/career/operator',
        overrides: _overrides(),
      );
      expect(find.text('Plant Operator'), findsWidgets);
      expect(find.byKey(const Key('job-detail-experience')), findsNothing);
      expect(find.text('Responsibilities'), findsNothing);
      expect(find.text('Qualifications and skills'), findsNothing);
      expect(find.textContaining('Location'), findsNothing);
    });

    testWidgets('unknown job shows a friendly not-found page', (tester) async {
      await _pump(tester, location: '/career/nope', overrides: _overrides());
      expect(find.byKey(const Key('job-not-found')), findsOneWidget);
    });
  });

  group('application form', () {
    Future<void> openForm(WidgetTester tester, List<Override> o) async {
      await _pump(tester, overrides: o);
      await tester.tap(find.byKey(const Key('careers-submit-profile')));
      await tester.pumpAndSettle();
    }

    testWidgets('required fields, CV and consent are validated', (
      tester,
    ) async {
      final sender = _FakeSender();
      await openForm(tester, _overrides(sender: sender));
      await _submit(tester);
      await tester.pumpAndSettle();
      expect(find.text('Please enter your full name.'), findsOneWidget);
      expect(find.text('Please enter your email address.'), findsOneWidget);
      expect(find.byKey(const Key('application-resume-error')), findsOneWidget);
      expect(
        find.byKey(const Key('application-consent-error')),
        findsOneWidget,
      );
      expect(sender.sent, isEmpty);
    });

    testWidgets('chosen CV shows its name and size; non-PDF is rejected', (
      tester,
    ) async {
      final picker = _FakePicker(
        ResumeFile(name: 'photo.jpg', bytes: Uint8List(100)),
      );
      await openForm(tester, _overrides(picker: picker));
      await tester.tap(find.byKey(const Key('application-resume')));
      await tester.pumpAndSettle();
      expect(find.textContaining('Only PDF'), findsOneWidget);

      picker.file = _cv(2048);
      await tester.tap(find.byKey(const Key('application-resume')));
      await tester.pumpAndSettle();
      expect(find.text('cv.pdf (2 KB)'), findsOneWidget);
      expect(find.byKey(const Key('application-resume-error')), findsNothing);
    });

    testWidgets('loading state, then success after the sender confirms', (
      tester,
    ) async {
      final sender = _FakeSender()..pending = Completer();
      await openForm(tester, _overrides(sender: sender));
      await _fillForm(tester);
      await _submit(tester);
      expect(find.text('Sending application…'), findsOneWidget);
      expect(find.byKey(const Key('application-sent')), findsNothing);
      // A second tap while sending does nothing.
      await tester.tap(
        find.byKey(const Key('application-submit')),
        warnIfMissed: false,
      );
      await tester.pump();
      expect(sender.sent, hasLength(1));
      expect(sender.sent.single.position, generalApplication);
      expect(sender.sent.single.resume.name, 'cv.pdf');

      sender.pending!.complete();
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('application-sent')), findsOneWidget);
      expect(find.text(ApplicationForm.sentTitle), findsOneWidget);
    });

    testWidgets('failure shows a retry message and keeps the values', (
      tester,
    ) async {
      final sender = _FakeSender()
        ..error = const SendException(SendFailure.network);
      await openForm(tester, _overrides(sender: sender));
      await _fillForm(tester);
      await _submit(tester);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('application-error')), findsOneWidget);
      expect(find.byKey(const Key('application-sent')), findsNothing);
      expect(find.text('Try again'), findsOneWidget);
      expect(find.text('test@example.com'), findsOneWidget);
      expect(find.text('cv.pdf (1000 B)'), findsOneWidget);

      sender.error = null;
      await _submit(tester);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('application-sent')), findsOneWidget);
      expect(sender.sent, hasLength(2));
    });

    testWidgets('without EmailJS config: friendly error, developer note', (
      tester,
    ) async {
      await _pump(
        tester,
        overrides: [
          jobOpeningsProvider.overrideWithValue(const []),
          resumePickerProvider.overrideWithValue(_FakePicker(_cv())),
          // Real EmailJS sender: not configured in tests.
        ],
      );
      await tester.tap(find.byKey(const Key('careers-submit-profile')));
      await tester.pumpAndSettle();
      await _fillForm(tester);
      await _submit(tester);
      await tester.pumpAndSettle();
      expect(
        find.text('Online applications are not available yet'),
        findsOneWidget,
      );
      expect(find.byKey(const Key('application-dev-note')), findsOneWidget);
      expect(find.byKey(const Key('application-sent')), findsNothing);
    });
  });

  group('responsive layout (real fonts)', () {
    setUpAll(loadAppFonts);
    for (final size in const [
      Size(320, 700),
      Size(390, 844),
      Size(768, 1024),
      Size(1366, 768),
      Size(1920, 1080),
    ]) {
      testWidgets('careers page has no overflow at ${size.width.toInt()}px', (
        tester,
      ) async {
        await expectCleanLayout(
          tester,
          buildTestApp(location: '/career', overrides: _overrides()).app,
          size: size,
        );
      });

      testWidgets('form dialog has no overflow at ${size.width.toInt()}px', (
        tester,
      ) async {
        await _pump(tester, size: size, overrides: _overrides());
        await tester.tap(find.byKey(const Key('careers-submit-profile')));
        await tester.pumpAndSettle();
        await _submit(tester);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('job page has no overflow on a phone', (tester) async {
      await expectCleanLayout(
        tester,
        buildTestApp(
          location: '/career/qc-chemist',
          overrides: _overrides(),
        ).app,
        size: const Size(320, 700),
      );
    });
  });
}
