import 'package:url_launcher/url_launcher.dart';

/// Opens an external URL (document download, mailto:, tel:, wa.me) in a
/// new browser tab. Returns false if the URL is invalid or cannot open.
Future<bool> openExternalUrl(String url) async {
  final uri = Uri.tryParse(url);
  if (uri == null) return false;
  try {
    return await launchUrl(uri, webOnlyWindowName: '_blank');
  } catch (_) {
    return false;
  }
}
