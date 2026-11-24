import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/job_application.dart';
import 'resume_picker_stub.dart'
    if (dart.library.js_interop) 'resume_picker_web.dart'
    as impl;

/// Lets the applicant choose a CV file. The file is read into memory only
/// (never uploaded anywhere except inside the application email).
abstract interface class ResumePicker {
  /// The chosen file, or null if the applicant cancelled.
  Future<ResumeFile?> pick();
}

class _PlatformResumePicker implements ResumePicker {
  const _PlatformResumePicker();

  @override
  Future<ResumeFile?> pick() => impl.pickPdf();
}

/// Overridable in tests.
final resumePickerProvider = Provider<ResumePicker>(
  (ref) => const _PlatformResumePicker(),
);
