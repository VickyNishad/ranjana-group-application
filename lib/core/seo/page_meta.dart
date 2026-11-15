import '../constants/app_config.dart';
import 'seo_text.dart' as seo;

/// SEO metadata for one rendered page.
class PageMeta {
  const PageMeta({
    required this.title,
    required this.description,
    required this.path,
    this.isHome = false,
    this.noIndex = false,
  });

  /// Emits `<meta name="robots" content="noindex">` (e.g. 404 pages).
  final bool noIndex;

  /// Page title without brand suffix.
  final String title;
  final String description;

  /// URL path of the page, e.g. `/products/x`.
  final String path;
  final bool isHome;

  /// Document title: "About Us | Ranjana Group", or "Ranjana Group — tagline"
  /// on the home page.
  String get documentTitle => seo.documentTitle(title, isHome: isHome);

  /// Absolute canonical URL, or null while no production domain is configured.
  String? get canonicalUrl {
    final origin = AppConfig.siteUrl;
    return origin == null ? null : seo.absoluteUrl(origin, path);
  }
}
