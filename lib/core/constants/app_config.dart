import 'package:flutter/foundation.dart';

/// Deployment-level configuration, supplied at build time:
///
/// ```
/// flutter build web --release --dart-define=SITE_URL=https://www.your-domain.tld
/// ```
abstract final class AppConfig {
  static const _siteUrl = String.fromEnvironment('SITE_URL');
  static const _previewFlag = bool.fromEnvironment('PREVIEW_UNVERIFIED');

  /// Public site origin without trailing slash.
  ///
  /// PLACEHOLDER — BUSINESS DATA REQUIRED: production domain not yet chosen.
  /// While null, canonical and absolute Open Graph URLs are NOT emitted
  /// (emitting a wrong canonical is worse for SEO than emitting none).
  static String? get siteUrl {
    if (_siteUrl.isEmpty) return null;
    return _siteUrl.endsWith('/')
        ? _siteUrl.substring(0, _siteUrl.length - 1)
        : _siteUrl;
  }

  /// True in debug builds and in explicit preview builds
  /// (`--dart-define=PREVIEW_UNVERIFIED=true`); false in normal release
  /// (production) builds. Preview builds may show clearly labelled
  /// placeholder states that production builds hide.
  static bool get isPreviewBuild => kDebugMode || _previewFlag;

  /// Show not-yet-configured social icons and the WhatsApp button on the
  /// live site as greyed, NON-clickable "pending" placeholders (requested so
  /// the elements are visible before real links exist). Unverified client
  /// names are NOT affected: they stay preview-only. Set to false to hide
  /// pending links in production again.
  static const bool showPendingLinksInProduction = true;
}
