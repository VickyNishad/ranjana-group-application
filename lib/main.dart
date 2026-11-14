import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_web_plugins/url_strategy.dart';

import 'app/app.dart';
import 'core/state/provider_retry.dart';

void main() {
  // Clean, SEO-friendly URLs: /products/slug (requires SPA rewrites on the
  // host — see hosting config).
  usePathUrlStrategy();
  runApp(const ProviderScope(retry: noAutomaticRetry, child: RanjanaApp()));
}
