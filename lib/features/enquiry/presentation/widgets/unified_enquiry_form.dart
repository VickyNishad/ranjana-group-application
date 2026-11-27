import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_theme.dart';
import '../../../../core/constants/company_info.dart';
import '../../../../core/widgets/callout.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../data/enquiry_email_sender.dart';
import '../../domain/enquiry_request.dart';
import '../../domain/enquiry_validators.dart';
import '../enquiry_form_controller.dart';

/// The single "Enquiry / Get a Quote" form, used inline (Contact page,
/// homepage) and in the dialog opened next to the WhatsApp button.
///
/// A request-type selector switches between a General Enquiry (common
/// fields only) and Request a Quote (adds quantity, unit and delivery
/// location). Submitting opens the visitor's email app with a ready-to-send
/// message, or sends it through EmailJS — see [EnquiryFormController].
class UnifiedEnquiryForm extends ConsumerStatefulWidget {
  const UnifiedEnquiryForm({
    super.key,
    required this.formId,
    this.initialType = RequestType.general,
    this.initialProduct,
    this.showHeading = true,
    this.onClose,
  });

  /// Separates the state of different form instances.
  final String formId;
  final RequestType initialType;
  final ProductInterest? initialProduct;
  final bool showHeading;

  /// When shown in a dialog: closes it (shown as "Close" after submitting).
  final VoidCallback? onClose;

  static const heading = 'Enquiry / Get a Quote';
  static const supportingText =
      'Tell us about your requirements. Our team will get back to you '
      'shortly.';
  static const openedTitle = 'Your email app has opened';
  static const failedTitle = 'Your email app could not be opened';
  static const sentTitle = 'Thank you! Your request has been sent';
  static const sendFailedNetwork =
      'We could not send your request. Please check your internet '
      'connection and try again.';
  static const sendFailedRejected =
      'Sorry, your request could not be sent right now. Please try again, '
      'or email us directly at ${CompanyInfo.enquiryEmail}.';

  @override
  ConsumerState<UnifiedEnquiryForm> createState() => _UnifiedEnquiryFormState();
}

enum _F { name, company, email, mobile, message, quantity, delivery }

class _UnifiedEnquiryFormState extends ConsumerState<UnifiedEnquiryForm> {
  final _formKey = GlobalKey<FormState>();
  final _text = {for (final f in _F.values) f: TextEditingController()};
  late RequestType _type = widget.initialType;
  late ProductInterest? _product = widget.initialProduct;
  QuantityUnit? _unit;
  AutovalidateMode _autovalidate = AutovalidateMode.disabled;

  @override
  void dispose() {
    for (final c in _text.values) {
      c.dispose();
    }
    super.dispose();
  }

  String? _v(_F f) {
    final t = _text[f]!.text.trim();
    return t.isEmpty ? null : t;
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      setState(() => _autovalidate = AutovalidateMode.onUserInteraction);
      return;
    }
    final quote = _type == RequestType.quote;
    ref
        .read(enquiryFormControllerProvider(widget.formId).notifier)
        .submit(
          EnquiryRequest(
            type: _type,
            fullName: _v(_F.name)!,
            companyName: _v(_F.company),
            email: _v(_F.email)!,
            mobile: _v(_F.mobile)!,
            product: _product!,
            message: _v(_F.message),
            quantity: quote ? _v(_F.quantity) : null,
            unit: quote ? _unit : null,
            deliveryLocation: quote ? _v(_F.delivery) : null,
          ),
        );
  }

  void _startOver() {
    _formKey.currentState?.reset();
    for (final c in _text.values) {
      c.clear();
    }
    setState(() {
      _type = widget.initialType;
      _product = widget.initialProduct;
      _unit = null;
      _autovalidate = AutovalidateMode.disabled;
    });
    ref.read(enquiryFormControllerProvider(widget.formId).notifier).reset();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(enquiryFormControllerProvider(widget.formId));
    final text = Theme.of(context).textTheme;

    final heading = widget.showHeading
        ? [
            Semantics(
              header: true,
              child: Text(
                UnifiedEnquiryForm.heading,
                style: text.headlineSmall,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              UnifiedEnquiryForm.supportingText,
              style: text.bodyMedium?.copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: AppSpacing.lg),
          ]
        : const <Widget>[];

    final result = switch (state) {
      EnquiryFormSent() => _Result.sent,
      EnquiryFormEmailOpened() => _Result.opened,
      EnquiryFormFailed() => _Result.failed,
      _ => null,
    };
    if (result != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          ...heading,
          _ResultView(
            result: result,
            onNew: _startOver,
            onClose: widget.onClose,
          ),
        ],
      );
    }

    final submitting = state is EnquiryFormSubmitting;
    final templates = ref.watch(enquiryTemplateIdsProvider);
    return Form(
      key: _formKey,
      autovalidateMode: _autovalidate,
      child: LayoutBuilder(
        builder: (context, c) {
          final twoCol = c.maxWidth >= 520;
          Widget pair(Widget a, Widget b) => twoCol
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: a),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(child: b),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    a,
                    const SizedBox(height: AppSpacing.md),
                    b,
                  ],
                );

          final quote = _type == RequestType.quote;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              ...heading,
              _TypeSelector(
                value: _type,
                onChanged: (t) => setState(() => _type = t),
              ),
              const SizedBox(height: AppSpacing.lg),
              pair(
                _field(
                  _F.name,
                  'Full Name *',
                  key: 'enquiry-name',
                  autofill: AutofillHints.name,
                  capitalization: TextCapitalization.words,
                  validator: (v) => EnquiryValidators.required(v, 'your name'),
                ),
                _field(
                  _F.company,
                  'Company Name (optional)',
                  key: 'enquiry-company',
                  autofill: AutofillHints.organizationName,
                  capitalization: TextCapitalization.words,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              pair(
                _field(
                  _F.email,
                  'Email Address *',
                  key: 'enquiry-email',
                  keyboard: TextInputType.emailAddress,
                  autofill: AutofillHints.email,
                  validator: EnquiryValidators.email,
                ),
                _field(
                  _F.mobile,
                  'Mobile Number *',
                  key: 'enquiry-mobile',
                  keyboard: TextInputType.phone,
                  autofill: AutofillHints.telephoneNumber,
                  hint: '+91 98765 43210',
                  validator: EnquiryValidators.contactNumber,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              LabeledField(
                label: 'Product of Interest *',
                child: DropdownButtonFormField<ProductInterest>(
                  key: const Key('enquiry-product'),
                  style: AppTheme.inputText(context),
                  initialValue: _product,
                  isExpanded: true,
                  hint: const Text('Select a product'),
                  items: [
                    for (final p in ProductInterest.values)
                      DropdownMenuItem(
                        value: p,
                        child: Text(p.label, overflow: TextOverflow.ellipsis),
                      ),
                  ],
                  validator: (v) =>
                      v == null ? 'Please select a product.' : null,
                  onChanged: (v) => setState(() => _product = v),
                ),
              ),
              if (quote) ...[
                const SizedBox(height: AppSpacing.md),
                pair(
                  _field(
                    _F.quantity,
                    'Required Quantity *',
                    key: 'enquiry-quantity',
                    keyboard: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    formatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[\d.,]')),
                    ],
                    validator: EnquiryValidators.quantity,
                  ),
                  LabeledField(
                    label: 'Unit of Measurement *',
                    child: DropdownButtonFormField<QuantityUnit>(
                      key: const Key('enquiry-unit'),
                      style: AppTheme.inputText(context),
                      initialValue: _unit,
                      isExpanded: true,
                      hint: const Text('Select unit'),
                      items: [
                        for (final u in QuantityUnit.values)
                          DropdownMenuItem(value: u, child: Text(u.label)),
                      ],
                      validator: (v) =>
                          v == null ? 'Please select a unit.' : null,
                      onChanged: (v) => setState(() => _unit = v),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                _field(
                  _F.delivery,
                  'Delivery Location *',
                  key: 'enquiry-delivery',
                  hint: 'City, port or country',
                  capitalization: TextCapitalization.words,
                  validator: (v) =>
                      EnquiryValidators.required(v, 'the delivery location'),
                ),
              ],
              const SizedBox(height: AppSpacing.md),
              _field(
                _F.message,
                quote
                    ? 'Message / Requirements (optional)'
                    : 'Message / Requirements *',
                key: 'enquiry-message',
                maxLines: 4,
                maxLength: 2000,
                capitalization: TextCapitalization.sentences,
                validator: (v) =>
                    (quote
                        ? null
                        : EnquiryValidators.required(v, 'your message')) ??
                    EnquiryValidators.maxLength(v, 2000, 'Message'),
              ),
              const SizedBox(height: AppSpacing.md),
              if (state case EnquiryFormSendFailed(:final network)) ...[
                Semantics(
                  liveRegion: true,
                  child: Callout(
                    key: const Key('enquiry-send-error'),
                    padding: const EdgeInsets.all(AppSpacing.md),
                    radius: AppSpacing.radiusMd,
                    background: AppColors.error.withValues(alpha: 0.06),
                    accent: AppColors.error,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.error_outline, color: AppColors.error),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(
                            network
                                ? UnifiedEnquiryForm.sendFailedNetwork
                                : UnifiedEnquiryForm.sendFailedRejected,
                            style: text.bodyMedium,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
              ],
              Align(
                alignment: Alignment.centerLeft,
                child: FilledButton.icon(
                  key: const Key('enquiry-submit'),
                  onPressed: submitting ? null : _submit,
                  icon: submitting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.send_outlined, size: 18),
                  label: Text(quote ? 'Request a Quote' : 'Send Enquiry'),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                templates[_type] != null
                    ? 'Your request will be sent directly to our team.'
                    : 'Your email app will open with this message ready to '
                          'send to ${CompanyInfo.enquiryEmail}.',
                key: const Key('enquiry-footnote'),
                style: text.bodySmall?.copyWith(color: AppColors.textMuted),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _field(
    _F field,
    String label, {
    required String key,
    String? Function(String?)? validator,
    TextInputType? keyboard,
    String? autofill,
    String? hint,
    int maxLines = 1,
    int? maxLength,
    List<TextInputFormatter>? formatters,
    TextCapitalization capitalization = TextCapitalization.none,
  }) {
    return LabeledField(
      label: label,
      child: TextFormField(
        key: Key(key),
        style: AppTheme.inputText(context),
        controller: _text[field],
        validator: validator,
        keyboardType: keyboard,
        textCapitalization: capitalization,
        inputFormatters: formatters,
        autofillHints: autofill == null ? null : [autofill],
        maxLines: maxLines,
        minLines: maxLines > 1 ? 3 : null,
        maxLength: maxLength,
        textInputAction: maxLines > 1
            ? TextInputAction.newline
            : TextInputAction.next,
        decoration: InputDecoration(hintText: hint),
      ),
    );
  }
}

/// "General Enquiry | Request a Quote" toggle.
class _TypeSelector extends StatelessWidget {
  const _TypeSelector({required this.value, required this.onChanged});

  final RequestType value;
  final ValueChanged<RequestType> onChanged;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: 'Request type',
      child: SizedBox(
        width: double.infinity,
        child: SegmentedButton<RequestType>(
          key: const Key('enquiry-type'),
          showSelectedIcon: false,
          segments: [
            for (final t in RequestType.values)
              ButtonSegment(
                value: t,
                label: Text(t.label, key: Key('enquiry-type-${t.name}')),
                icon: Icon(
                  t == RequestType.quote
                      ? Icons.request_quote_outlined
                      : Icons.chat_bubble_outline,
                  size: 18,
                ),
              ),
          ],
          selected: {value},
          onSelectionChanged: (s) => onChanged(s.first),
          style: SegmentedButton.styleFrom(
            selectedBackgroundColor: AppColors.primary,
            selectedForegroundColor: AppColors.white,
            foregroundColor: AppColors.textPrimary,
            side: const BorderSide(color: AppColors.border),
          ),
        ),
      ),
    );
  }
}

enum _Result { sent, opened, failed }

/// Honest outcome: sent through EmailJS (confirmed), the email app opened
/// (visitor still presses Send), or it could not be opened (with the
/// address to write to directly).
class _ResultView extends StatelessWidget {
  const _ResultView({
    required this.result,
    required this.onNew,
    required this.onClose,
  });

  final _Result result;
  final VoidCallback onNew;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    const email = CompanyInfo.enquiryEmail;
    final ok = result != _Result.failed;
    final (title, body, icon) = switch (result) {
      _Result.sent => (
        UnifiedEnquiryForm.sentTitle,
        'Our team has received your request and will get back to you '
            'shortly.',
        Icons.check_circle_outline,
      ),
      _Result.opened => (
        UnifiedEnquiryForm.openedTitle,
        'Your request is ready in your email app, addressed to $email. '
            'Please press Send there to complete it. If nothing opened, '
            'email us directly at $email.',
        Icons.mark_email_read_outlined,
      ),
      _Result.failed => (
        UnifiedEnquiryForm.failedTitle,
        'Please email your requirements directly to $email, or message us '
            'on WhatsApp. We will get back to you shortly.',
        Icons.error_outline,
      ),
    };
    return Semantics(
      liveRegion: true,
      container: true,
      child: Column(
        key: const Key('enquiry-result'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Callout(
            padding: const EdgeInsets.all(AppSpacing.lg),
            radius: AppSpacing.radiusMd,
            background: ok
                ? AppColors.success.withValues(alpha: 0.06)
                : AppColors.error.withValues(alpha: 0.06),
            accent: ok ? AppColors.success : AppColors.error,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, color: ok ? AppColors.success : AppColors.error),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: text.titleMedium),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        body,
                        style: text.bodyMedium?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              OutlinedButton(
                key: const Key('enquiry-new'),
                onPressed: onNew,
                child: const Text('Start a new request'),
              ),
              if (onClose != null)
                FilledButton(onPressed: onClose, child: const Text('Close')),
            ],
          ),
        ],
      ),
    );
  }
}
