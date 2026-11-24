import 'dart:ui' show ImageFilter;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ranjana_group/app/theme/app_colors.dart';
import 'package:ranjana_group/app/theme/app_effects.dart';
import 'package:ranjana_group/app/theme/app_motion.dart';
import 'package:ranjana_group/app/theme/app_theme.dart';
import 'package:ranjana_group/core/constants/site_images.dart';
import 'package:ranjana_group/core/responsive/responsive.dart';
import 'package:ranjana_group/core/utils/color_contrast.dart';
import 'package:ranjana_group/core/widgets/glass_surface.dart';
import 'package:ranjana_group/core/widgets/hover_zoom.dart';
import 'package:ranjana_group/core/widgets/site_image_view.dart';
import 'package:ranjana_group/core/widgets/site_section.dart';

const _testGradient = LinearGradient(
  colors: [AppColors.white, AppColors.surfaceMuted],
);

Widget _host(Widget child, {bool reduceMotion = false}) => MaterialApp(
  theme: AppTheme.forBreakpoint(Breakpoint.laptop),
  home: MediaQuery(
    data: MediaQueryData(
      size: const Size(1280, 900),
      disableAnimations: reduceMotion,
    ),
    child: Scaffold(body: Center(child: child)),
  ),
);

void main() {
  group('flat orange buttons keep the navy label readable', () {
    for (final (name, colors) in [
      ('rest', [AppColors.accent]),
      ('hover / pressed', [AppColors.accentPressed]),
    ]) {
      test('$name: navy label ≥ 4.5:1', () {
        for (final c in colors) {
          expect(
            contrastRatio(AppColors.primary, c),
            greaterThanOrEqualTo(WcagAA.normalText),
            reason: '$name stop $c',
          );
        }
      });
    }
  });

  testWidgets('GlassSurface blurs by default and can be tint-only', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(const GlassSurface(child: SizedBox(width: 100, height: 40))),
    );
    final f = tester.widget<BackdropFilter>(find.byType(BackdropFilter));
    expect(
      f.filter,
      ImageFilter.blur(
        sigmaX: AppEffects.glassBlur,
        sigmaY: AppEffects.glassBlur,
      ),
    );

    await tester.pumpWidget(
      _host(
        const GlassSurface(
          blur: false,
          child: SizedBox(width: 100, height: 40),
        ),
      ),
    );
    expect(find.byType(BackdropFilter), findsNothing);
  });

  group('HoverZoom', () {
    double scale(WidgetTester t) =>
        t.widget<AnimatedScale>(find.byType(AnimatedScale)).scale;

    testWidgets('zooms while hovered, clipped', (tester) async {
      await tester.pumpWidget(
        _host(const HoverZoom(child: SizedBox(width: 200, height: 120))),
      );
      expect(scale(tester), 1);
      expect(find.byType(ClipRect), findsWidgets);
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: Offset.zero);
      await mouse.moveTo(tester.getCenter(find.byType(HoverZoom)));
      await tester.pump();
      expect(scale(tester), AppMotion.hoverZoomScale);
    });

    testWidgets('can be driven by a parent', (tester) async {
      await tester.pumpWidget(
        _host(const HoverZoom(active: true, child: SizedBox(width: 10))),
      );
      expect(scale(tester), AppMotion.hoverZoomScale);
    });

    testWidgets('imageOnly: the photo zooms, the SAMPLE tag stays fixed', (
      tester,
    ) async {
      Future<void> pump(bool active) => tester.pumpWidget(
        _host(
          SizedBox(
            width: 300,
            child: HoverZoom(
              active: active,
              imageOnly: true,
              child: const SiteImageView(
                semanticLabel: 'x',
                image: SiteImages.storageTanks,
              ),
            ),
          ),
        ),
      );
      await pump(false);
      final tagBefore = tester.getRect(find.text(SiteImageView.sampleTag));
      await pump(true);
      await tester.pumpAndSettle();
      final photoScale = tester
          .widget<AnimatedScale>(
            find.descendant(
              of: find.byType(SiteImageView),
              matching: find.byType(AnimatedScale),
            ),
          )
          .scale;
      expect(photoScale, AppMotion.hoverZoomScale);
      expect(tester.getRect(find.text(SiteImageView.sampleTag)), tagBefore);
    });

    testWidgets('no zoom with reduced motion', (tester) async {
      await tester.pumpWidget(
        _host(
          const HoverZoom(active: true, child: SizedBox(width: 10)),
          reduceMotion: true,
        ),
      );
      expect(scale(tester), 1);
    });
  });

  group('SiteSection backgrounds', () {
    testWidgets('photo background forces the dark tone with an overlay', (
      tester,
    ) async {
      late SectionTone seen;
      await tester.pumpWidget(
        _host(
          SiteSection(
            reveal: false,
            backgroundImage: SiteImages.refinery,
            child: Builder(
              builder: (context) {
                seen = SectionTone.of(context);
                return const Text('content');
              },
            ),
          ),
        ),
      );
      expect(seen, SectionTone.navy);
      expect(
        find.byWidgetPredicate(
          (w) =>
              w is DecoratedBox &&
              (w.decoration as BoxDecoration).gradient ==
                  AppEffects.bandOverlay,
        ),
        findsOneWidget,
      );
      expect(find.byType(Image), findsOneWidget);
    });

    testWidgets('gradient background keeps the requested tone', (tester) async {
      late SectionTone seen;
      await tester.pumpWidget(
        _host(
          SiteSection(
            reveal: false,
            tone: SectionTone.grey,
            gradient: _testGradient,
            child: Builder(
              builder: (context) {
                seen = SectionTone.of(context);
                return const SizedBox(height: 10);
              },
            ),
          ),
        ),
      );
      expect(seen, SectionTone.grey);
      expect(
        find.byWidgetPredicate(
          (w) =>
              w is DecoratedBox &&
              (w.decoration as BoxDecoration).gradient == _testGradient,
        ),
        findsOneWidget,
      );
    });
  });
}
