/// EmailJS settings for the careers application form, supplied at build
/// time so no account IDs are committed:
///
/// ```
/// flutter build web --release \
///   --dart-define=EMAILJS_SERVICE_ID=service_xxxxxxx \
///   --dart-define=EMAILJS_TEMPLATE_ID=template_xxxxxxx \
///   --dart-define=EMAILJS_PUBLIC_KEY=xxxxxxxxxxxxxxxxx
/// ```
///
/// (hosting/firebase/build.ps1 and build.sh pass these through from
/// environment variables of the same names.)
///
/// The Public Key is designed by EmailJS to be used in browsers. NEVER put
/// the EmailJS Private Key (access token), SMTP passwords or other secrets
/// here: everything in this file ships to every visitor.
///
/// The recipient (vickynishad07@gmail.com) is set in the EmailJS email
/// template ("To Email"), not in this code. Full dashboard setup:
/// docs/careers-emailjs-setup.md.
abstract final class EmailJsConfig {
  static const serviceId = String.fromEnvironment('EMAILJS_SERVICE_ID');
  static const templateId = String.fromEnvironment('EMAILJS_TEMPLATE_ID');
  static const publicKey = String.fromEnvironment('EMAILJS_PUBLIC_KEY');

  /// EmailJS REST endpoint (https://www.emailjs.com/docs/rest-api/send/).
  static const endpoint = 'https://api.emailjs.com/api/v1.0/email/send';

  /// Largest CV accepted, in bytes: 10 MB by default. EmailJS limits the
  /// total attachment size per email by plan (Free: no attachments;
  /// Personal: 500 KB; Professional: 2 MB; Business: 30 MB), and the file
  /// is sent Base64-encoded (about a third larger: 10 MB becomes ~13.4 MB),
  /// so 10 MB CVs need the Business plan. On a smaller plan, lower it, e.g.
  /// `--dart-define=EMAILJS_MAX_RESUME_KB=350` for Personal or `1400` for
  /// Professional, or larger CVs will be rejected by EmailJS.
  static const maxResumeBytes =
      int.fromEnvironment('EMAILJS_MAX_RESUME_KB', defaultValue: 10240) * 1024;

  /// Whether all three IDs were supplied at build time.
  static bool get isConfigured =>
      serviceId.isNotEmpty && templateId.isNotEmpty && publicKey.isNotEmpty;

  /// Names of the missing settings (for the developer-facing error).
  static List<String> get missing => [
    if (serviceId.isEmpty) 'EMAILJS_SERVICE_ID',
    if (templateId.isEmpty) 'EMAILJS_TEMPLATE_ID',
    if (publicKey.isEmpty) 'EMAILJS_PUBLIC_KEY',
  ];
}
