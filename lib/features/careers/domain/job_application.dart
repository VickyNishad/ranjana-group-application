import 'dart:convert';
import 'dart:typed_data';

import '../../enquiry/domain/enquiry_validators.dart';

/// Position value for applications not tied to a published opening.
const generalApplication = 'General Application';

/// A CV picked by the applicant (kept in memory only, never stored).
class ResumeFile {
  const ResumeFile({required this.name, required this.bytes});

  final String name;
  final Uint8List bytes;

  int get size => bytes.length;

  /// e.g. '245 KB' or '1.2 MB'.
  String get sizeLabel => formatFileSize(size);

  /// `data:application/pdf;base64,...` — the format EmailJS variable
  /// attachments accept.
  String get dataUrl => 'data:application/pdf;base64,${base64Encode(bytes)}';
}

String formatFileSize(int bytes) {
  if (bytes < 1024) return '$bytes B';
  if (bytes < 1024 * 1024) return '${(bytes / 1024).round()} KB';
  return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
}

/// Everything the applicant submits. Sent once by email, never persisted.
class JobApplication {
  const JobApplication({
    required this.position,
    required this.fullName,
    required this.email,
    required this.mobile,
    required this.resume,
    this.jobSlug,
    this.currentLocation,
    this.experience,
    this.coverNote,
  });

  /// Job title, or [generalApplication].
  final String position;

  /// Slug of the opening applied for (null for a general application).
  final String? jobSlug;
  final String fullName;
  final String email;
  final String mobile;
  final String? currentLocation;
  final String? experience;
  final String? coverNote;
  final ResumeFile resume;

  /// EmailJS template parameters. The template must use these names (see
  /// docs/careers-emailjs-setup.md); `resume` is the Base64 data URL for
  /// the "Variable Attachment", never placed in the email text.
  Map<String, String> toTemplateParams() => {
    'position': position,
    'job_slug': jobSlug ?? '',
    'full_name': fullName,
    'email': email,
    'reply_to': email,
    'mobile': mobile,
    'current_location': currentLocation ?? 'Not provided',
    'total_experience': experience ?? 'Not provided',
    'cover_note': coverNote ?? 'Not provided',
    'resume_filename': resume.name,
    'resume_size': resume.sizeLabel,
    'resume': resume.dataUrl,
  };
}

/// Validation for the careers application form.
abstract final class ApplicationValidators {
  static String? fullName(String? v) =>
      EnquiryValidators.required(v, 'your full name') ??
      EnquiryValidators.maxLength(v?.trim(), 100, 'Name');

  static String? email(String? v) =>
      EnquiryValidators.required(v, 'your email address') ??
      EnquiryValidators.email(v);

  static String? mobile(String? v) => EnquiryValidators.contactNumber(v);

  static String? optional(String? v, int max, String field) =>
      EnquiryValidators.maxLength(v?.trim(), max, field);

  /// Error for a picked file, or null if it is an acceptable PDF CV.
  static String? resume(ResumeFile? file, {required int maxBytes}) {
    if (file == null) return 'Please attach your CV as a PDF file.';
    if (!file.name.toLowerCase().endsWith('.pdf') || !isPdf(file.bytes)) {
      return 'Only PDF files are accepted. Please choose a PDF version of '
          'your CV.';
    }
    if (file.size == 0) return 'This file is empty. Please choose another.';
    if (file.size > maxBytes) {
      return 'This file is ${file.sizeLabel}. Please attach a PDF of at most '
          '${formatFileSize(maxBytes)}.';
    }
    return null;
  }

  /// PDF files start with `%PDF-`.
  static bool isPdf(Uint8List bytes) =>
      bytes.length >= 5 &&
      bytes[0] == 0x25 &&
      bytes[1] == 0x50 &&
      bytes[2] == 0x44 &&
      bytes[3] == 0x46 &&
      bytes[4] == 0x2D;
}
