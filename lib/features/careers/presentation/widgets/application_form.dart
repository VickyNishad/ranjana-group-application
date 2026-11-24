import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_theme.dart';
import '../../../../core/constants/app_config.dart';
import '../../../../core/constants/emailjs_config.dart';
import '../../../../core/responsive/responsive.dart';
import '../../../../core/widgets/callout.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../data/job_openings.dart';
import '../../data/resume_picker.dart';
import '../../domain/job_application.dart';
import '../../domain/job_opening.dart';
import '../application_controller.dart';

/// Opens the careers application form in a dialog (full screen on phones).
/// [job] preselects that position; null means "General Application".
/// Closes with the close button, Escape, or a tap outside.
Future<void> showApplicationDialog(BuildContext context, {JobOpening? job}) {
  final formId = 'application-${DateTime.now().microsecondsSinceEpoch}';
  return showDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Close application form',
    builder: (context) {
      void close() => Navigator.of(context).pop();
      final body = _DialogBody(formId: formId, job: job, onClose: close);
      return context.breakpoint.isMobile
          ? Dialog.fullscreen(key: const Key('application-dialog'), child: body)
          : Dialog(
              key: const Key('application-dialog'),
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
    required this.job,
    required this.onClose,
  });

  final String formId;
  final JobOpening? job;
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
              padding: EdgeInsets.all(pad),
              child: Padding(
                padding: const EdgeInsets.only(right: AppSpacing.xl),
                child: ApplicationForm(
                  formId: formId,
                  job: job,
                  onClose: onClose,
                ),
              ),
            ),
            Positioned(
              top: AppSpacing.xs,
              right: AppSpacing.xs,
              child: IconButton(
                key: const Key('application-dialog-close'),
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

/// The one careers application form: used for a specific opening and for
/// "Submit Your Profile" (General Application). Sends by email through
/// [applicationControllerProvider]; nothing is stored.
class ApplicationForm extends ConsumerStatefulWidget {
  const ApplicationForm({
    super.key,
    required this.formId,
    this.job,
    this.onClose,
  });

  final String formId;
  final JobOpening? job;
  final VoidCallback? onClose;

  static const heading = 'Apply to Ranjana Group';
  static const sentTitle = 'Application sent';
  static const consentText =
      'I agree that Ranjana Group of Industries may use the information and '
      'CV I submit for recruitment purposes.';

  @override
  ConsumerState<ApplicationForm> createState() => _ApplicationFormState();
}

enum _F { name, email, mobile, location, experience, note, honeypot }

class _ApplicationFormState extends ConsumerState<ApplicationForm> {
  final _formKey = GlobalKey<FormState>();
  final _text = {for (final f in _F.values) f: TextEditingController()};
  late String _position = widget.job?.title ?? generalApplication;
  ResumeFile? _resume;
  String? _resumeError;
  bool _consent = false;
  bool _consentError = false;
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

  Future<void> _pickResume() async {
    final file = await ref.read(resumePickerProvider).pick();
    if (!mounted || file == null) return;
    final error = ApplicationValidators.resume(
      file,
      maxBytes: EmailJsConfig.maxResumeBytes,
    );
    setState(() {
      _resume = error == null ? file : null;
      _resumeError = error;
    });
  }

  void _submit() {
    final fieldsOk = _formKey.currentState?.validate() ?? false;
    final resumeError = ApplicationValidators.resume(
      _resume,
      maxBytes: EmailJsConfig.maxResumeBytes,
    );
    setState(() {
      _resumeError = resumeError;
      _consentError = !_consent;
      _autovalidate = AutovalidateMode.onUserInteraction;
    });
    if (!fieldsOk || resumeError != null || !_consent) return;
    final jobs = ref.read(jobOpeningsProvider);
    String? slug;
    for (final j in jobs) {
      if (j.title == _position) slug = j.slug;
    }
    ref
        .read(applicationControllerProvider(widget.formId).notifier)
        .submit(
          JobApplication(
            position: _position,
            jobSlug: slug,
            fullName: _v(_F.name)!,
            email: _v(_F.email)!,
            mobile: _v(_F.mobile)!,
            currentLocation: _v(_F.location),
            experience: _v(_F.experience),
            coverNote: _v(_F.note),
            resume: _resume!,
          ),
          honeypot: _text[_F.honeypot]!.text,
        );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(applicationControllerProvider(widget.formId));
    final text = Theme.of(context).textTheme;
    final jobs = ref.watch(jobOpeningsProvider);

    final heading = [
      Semantics(
        header: true,
        child: Text(ApplicationForm.heading, style: text.headlineSmall),
      ),
      const SizedBox(height: AppSpacing.xs),
      Text(
        'Fields marked * are required. Your details are sent to our '
        'recruitment team by email and are not stored on this website.',
        style: text.bodyMedium?.copyWith(color: AppColors.textSecondary),
      ),
      const SizedBox(height: AppSpacing.lg),
    ];

    if (state is ApplicationSent) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          ...heading,
          _SentView(position: state.position, onClose: widget.onClose),
        ],
      );
    }

    final sending = state is ApplicationSending;
    final positions = [
      generalApplication,
      for (final j in jobs) j.title,
      // A job opened from a link that is no longer listed stays selectable.
      if (widget.job != null && !jobs.any((j) => j.title == widget.job!.title))
        widget.job!.title,
    ];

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

          return AbsorbPointer(
            absorbing: sending,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                ...heading,
                LabeledField(
                  label: 'Position applied for *',
                  child: DropdownButtonFormField<String>(
                    key: const Key('application-position'),
                    initialValue: _position,
                    isExpanded: true,
                    style: AppTheme.inputText(context),
                    items: [
                      for (final p in positions)
                        DropdownMenuItem(
                          value: p,
                          child: Text(p, overflow: TextOverflow.ellipsis),
                        ),
                    ],
                    onChanged: (v) =>
                        setState(() => _position = v ?? generalApplication),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                pair(
                  _field(
                    _F.name,
                    'Full name *',
                    key: 'application-name',
                    autofill: AutofillHints.name,
                    capitalization: TextCapitalization.words,
                    validator: ApplicationValidators.fullName,
                  ),
                  _field(
                    _F.email,
                    'Email address *',
                    key: 'application-email',
                    autofill: AutofillHints.email,
                    keyboard: TextInputType.emailAddress,
                    validator: ApplicationValidators.email,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                pair(
                  _field(
                    _F.mobile,
                    'Mobile number *',
                    key: 'application-mobile',
                    autofill: AutofillHints.telephoneNumber,
                    keyboard: TextInputType.phone,
                    hint: '+91 98765 43210',
                    validator: ApplicationValidators.mobile,
                  ),
                  _field(
                    _F.location,
                    'Current location (optional)',
                    key: 'application-location',
                    autofill: AutofillHints.addressCity,
                    capitalization: TextCapitalization.words,
                    validator: (v) =>
                        ApplicationValidators.optional(v, 100, 'Location'),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                _field(
                  _F.experience,
                  'Total experience (optional)',
                  key: 'application-experience',
                  hint: 'e.g. 3 years in lubricant manufacturing',
                  validator: (v) =>
                      ApplicationValidators.optional(v, 100, 'Experience'),
                ),
                const SizedBox(height: AppSpacing.md),
                _field(
                  _F.note,
                  'Cover note (optional)',
                  key: 'application-note',
                  maxLines: 5,
                  maxLength: 1500,
                  capitalization: TextCapitalization.sentences,
                ),
                const SizedBox(height: AppSpacing.sm),
                _ResumeField(
                  file: _resume,
                  error: _resumeError,
                  maxBytes: EmailJsConfig.maxResumeBytes,
                  onPick: _pickResume,
                ),
                const SizedBox(height: AppSpacing.md),
                _ConsentField(
                  value: _consent,
                  showError: _consentError,
                  onChanged: (v) => setState(() {
                    _consent = v;
                    if (v) _consentError = false;
                  }),
                ),
                // Honeypot: invisible to people and screen readers, not
                // focusable; automated form fillers tend to fill it.
                Offstage(
                  child: ExcludeSemantics(
                    child: ExcludeFocus(
                      child: TextField(
                        key: const Key('application-website'),
                        controller: _text[_F.honeypot],
                      ),
                    ),
                  ),
                ),
                if (state is ApplicationFailed) ...[
                  const SizedBox(height: AppSpacing.lg),
                  _ErrorBanner(reason: state.reason),
                ],
                const SizedBox(height: AppSpacing.lg),
                Align(
                  alignment: Alignment.centerLeft,
                  child: FilledButton.icon(
                    key: const Key('application-submit'),
                    onPressed: sending ? null : _submit,
                    icon: sending
                        ? const SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.primary,
                            ),
                          )
                        : const Icon(Icons.send_outlined, size: 18),
                    label: Text(
                      sending
                          ? 'Sending application…'
                          : state is ApplicationFailed
                          ? 'Try again'
                          : 'Submit application',
                    ),
                  ),
                ),
              ],
            ),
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
    TextCapitalization capitalization = TextCapitalization.none,
  }) {
    return LabeledField(
      label: label,
      child: TextFormField(
        key: Key(key),
        style: AppTheme.inputText(context),
        controller: _text[field],
        validator: validator,
        keyboardType: maxLines > 1 ? TextInputType.multiline : keyboard,
        textCapitalization: capitalization,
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

/// CV upload: button, chosen file name and size, and its error.
class _ResumeField extends StatelessWidget {
  const _ResumeField({
    required this.file,
    required this.error,
    required this.maxBytes,
    required this.onPick,
  });

  final ResumeFile? file;
  final String? error;
  final int maxBytes;
  final VoidCallback onPick;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final f = file;
    return LabeledField(
      label: 'CV / Resume (PDF, max ${formatFileSize(maxBytes)}) *',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(
              border: Border.all(
                color: error != null ? AppColors.error : AppColors.inputBorder,
              ),
              borderRadius: const BorderRadius.all(
                Radius.circular(AppSpacing.radiusSm),
              ),
            ),
            child: Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              children: [
                OutlinedButton.icon(
                  key: const Key('application-resume'),
                  onPressed: onPick,
                  icon: const Icon(Icons.upload_file_outlined, size: 18),
                  label: Text(f == null ? 'Choose PDF file' : 'Change file'),
                ),
                if (f != null)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.picture_as_pdf_outlined,
                        size: 18,
                        color: AppColors.accentText,
                      ),
                      const SizedBox(width: AppSpacing.xxs),
                      Flexible(
                        child: Text(
                          '${f.name} (${f.sizeLabel})',
                          key: const Key('application-resume-name'),
                          overflow: TextOverflow.ellipsis,
                          style: text.bodyMedium,
                        ),
                      ),
                    ],
                  )
                else
                  Text(
                    'No file chosen',
                    style: text.bodyMedium?.copyWith(
                      color: AppColors.textMuted,
                    ),
                  ),
              ],
            ),
          ),
          if (error != null)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xxs, left: 12),
              child: Text(
                error!,
                key: const Key('application-resume-error'),
                style: text.bodySmall?.copyWith(color: AppColors.error),
              ),
            ),
        ],
      ),
    );
  }
}

class _ConsentField extends StatelessWidget {
  const _ConsentField({
    required this.value,
    required this.showError,
    required this.onChanged,
  });

  final bool value;
  final bool showError;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        MergeSemantics(
          child: CheckboxListTile(
            key: const Key('application-consent'),
            value: value,
            onChanged: (v) => onChanged(v ?? false),
            controlAffinity: ListTileControlAffinity.leading,
            contentPadding: EdgeInsets.zero,
            isError: showError,
            title: Text(
              '${ApplicationForm.consentText} *',
              style: text.bodyMedium,
            ),
          ),
        ),
        if (showError)
          Padding(
            padding: const EdgeInsets.only(left: 12),
            child: Text(
              'Please give your consent so we can consider your application.',
              key: const Key('application-consent-error'),
              style: text.bodySmall?.copyWith(color: AppColors.error),
            ),
          ),
      ],
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.reason});

  final ApplicationFailure reason;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final (title, body) = switch (reason) {
      ApplicationFailure.notConfigured => (
        'Online applications are not available yet',
        'We could not send your application because online applications are '
            'still being set up. Please try again later. Your details are '
            'still filled in.',
      ),
      ApplicationFailure.network => (
        'Your application was not sent',
        'We could not reach the email service. Please check your internet '
            'connection and press "Try again". Your details are still filled '
            'in.',
      ),
      ApplicationFailure.rejected => (
        'Your application was not sent',
        'The email service could not accept your application right now. '
            'Please try again in a few minutes. Your details are still filled '
            'in.',
      ),
      ApplicationFailure.throttled => (
        'Please wait a moment',
        'An application was just sent from this browser. Please wait a '
            'minute before sending another one.',
      ),
    };
    final devNote =
        reason == ApplicationFailure.notConfigured && AppConfig.isPreviewBuild
        ? 'Developer: EmailJS is not configured (missing '
              '${EmailJsConfig.missing.join(', ')}). See '
              'docs/careers-emailjs-setup.md.'
        : null;
    return Semantics(
      liveRegion: true,
      container: true,
      child: Callout(
        key: const Key('application-error'),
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: text.titleSmall),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    body,
                    style: text.bodyMedium?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  if (devNote != null) ...[
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      devNote,
                      key: const Key('application-dev-note'),
                      style: text.bodySmall?.copyWith(
                        color: AppColors.noticeText,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SentView extends StatelessWidget {
  const _SentView({required this.position, required this.onClose});

  final String position;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Semantics(
      liveRegion: true,
      container: true,
      child: Column(
        key: const Key('application-sent'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Callout(
            padding: const EdgeInsets.all(AppSpacing.lg),
            radius: AppSpacing.radiusMd,
            background: AppColors.success.withValues(alpha: 0.06),
            accent: AppColors.success,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.mark_email_read_outlined,
                  color: AppColors.success,
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(ApplicationForm.sentTitle, style: text.titleMedium),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        'Thank you. Your application for "$position" has '
                        'been sent to our recruitment team. If your profile '
                        'matches our requirements, we will contact you by '
                        'email or phone.',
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
          if (onClose != null) ...[
            const SizedBox(height: AppSpacing.lg),
            Align(
              alignment: Alignment.centerLeft,
              child: FilledButton(
                key: const Key('application-close'),
                onPressed: onClose,
                child: const Text('Close'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
