import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../core/constants/whatsapp_config.dart';
import '../../../../core/responsive/responsive.dart';
import '../../../../core/state/site_links_providers.dart';
import '../../../../core/widgets/floating_whatsapp_button.dart';
import '../../../enquiry/domain/enquiry_request.dart';
import '../../../enquiry/presentation/widgets/enquiry_dialog.dart';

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
  const FloatingActionsLayer({
    super.key,
    required this.child,
    this.location = '/',
  });

  final Widget child;

  /// Current page path; on a product page the enquiry form opens as a
  /// quote request with that product preselected.
  final String location;

  /// Product slug from a `/products/<slug>` path, else null.
  static String? productSlugOf(String location) {
    final m = RegExp(r'^/products/([a-z0-9-]+)$').firstMatch(location);
    return m?.group(1);
  }

  /// Below this width the two buttons stack vertically.
  static const double stackBelowWidth = 360;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final layout = FloatingActionsLayout.of(context.breakpoint);
    final whatsApp = ref.watch(whatsAppButtonProvider);
    final open = ref.watch(externalUrlOpenerProvider);

    final whatsAppButton = whatsApp.mode == WhatsAppButtonMode.hidden
        ? null
        : FloatingWhatsAppButton(
            mode: whatsApp.mode,
            uri: whatsApp.uri,
            size: layout.buttonSize,
            onOpen: open,
          );
    final slug = productSlugOf(location);
    final enquiryButton = _EnquiryButton(
      height: layout.buttonSize,
      onPressed: () => showEnquiryDialog(
        context,
        type: slug == null ? RequestType.general : RequestType.quote,
        productSlug: slug,
      ),
    );
    final stacked =
        MediaQuery.sizeOf(context).width < FloatingActionsLayer.stackBelowWidth;

    // The enquiry button sits beside the WhatsApp button (stacked on very
    // narrow screens). Each row counts as one control for the footer gap.
    final actions = <Widget>[
      if (whatsAppButton == null)
        enquiryButton
      else if (stacked) ...[
        enquiryButton,
        whatsAppButton,
      ] else
        Row(
          key: const Key('floating-actions-row'),
          mainAxisSize: MainAxisSize.min,
          children: [
            enquiryButton,
            const SizedBox(width: FloatingActionsLayout.spacing),
            whatsAppButton,
          ],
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

/// "Enquiry / Get a Quote" pill shown beside the WhatsApp button.
class _EnquiryButton extends StatelessWidget {
  const _EnquiryButton({required this.height, required this.onPressed});

  final double height;
  final VoidCallback onPressed;

  static const label = 'Enquiry / Get a Quote';

  @override
  Widget build(BuildContext context) {
    // Same outer footprint as the round button so the two line up.
    return Padding(
      padding: const EdgeInsets.all(FloatingWhatsAppButton.ringWidth),
      child: SizedBox(
        height: height,
        child: FilledButton.icon(
          key: const Key('enquiry-button'),
          onPressed: onPressed,
          icon: const Icon(Icons.request_quote_outlined, size: 20),
          label: const Text(label),
          style: FilledButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            shape: const StadiumBorder(),
            elevation: 4,
            shadowColor: Colors.black54,
          ),
        ),
      ),
    );
  }
}
