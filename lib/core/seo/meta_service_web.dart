import 'package:web/web.dart' as web;

import 'page_meta.dart';

void applyPageMeta(PageMeta meta) {
  final doc = web.document;
  doc.title = meta.documentTitle;

  _setMeta('name', 'description', meta.description);
  _setMeta('property', 'og:title', meta.documentTitle);
  _setMeta('property', 'og:description', meta.description);
  _setMeta('property', 'og:type', 'website');

  if (meta.noIndex) {
    _setMeta('name', 'robots', 'noindex');
  } else {
    doc.head?.querySelector('meta[name="robots"]')?.remove();
  }

  final canonical = meta.noIndex ? null : meta.canonicalUrl;
  if (canonical != null) {
    _setMeta('property', 'og:url', canonical);
    _setCanonical(canonical);
  } else {
    // Never leave a stale canonical from a previous route.
    doc.head?.querySelector('link[rel="canonical"]')?.remove();
    doc.head?.querySelector('meta[property="og:url"]')?.remove();
  }
}

void _setMeta(String attr, String key, String content) {
  final head = web.document.head;
  if (head == null) return;
  var el = head.querySelector('meta[$attr="$key"]');
  if (el == null) {
    el = web.document.createElement('meta')..setAttribute(attr, key);
    head.append(el);
  }
  el.setAttribute('content', content);
}

void _setCanonical(String href) {
  final head = web.document.head;
  if (head == null) return;
  var el = head.querySelector('link[rel="canonical"]');
  if (el == null) {
    el = web.document.createElement('link')..setAttribute('rel', 'canonical');
    head.append(el);
  }
  el.setAttribute('href', href);
}
