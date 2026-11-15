import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_motion.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_theme.dart';
import '../../../../core/constants/countries.dart';
import '../../../../core/errors/failure_message.dart';
import '../../../../core/widgets/callout.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../../products/domain/entities/product.dart';
import '../../../products/presentation/providers/product_providers.dart';
import '../../domain/enquiry.dart';
import '../../domain/enquiry_validators.dart';
import '../enquiry_controller.dart';
import 'enquiry_result_view.dart';

/// B2B quotation / bulk purchase enquiry form (India + international).
///
/// DEMO MODE: submissions go to [MockEnquiryRepository] and are NOT sent;
/// the form and result screen say so explicitly.
class EnquiryForm extends ConsumerStatefulWidget {
  const EnquiryForm({super.key, this.initialProductSlug});

  /// Pre-selects a product (from `/contact?product=<slug>`).
  final String? initialProductSlug;

  static const otherProduct = '__other__';
  static const units = [
    'Litres',
    'Kilolitres (KL)',
    'Metric tonnes (MT)',
    'Kilograms',
    'Barrels',
    'Drums',
  ];

  @override
  ConsumerState<EnquiryForm> createState() => _EnquiryFormState();
}

/// Field identifiers, in on-screen order (used to focus the first error).
enum _F {
  contact,
  company,
  email,
  mobile,
  product,
  grade,
  quantity,
  unit,
  packaging,
  delivery,
  message,
  consent,
}

class _EnquiryFormState extends ConsumerState<EnquiryForm> {
  final _formKey = GlobalKey<FormState>();
  final _keys = {
    for (final f in _F.values) f: GlobalKey<FormFieldState<Object?>>(),
  };
  final _focus = {for (final f in _F.values) f: FocusNode()};
  final _text = {
    for (final f in [
      _F.contact,
      _F.company,
      _F.email,
      _F.mobile,
      _F.grade,
      _F.quantity,
      _F.packaging,
      _F.delivery,
      _F.message,
    ])
      f: TextEditingController(),
  };

  Country _country = Countries.india;
  late String? _product = widget.initialProductSlug;
  String? _unit;
  bool _consent = false;
  AutovalidateMode _autovalidate = AutovalidateMode.disabled;

  @override
  void dispose() {
    for (final c in _text.values) {
      c.dispose();
    }
    for (final f in _focus.values) {
      f.dispose();
    }
    super.dispose();
  }

  void _resetForm() {
    for (final c in _text.values) {
      c.clear();
    }
    setState(() {
      _country = Countries.india;
      _product = null;
      _unit = null;
      _consent = false;
      _autovalidate = AutovalidateMode.disabled;
    });
    ref.read(enquiryControllerProvider.notifier).reset();
  }

  void _submit(List<Product> products) {
    final valid = _formKey.currentState!.validate();
    if (!valid) {
      setState(() => _autovalidate = AutovalidateMode.onUserInteraction);
      _focusFirstError();
      return;
    }
    Product? product;
    for (final p in products) {
      if (p.slug == _product) product = p;
    }
    String? opt(_F f) {
      final v = _text[f]!.text.trim();
      return v.isEmpty ? null : v;
    }

    ref
        .read(enquiryControllerProvider.notifier)
        .submit(
          Enquiry(
            contactPerson: _text[_F.contact]!.text.trim(),
            companyName: _text[_F.company]!.text.trim(),
            email: _text[_F.email]!.text.trim(),
            country: _country,
            mobile: _text[_F.mobile]!.text.trim(),
            productSlug: product?.slug,
            productName: product?.name,
            grade: opt(_F.grade),
            quantity: EnquiryValidators.parseQuantity(
              _text[_F.quantity]!.text,
            )!,
            unit: _unit!,
            packaging: opt(_F.packaging),
            deliveryLocation: _text[_F.delivery]!.text.trim(),
            message: opt(_F.message),
          ),
        );
  }

  void _focusFirstError() {
    for (final f in _F.values) {
      final state = _keys[f]!.currentState;
      if (state != null && state.hasError) {
        final ctx = _keys[f]!.currentContext;
        if (ctx != null) {
          Scrollable.ensureVisible(
            ctx,
            alignment: 0.2,
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : AppMotion.medium,
          );
        }
        _focus[f]!.requestFocus();
        return;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(enquiryControllerProvider);
    if (state is EnquirySubmitted) {
      return EnquiryResultView(
        enquiry: state.enquiry,
        submission: state.submission,
        onNewEnquiry: _resetForm,
      );
    }

    final products = ref.watch(productsProvider).value ?? const <Product>[];
    final submitting = state is EnquirySubmitting;
    final text = Theme.of(context).textTheme;

    return LayoutBuilder(
      builder: (context, constraints) {
        final twoCol = constraints.maxWidth >= 560;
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
        const gap = SizedBox(height: AppSpacing.md);

        return Form(
          key: _formKey,
          autovalidateMode: _autovalidate,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const _DemoModeBanner(),
              const SizedBox(height: AppSpacing.lg),
              Text('Your details', style: text.titleLarge),
              const SizedBox(height: AppSpacing.xxs),
              Text('Fields marked * are required.', style: text.bodySmall),
              const SizedBox(height: AppSpacing.md),
              pair(
                _textField(
                  _F.contact,
                  'Contact person *',
                  validator: (v) =>
                      EnquiryValidators.required(v, 'the contact person'),
                  autofill: AutofillHints.name,
                  capitalization: TextCapitalization.words,
                ),
                _textField(
                  _F.company,
                  'Company name *',
                  validator: (v) =>
                      EnquiryValidators.required(v, 'your company name'),
                  autofill: AutofillHints.organizationName,
                  capitalization: TextCapitalization.words,
                ),
              ),
              gap,
              pair(
                _textField(
                  _F.email,
                  'Business email *',
                  validator: EnquiryValidators.email,
                  keyboard: TextInputType.emailAddress,
                  autofill: AutofillHints.email,
                ),
                _CountryPicker(
                  value: _country,
                  onChanged: (c) => setState(() => _country = c),
                ),
              ),
              gap,
              _textField(
                _F.mobile,
                'Mobile number *',
                validator: EnquiryValidators.mobile,
                keyboard: TextInputType.phone,
                autofill: AutofillHints.telephoneNumberNational,
                prefix: '${_country.dialCode} ',
                formatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[\d\s\-()]')),
                ],
                helper: 'Country code is added from the selected country.',
              ),
              const SizedBox(height: AppSpacing.xl),
              Text('Requirement', style: text.titleLarge),
              const SizedBox(height: AppSpacing.md),
              pair(
                _productField(products),
                _textField(
                  _F.grade,
                  'Product grade',
                  helper: _gradeHelper(products),
                ),
              ),
              gap,
              pair(
                _textField(
                  _F.quantity,
                  'Required quantity *',
                  validator: EnquiryValidators.quantity,
                  keyboard: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  formatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[\d.,]')),
                  ],
                ),
                LabeledField(
                  label: 'Unit *',
                  child: DropdownButtonFormField<String>(
                    key: _keys[_F.unit],
                    style: AppTheme.inputText(context),
                    focusNode: _focus[_F.unit],
                    initialValue: _unit,
                    isExpanded: true,
                    items: [
                      for (final u in EnquiryForm.units)
                        DropdownMenuItem(value: u, child: Text(u)),
                    ],
                    validator: (v) =>
                        v == null ? 'Please select a unit.' : null,
                    onChanged: (v) => setState(() => _unit = v),
                  ),
                ),
              ),
              gap,
              pair(
                _textField(
                  _F.packaging,
                  'Packaging requirement',
                  helper: 'e.g. drums, IBC or bulk',
                ),
                _textField(
                  _F.delivery,
                  'Delivery location *',
                  validator: (v) =>
                      EnquiryValidators.required(v, 'the delivery location'),
                  helper: 'City, port or country',
                ),
              ),
              gap,
              _textField(
                _F.message,
                'Message',
                maxLines: 5,
                maxLength: 2000,
                validator: (v) =>
                    EnquiryValidators.maxLength(v, 2000, 'Message'),
                keyboard: TextInputType.multiline,
              ),
              const SizedBox(height: AppSpacing.sm),
              _ConsentField(
                fieldKey: _keys[_F.consent]!,
                focusNode: _focus[_F.consent]!,
                value: _consent,
                onChanged: (v) => setState(() => _consent = v),
              ),
              if (state is EnquiryFailed) ...[
                const SizedBox(height: AppSpacing.md),
                _ErrorBanner(message: userMessageFor(state.failure)),
              ],
              const SizedBox(height: AppSpacing.lg),
              Align(
                alignment: Alignment.centerLeft,
                child: FilledButton(
                  key: const Key('enquiry-submit'),
                  onPressed: submitting ? null : () => _submit(products),
                  child: submitting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.primary,
                            semanticsLabel: 'Submitting',
                          ),
                        )
                      : const Text('Submit Enquiry'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _textField(
    _F field,
    String label, {
    FormFieldValidator<String>? validator,
    TextInputType? keyboard,
    String? autofill,
    String? prefix,
    String? helper,
    int maxLines = 1,
    int? maxLength,
    List<TextInputFormatter>? formatters,
    TextCapitalization capitalization = TextCapitalization.none,
  }) {
    return LabeledField(
      label: label,
      child: TextFormField(
        key: _keys[field],
        style: AppTheme.inputText(context),
        controller: _text[field],
        focusNode: _focus[field],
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
        decoration: InputDecoration(
          prefixText: prefix,
          helperText: helper,
          helperMaxLines: 2,
        ),
      ),
    );
  }

  Widget _productField(List<Product> products) {
    final known =
        _product == EnquiryForm.otherProduct ||
        products.any((p) => p.slug == _product);
    return LabeledField(
      label: 'Product interested in',
      child: DropdownButtonFormField<String>(
        style: AppTheme.inputText(context),
        // Rebuild once products load so a pre-selected slug can be applied.
        key: ValueKey('product-${products.length}'),
        focusNode: _focus[_F.product],
        initialValue: known ? _product : null,
        isExpanded: true,
        items: [
          for (final p in products)
            DropdownMenuItem(
              value: p.slug,
              child: Text(p.name, overflow: TextOverflow.ellipsis),
            ),
          const DropdownMenuItem(
            value: EnquiryForm.otherProduct,
            child: Text('Other / not listed'),
          ),
        ],
        onChanged: (v) => setState(() => _product = v),
      ),
    );
  }

  String? _gradeHelper(List<Product> products) {
    for (final p in products) {
      if (p.slug == _product && p.grades.isNotEmpty) {
        return 'Available: ${p.grades.join(', ')}';
      }
    }
    return null;
  }
}

class _DemoModeBanner extends StatelessWidget {
  const _DemoModeBanner();

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Semantics(
      container: true,
      child: Callout(
        key: const Key('enquiry-demo-banner'),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.info_outline, color: AppColors.noticeText),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                'DEMO MODE — this form is not yet connected to Ranjana Group. '
                'Enquiries submitted here are not sent or stored.',
                style: text.bodyMedium?.copyWith(
                  color: AppColors.noticeText,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CountryPicker extends StatelessWidget {
  const _CountryPicker({required this.value, required this.onChanged});

  final Country value;
  final ValueChanged<Country> onChanged;

  @override
  Widget build(BuildContext context) {
    return LabeledField(
      label: 'Country *',
      child: LayoutBuilder(
        builder: (context, c) => AppTheme.compactDropdown(
          context,
          DropdownMenu<Country>(
            key: const Key('enquiry-country'),
            width: c.maxWidth,
            menuHeight: 320,
            initialSelection: value,
            enableFilter: true,
            requestFocusOnTap: true,
            // Names the arrow toggle button for screen readers.
            trailingIcon: const Icon(
              Icons.arrow_drop_down,
              semanticLabel: 'Show country list',
            ),
            selectedTrailingIcon: const Icon(
              Icons.arrow_drop_up,
              semanticLabel: 'Hide country list',
            ),
            onSelected: (c) {
              if (c != null) onChanged(c);
            },
            dropdownMenuEntries: [
              for (final country in Countries.all)
                DropdownMenuEntry(
                  value: country,
                  label: country.name,
                  trailingIcon: Text(country.dialCode),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ConsentField extends StatelessWidget {
  const _ConsentField({
    required this.fieldKey,
    required this.focusNode,
    required this.value,
    required this.onChanged,
  });

  static const consentLabel =
      'I agree that Ranjana Group may use these details to respond to my '
      'enquiry, as described in the Privacy Policy. Required.';

  final GlobalKey<FormFieldState<Object?>> fieldKey;
  final FocusNode focusNode;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return FormField<bool>(
      key: fieldKey,
      initialValue: value,
      validator: (_) =>
          value ? null : 'Please agree so that we can respond to your enquiry.',
      builder: (field) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // The sentence beside the box is its accessible name.
              Semantics(
                label: consentLabel,
                child: Checkbox(
                  key: const Key('enquiry-consent'),
                  focusNode: focusNode,
                  value: value,
                  isError: field.hasError,
                  onChanged: (v) {
                    onChanged(v ?? false);
                    field.didChange(v);
                  },
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        'I agree that Ranjana Group may use these details to '
                        'respond to my enquiry, as described in the ',
                        style: text.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      InkWell(
                        onTap: () => context.go(AppRoutes.privacy.path),
                        child: Text(
                          'Privacy Policy',
                          style: text.bodySmall?.copyWith(
                            color: AppColors.accentText,
                            decoration: TextDecoration.underline,
                            decorationColor: AppColors.accentText,
                          ),
                        ),
                      ),
                      Text(' *', style: text.bodySmall),
                    ],
                  ),
                ),
              ),
            ],
          ),
          if (field.hasError)
            Padding(
              padding: const EdgeInsets.only(left: 12),
              child: Text(
                field.errorText!,
                style: text.bodySmall?.copyWith(color: AppColors.error),
              ),
            ),
        ],
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.error),
          color: AppColors.white,
        ),
        child: Row(
          children: [
            const Icon(Icons.error_outline, color: AppColors.error),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                message,
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: AppColors.error),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
