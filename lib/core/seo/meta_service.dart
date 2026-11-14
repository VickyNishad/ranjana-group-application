import 'meta_service_stub.dart'
    if (dart.library.js_interop) 'meta_service_web.dart'
    as impl;
import 'page_meta.dart';

/// Writes [meta] into the browser document head (title, description,
/// Open Graph, canonical). No-op outside the browser (e.g. unit tests).
///
/// NOTE: this only helps crawlers that execute JavaScript. Crawlers that
/// read raw HTML are served the static per-route pages generated in Phase 7.
void applyPageMeta(PageMeta meta) => impl.applyPageMeta(meta);
