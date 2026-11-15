import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ranjana_group/app/theme/app_buttons.dart';
import 'package:ranjana_group/app/theme/app_spacing.dart';
import 'package:ranjana_group/app/theme/app_theme.dart';
import 'package:ranjana_group/core/responsive/responsive.dart';

/// Visual sizes of themed controls match the design tokens.
void main() {
  Future<void> host(WidgetTester tester, Widget child) => tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.forBreakpoint(Breakpoint.laptop),
      home: Scaffold(
        body: Center(child: SizedBox(width: 400, child: child)),
      ),
    ),
  );

  testWidgets('single-line input is ${AppSpacing.inputHeight} px tall', (
    tester,
  ) async {
    await host(
      tester,
      Builder(
        builder: (context) =>
            TextField(key: const Key('f'), style: AppTheme.inputText(context)),
      ),
    );
    expect(
      tester.getSize(find.byKey(const Key('f'))).height,
      closeTo(AppSpacing.inputHeight, 0.5),
    );
  });

  testWidgets('dropdown field and dropdown menu match the input height', (
    tester,
  ) async {
    await host(
      tester,
      Builder(
        builder: (context) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              key: const Key('dd'),
              style: AppTheme.inputText(context),
              items: const [DropdownMenuItem(value: 'a', child: Text('a'))],
              onChanged: (_) {},
            ),
            AppTheme.compactDropdown(
              context,
              const DropdownMenu<String>(
                key: Key('dm'),
                width: 400,
                dropdownMenuEntries: [
                  DropdownMenuEntry(value: 'a', label: 'a'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
    expect(
      tester.getSize(find.byKey(const Key('dd'))).height,
      closeTo(AppSpacing.inputHeight, 2),
    );
    expect(
      tester
          .getSize(
            find.descendant(
              of: find.byKey(const Key('dm')),
              matching: find.byType(TextField),
            ),
          )
          .height,
      closeTo(AppSpacing.inputHeight, 2),
    );
  });

  for (final (name, style, height) in [
    ('small', AppButtons.small, AppSpacing.buttonHeightSm),
    ('default', null, AppSpacing.buttonHeight),
    ('large', AppButtons.large, AppSpacing.buttonHeightLg),
  ]) {
    testWidgets('$name button paints $height px', (tester) async {
      await host(
        tester,
        Align(
          child: FilledButton(
            key: const Key('b'),
            style: style,
            onPressed: () {},
            child: const Text('Request a Quote'),
          ),
        ),
      );
      // Visual surface (excludes the padded touch target).
      final surface = find.descendant(
        of: find.byKey(const Key('b')),
        matching: find.byType(Material),
      );
      expect(tester.getSize(surface.first).height, height);
    });
  }
}
