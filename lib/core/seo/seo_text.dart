/// Pure-Dart SEO text rules shared by the app (PageMeta) and the static page
/// generator (tool/seo), so titles and canonical URLs are always identical.
library;

import '../constants/company_info.dart';

/// "About Us | Ranjana Group", or "Ranjana Group — <title>" on the home page.
String documentTitle(String title, {required bool isHome}) => isHome
    ? '${CompanyInfo.brandName} — $title'
    : '$title | ${CompanyInfo.brandName}';

/// Absolute URL for [path] on [origin] (no trailing slash on origin).
String absoluteUrl(String origin, String path) =>
    path == '/' ? '$origin/' : '$origin$path';
