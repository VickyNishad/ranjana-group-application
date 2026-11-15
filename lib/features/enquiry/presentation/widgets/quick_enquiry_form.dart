import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_motion.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_theme.dart';
import '../../../../core/errors/failure_message.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../domain/enquiry_validators.dart';
import '../../domain/quick_enquiry.dart';
import '../quick_enquiry_controller.dart';

/// Homepage enquiry form: Name, Contact, Email, Message.
///
/// DEMO MODE: submissions are not sent anywhere; the success state says so
/// explicitly. Submission goes through [EnquiryRepository] so a real
/// backend/email/CRM can be connected without UI changes.
class QuickEnquiryForm extends ConsumerStatefulWidget {
  const QuickEnquiryForm({super.key});

  static const demoSentTitle = 'Demo mode — your message was NOT sent';
  static const submitLabel = 'Send Enquiry';

  @override
  ConsumerState<QuickEnquiryForm> createState() => _QuickEnquiryFormState();
}

enum _Field { name, contact, email, message }

class _QuickEnquiryFormState extends ConsumerState<QuickEnquiryForm> {
  final _formKey = GlobalKey<FormState>();
  final _keys = {
    for (final f in _Field.values) f: GlobalKey<FormFieldState<String>>(),
  };
  final _focus = {for (final f in _Field.values) f: FocusNode()};
  final _text = {for (final f in _Field.values) f: TextEditingController()};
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

  void _submit() {
    if (ref.read(quickEnquiryControllerProvider) is QuickEnquirySubmitting) {
      return; // duplicate submission guard (also: button disabled)
    }
    if (!_formKey.currentState!.validate()) {
      setState(() => _autovalidate = AutovalidateMode.onUserInteraction);
      _focusFirstError();
      return;
    }
    ref
        .read(quickEnquiryControllerProvider.notifier)
        .submit(
          QuickEnquiry(
            name: _text[_Field.name]!.text.trim(),
            contact: _text[_Field.contact]!.text.trim(),
            email: _text[_Field.email]!.text.trim(),
            message: _text[_Field.message]!.text.trim(),
          ),
        );
  }

  void _focusFirstError() {
    for (final f in _Field.values) {
      if (_keys[f]!.currentState?.hasError ?? false) {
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

  void _reset() {
    for (final c in _text.values) {
      c.clear();
    }
    setState(() => _autovalidate = AutovalidateMode.disabled);
    ref.read(quickEnquiryControllerProvider.notifier).reset();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(quickEnquiryControllerProvider);
    if (state is QuickEnquirySent) {
      return _SentView(
        delivered: state.submission.delivered,
        onSendAnother: _reset,
      );
    }
    final submitting = state is QuickEnquirySubmitting;
    final text = Theme.of(context).textTheme;

    return Form(
      key: _formKey,
      autovalidateMode: _autovalidate,
      child: AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('All fields are required.', style: text.bodySmall),
            const SizedBox(height: AppSpacing.md),
            _field(
              _Field.name,
              'Name',
              validator: (v) =>
                  EnquiryValidators.required(v, 'your name') ??
                  EnquiryValidators.maxLength(v, 100, 'Name'),
              autofill: AutofillHints.name,
              capitalization: TextCapitalization.words,
            ),
            const SizedBox(height: AppSpacing.md),
            _field(
              _Field.contact,
              'Contact number',
              validator: EnquiryValidators.contactNumber,
              keyboard: TextInputType.phone,
              autofill: AutofillHints.telephoneNumber,
              helper: 'Include the country code, e.g. +91 98765 43210',
              formatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[\d\s\-()+]')),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            _field(
              _Field.email,
              'Email',
              validator: EnquiryValidators.email,
              keyboard: TextInputType.emailAddress,
              autofill: AutofillHints.email,
            ),
            const SizedBox(height: AppSpacing.md),
            _field(
              _Field.message,
              'Message',
              validator: (v) =>
                  EnquiryValidators.required(v, 'a message') ??
                  EnquiryValidators.maxLength(v, 2000, 'Message'),
              keyboard: TextInputType.multiline,
              maxLines: 5,
              maxLength: 2000,
            ),
            const SizedBox(height: AppSpacing.xs),
            _PrivacyNotice(text: text),
            if (state is QuickEnquiryFailed) ...[
              const SizedBox(height: AppSpacing.md),
              _ErrorBanner(
                message: userMessageFor(state.failure),
                onRetry: () =>
                    ref.read(quickEnquiryControllerProvider.notifier).retry(),
              ),
            ],
            const SizedBox(height: AppSpacing.lg),
            Align(
              alignment: Alignment.centerLeft,
              child: FilledButton(
                key: const Key('quick-enquiry-submit'),
                onPressed: submitting ? null : _submit,
                child: submitting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.primary,
                          semanticsLabel: 'Sending enquiry',
                        ),
                      )
                    : const Text(QuickEnquiryForm.submitLabel),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _field(
    _Field field,
    String label, {
    FormFieldValidator<String>? validator,
    TextInputType? keyboard,
    String? autofill,
    String? helper,
    int maxLines = 1,
    int? maxLength,
    List<TextInputFormatter>? formatters,
    TextCapitalization capitalization = TextCapitalization.none,
  }) {
    final isLast = field == _Field.message;
    return LabeledField(
      label: label,
      child: TextFormField(
        key: _keys[field],
        style: AppTheme.inputText(context),
        controller: _text[field],
        focusNode: _focus[field],
        validator: validator,
        keyboardType: keyboard,
        inputFormatters: formatters,
        textCapitalization: capitalization,
        autofillHints: autofill == null ? null : [autofill],
        maxLines: maxLines,
        minLines: maxLines > 1 ? 4 : null,
        maxLength: maxLength,
        textInputAction: isLast
            ? TextInputAction.newline
            : TextInputAction.next,
        onFieldSubmitted: isLast
            ? null
            : (_) => _focus[_Field.values[field.index + 1]]!.requestFocus(),
        decoration: InputDecoration(helperText: helper, helperMaxLines: 2),
      ),
    );
  }
}

class _PrivacyNotice extends StatelessWidget {
  const _PrivacyNotice({required this.text});
  final TextTheme text;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          'Your details are used only to respond to your enquiry. See our ',
          style: text.bodySmall,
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
        Text('.', style: text.bodySmall),
      ],
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Semantics(
      liveRegion: true,
      container: true,
      child: Container(
        key: const Key('quick-enquiry-error'),
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.white,
          border: Border.all(color: AppColors.error),
          borderRadius: const BorderRadius.all(
            Radius.circular(AppSpacing.radiusSm),
          ),
        ),
        child: Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.xs,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline, color: AppColors.error),
                const SizedBox(width: AppSpacing.xs),
                Flexible(
                  child: Text(
                    message,
                    style: text.bodyMedium?.copyWith(color: AppColors.error),
                  ),
                ),
              ],
            ),
            TextButton(onPressed: onRetry, child: const Text('Try again')),
          ],
        ),
      ),
    );
  }
}

class _SentView extends StatelessWidget {
  const _SentView({required this.delivered, required this.onSendAnother});

  final bool delivered;
  final VoidCallback onSendAnother;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Semantics(
      liveRegion: true,
      container: true,
      child: Column(
        key: const Key('quick-enquiry-result'),
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: delivered ? AppColors.white : AppColors.noticeBg,
              borderRadius: const BorderRadius.all(
                Radius.circular(AppSpacing.radiusMd),
              ),
              border: Border.all(
                color: delivered ? AppColors.success : AppColors.accent,
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  delivered ? Icons.check_circle_outline : Icons.info_outline,
                  size: 24,
                  color: delivered ? AppColors.success : AppColors.noticeText,
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Semantics(
                        container: true,
                        header: true,
                        child: Text(
                          delivered
                              ? 'Thank you — we have received your message'
                              : QuickEnquiryForm.demoSentTitle,
                          style: text.titleLarge?.copyWith(
                            color: delivered
                                ? AppColors.primary
                                : AppColors.noticeText,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        delivered
                            ? 'Our team will get back to you shortly.'
                            : 'This website is not yet connected to an '
                                  'enquiry system. Your message was NOT sent '
                                  'to Ranjana Group and has NOT been stored. '
                                  'Please contact Ranjana Group directly.',
                        style: text.bodyMedium?.copyWith(
                          color: delivered
                              ? AppColors.textSecondary
                              : AppColors.noticeText,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          OutlinedButton(
            onPressed: onSendAnother,
            child: const Text('Send another message'),
          ),
        ],
      ),
    );
  }
}
