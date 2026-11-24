import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/responsive/responsive.dart';
import '../../domain/enquiry_request.dart';
import 'unified_enquiry_form.dart';

/// Opens the unified "Enquiry / Get a Quote" form in a dialog (full screen
/// on phones). Closes with the close button, Escape, or a tap outside.
///
/// [type] and [productSlug] preselect the request type and product (e.g. a
/// product page passes its own slug).
Future<void> showEnquiryDialog(
  BuildContext context, {
  RequestType type = RequestType.general,
  String? productSlug,
}) {
  final product = ProductInterest.fromSlug(productSlug);
  final formId = 'dialog-${DateTime.now().microsecondsSinceEpoch}';
  return showDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Close enquiry form',
    builder: (context) {
      final phone = context.breakpoint.isMobile;
      void close() => Navigator.of(context).pop();
      final body = _DialogBody(
        formId: formId,
        type: type,
        product: product,
        onClose: close,
      );
      return phone
          ? Dialog.fullscreen(key: const Key('enquiry-dialog'), child: body)
          : Dialog(
              key: const Key('enquiry-dialog'),
              insetPadding: const EdgeInsets.all(AppSpacing.lg),
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.all(
                  Radius.circular(AppSpacing.radiusLg),
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 680),
                child: body,
              ),
            );
    },
  );
}

class _DialogBody extends StatelessWidget {
  const _DialogBody({
    required this.formId,
    required this.type,
    required this.product,
    required this.onClose,
  });

  final String formId;
  final RequestType type;
  final ProductInterest? product;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final pad = context.breakpoint.isMobile ? AppSpacing.md : AppSpacing.xl;
    return Material(
      color: AppColors.white,
      child: SafeArea(
        child: Stack(
          children: [
            SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(pad, pad, pad, pad),
              child: Padding(
                // Room for the close button beside the heading.
                padding: const EdgeInsets.only(right: AppSpacing.xl),
                child: UnifiedEnquiryForm(
                  formId: formId,
                  initialType: type,
                  initialProduct: product,
                  onClose: onClose,
                ),
              ),
            ),
            Positioned(
              top: AppSpacing.xs,
              right: AppSpacing.xs,
              child: IconButton(
                key: const Key('enquiry-dialog-close'),
                tooltip: 'Close',
                onPressed: onClose,
                icon: const Icon(Icons.close),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
