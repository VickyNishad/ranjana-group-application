import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ranjana_group/core/constants/company_info.dart';
import 'package:ranjana_group/features/about/presentation/content/about_content.dart';
import 'package:ranjana_group/features/manufacturing/presentation/content/manufacturing_content.dart';
import 'package:ranjana_group/features/quality/domain/certification.dart';
import 'package:ranjana_group/features/quality/presentation/content/quality_content.dart';
import 'package:ranjana_group/features/quality/presentation/providers/certifications_provider.dart';
import 'package:ranjana_group/features/sustainability/presentation/content/sustainability_content.dart';

import '../helpers/app_harness.dart';
import '../helpers/responsive_harness.dart';
import '../helpers/scroll_helpers.dart';

const _desktop = Size(1280, 900);

Future<void> _open(WidgetTester tester, String location) async {
  setViewport(tester, _desktop);
  await tester.pumpWidget(buildTestApp(location: location).app);
  await tester.pumpAndSettle();
}

/// Scrolls through [headings] in order, asserting each exists and appears
/// below the previous one in the document.
Future<void> _expectSectionsInOrder(
  WidgetTester tester,
  List<String> headings,
) async {
  double? lastY;
  for (final h in headings) {
    final f = find.text(h);
    await scrollPageTo(tester, f);
    expect(f, findsOneWidget, reason: h);
    final y = tester.getTopLeft(f).dy + pageScrollOffset(tester);
    if (lastY != null) expect(y, greaterThan(lastY), reason: h);
    lastY = y;
  }
}

void main() {
  group('content rules (no invented company facts)', () {
    test('About: vision, mission and history are not invented', () {
      expect(AboutContent.vision, isNull);
      expect(AboutContent.mission, isNull);
      for (final e in AboutContent.history) {
        expect(e.period, isNull);
        expect(e.title, isNull);
      }
    });

    test('About: key facts come only from CompanyInfo or the brief', () {
      final facts = {for (final f in AboutContent.keyFacts) f.label: f.value};
      expect(facts['Established'], CompanyInfo.yearEstablished);
      expect(facts['Legal entity'], CompanyInfo.legalEntityName);
      expect(facts['Headquarters'], 'Butibori, Nagpur, Maharashtra');
      expect(facts['Markets'], 'India & International'); // from the brief
    });

    test('Manufacturing: only the supplied plant location; no capacities', () {
      for (final f in [
        ...ManufacturingContent.overviewFigures,
        ...ManufacturingContent.storageFigures,
      ]) {
        if (f.label == 'Plant location') {
          expect(f.value, 'MIDC Butibori, Nagpur');
        } else {
          expect(f.value, isNull, reason: f.label);
        }
      }
      for (final a in ManufacturingContent.facilityAreas) {
        expect(a.detail, isNull, reason: a.label);
      }
    });

    test('Sustainability: no impact figures', () {
      for (final f in SustainabilityContent.impactFigures) {
        expect(f.value, isNull, reason: f.label);
      }
    });

    test('Quality: no certifications until verified', () {
      expect(verifiedCertifications, isEmpty);
    });
  });

  group('About page', () {
    testWidgets('renders all sections in order', (tester) async {
      await _open(tester, '/about');
      await _expectSectionsInOrder(tester, [
        AboutContent.aboutTitle,
        AboutContent.expertiseTitle,
        'Work with Ranjana Group',
      ]);
    });

    testWidgets('vision/mission and history are hidden until supplied', (
      tester,
    ) async {
      await _open(tester, '/about');
      await scrollPageTo(tester, find.text('Work with Ranjana Group'));
      expect(find.text('Vision & mission'), findsNothing);
      expect(find.text(AboutContent.historyTitle), findsNothing);
      expect(find.text(kBusinessDataPlaceholder), findsNothing);
    });

    testWidgets('key facts show the supplied values, no placeholders', (
      tester,
    ) async {
      await _open(tester, '/about');
      await scrollPageTo(tester, find.text('Markets'));
      expect(find.text('India & International'), findsOneWidget);
      expect(find.text(CompanyInfo.yearEstablished!), findsOneWidget);
      expect(find.text('—'), findsNothing);
    });

    testWidgets('CTA goes to contact', (tester) async {
      setViewport(tester, _desktop);
      final t = buildTestApp(location: '/about');
      await tester.pumpWidget(t.app);
      await tester.pumpAndSettle();
      await scrollPageTo(tester, find.text('Work with Ranjana Group'));
      await tester.tap(find.widgetWithText(FilledButton, 'Contact Us'));
      await tester.pumpAndSettle();
      expect(currentPath(t.router), '/contact');
    });
  });

  group('Manufacturing page', () {
    testWidgets('renders all sections in order', (tester) async {
      await _open(tester, '/manufacturing');
      await _expectSectionsInOrder(tester, [
        ManufacturingContent.overviewTitle,
        ManufacturingContent.processTitle,
        ManufacturingContent.machineryTitle,
        ManufacturingContent.infraTitle,
        ManufacturingContent.storageTitle,
        'Need reliable refined oil supply?',
      ]);
    });

    testWidgets('shows the five supplied process steps', (tester) async {
      await _open(tester, '/manufacturing');
      await scrollPageTo(tester, find.text(ManufacturingContent.processTitle));
      expect(ManufacturingContent.processSteps.map((s) => s.title), [
        'Collection',
        'Dehydration',
        'Distillation',
        'Filtration',
        'Blending',
      ]);
      for (final s in ManufacturingContent.processSteps) {
        expect(find.text(s.title), findsOneWidget, reason: s.title);
      }
      expect(find.text('PROCESS TO BE CONFIRMED'), findsNothing);
      expect(find.text(kBusinessDataPlaceholder), findsNothing);
    });
  });

  group('Quality page', () {
    testWidgets('renders all sections in order', (tester) async {
      await _open(tester, '/quality');
      await _expectSectionsInOrder(tester, [
        QualityContent.qaTitle,
        QualityContent.labTitle,
        QualityContent.qcTitle,
        'Need product documentation?',
      ]);
    });

    testWidgets('certifications are hidden until verified ones exist', (
      tester,
    ) async {
      await _open(tester, '/quality');
      await scrollPageTo(tester, find.text('Need product documentation?'));
      expect(find.text(QualityContent.certTitle), findsNothing);
      expect(find.text(QualityContent.certEmpty), findsNothing);
    });

    testWidgets('verified certifications render when supplied', (tester) async {
      setViewport(tester, _desktop);
      // Test-only sample; NOT a real certificate.
      const sample = Certification(
        name: 'Test Certificate Name',
        issuingBody: 'Test Issuing Body',
        certificateNumber: 'TEST-123',
        validUntil: '31 Dec 2099',
      );
      await tester.pumpWidget(
        buildTestApp(
          location: '/quality',
          overrides: [
            certificationsProvider.overrideWithValue(const [sample]),
          ],
        ).app,
      );
      await tester.pumpAndSettle();
      await scrollPageTo(tester, find.text('Test Certificate Name'));
      expect(find.byKey(const Key('certifications-empty')), findsNothing);
      expect(find.textContaining('Test Issuing Body'), findsOneWidget);
      expect(find.textContaining('TEST-123'), findsOneWidget);
      // No document URL supplied => no download button.
      expect(find.text('View certificate'), findsNothing);
    });
  });

  group('Sustainability page', () {
    testWidgets('renders all sections in order', (tester) async {
      await _open(tester, '/sustainability');
      await _expectSectionsInOrder(tester, [
        SustainabilityContent.introTitle,
        SustainabilityContent.pillarsTitle,
        SustainabilityContent.complianceTitle,
        'Partner with a re-refiner',
      ]);
    });

    testWidgets('impact section is hidden until figures are verified', (
      tester,
    ) async {
      await _open(tester, '/sustainability');
      await scrollPageTo(tester, find.text('Partner with a re-refiner'));
      expect(find.text(SustainabilityContent.impactTitle), findsNothing);
      expect(find.text('—'), findsNothing);
    });
  });
}
