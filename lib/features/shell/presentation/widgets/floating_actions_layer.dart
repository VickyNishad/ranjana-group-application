import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../core/constants/whatsapp_config.dart';
import '../../../../core/responsive/responsive.dart';
import '../../../../core/state/site_links_providers.dart';
import '../../../../core/widgets/floating_whatsapp_button.dart';

/// Central sizes and spacing for every floating, viewport-pinned control
/// (WhatsApp today; Back to Top / cookie controls later). New floating
/// controls must be added to [FloatingActionsLayer] so they stack instead
/// of overlapping.
@immutable
class FloatingActionsLayout {
  const FloatingActionsLayout({required this.buttonSize, required this.margin});

  factory FloatingActionsLayout.of(Breakpoint bp) => bp.isMobile
      ? const FloatingActionsLayout(buttonSize: 48, margin: AppSpacing.md)
      : const FloatingActionsLayout(buttonSize: 52, margin: AppSpacing.lg);

  /// Diameter of a round floating button.
  final double buttonSize;

  /// Distance from the right and bottom viewport edges (plus safe area).
  final double margin;

  /// Vertical gap between stacked floating controls.
  static const double spacing = AppSpacing.sm;

  /// Outer size of one control including its focus-ring slot.
  double get footprint => buttonSize + 2 * FloatingWhatsAppButton.ringWidth;

  /// Space the page must leave clear at its very end so the last content
  /// (footer legal links) can scroll above the floating controls.
  double reservedBottom(int count) => count == 0
      ? 0
      : margin + count * footprint + (count - 1) * spacing + AppSpacing.xs;
}

/// Exposes how much bottom space floating controls occupy, so the footer
/// can add matching padding.
class FloatingActionsScope extends InheritedWidget {
  const FloatingActionsScope({
    super.key,
    required this.reservedBottom,
    required super.child,
  });

  final double reservedBottom;

  static double reservedBottomOf(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<FloatingActionsScope>()
          ?.reservedBottom ??
      0;

  @override
  bool updateShouldNotify(FloatingActionsScope old) =>
      old.reservedBottom != reservedBottom;
}

/// Pins floating controls to the bottom-right of the page viewport.
///
/// The page scrolls *inside* [child]; the controls are siblings drawn on
/// top of it, so they never move with page content, add no page height and
/// are unaffected by the header condensing (they are anchored to the
/// bottom edge). Mobile safe-area insets are respected.
class FloatingActionsLayer extends ConsumerWidget {
  const FloatingActionsLayer({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final layout = FloatingActionsLayout.of(context.breakpoint);
    final whatsApp = ref.watch(whatsAppButtonProvider);
    final open = ref.watch(externalUrlOpenerProvider);

    final actions = <Widget>[
      if (whatsApp.mode != WhatsAppButtonMode.hidden)
        FloatingWhatsAppButton(
          mode: whatsApp.mode,
          uri: whatsApp.uri,
          size: layout.buttonSize,
          onOpen: open,
        ),
    ];
    final safe = MediaQuery.viewPaddingOf(context);

    return Stack(
      fit: StackFit.expand,
      children: [
        FloatingActionsScope(
          reservedBottom: layout.reservedBottom(actions.length),
          child: child,
        ),
        if (actions.isNotEmpty)
          Positioned(
            key: const Key('floating-actions'),
            right: layout.margin + safe.right,
            bottom: layout.margin + safe.bottom,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (var i = 0; i < actions.length; i++) ...[
                  if (i > 0)
                    const SizedBox(height: FloatingActionsLayout.spacing),
                  actions[i],
                ],
              ],
            ),
          ),
      ],
    );
  }
}
