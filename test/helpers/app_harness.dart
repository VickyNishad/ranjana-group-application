import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:go_router/go_router.dart';
import 'package:ranjana_group/app/app.dart';
import 'package:ranjana_group/app/router/app_router.dart';
import 'package:ranjana_group/core/state/motion_providers.dart';
import 'package:ranjana_group/core/state/provider_retry.dart';

/// The full app starting at [location], plus the router for assertions.
({Widget app, GoRouter router}) buildTestApp({
  String location = '/',
  List<Override> overrides = const [],
  bool ambientMotion = false,
}) {
  final router = createAppRouter(initialLocation: location);
  return (
    app: ProviderScope(
      retry: noAutomaticRetry,
      overrides: [
        appRouterProvider.overrideWithValue(router),
        // Continuous marquees never settle; tests opt in explicitly.
        ambientMotionProvider.overrideWithValue(ambientMotion),
        ...overrides,
      ],
      child: const RanjanaApp(),
    ),
    router: router,
  );
}

/// Current URL path of [router].
String currentPath(GoRouter router) =>
    router.routerDelegate.currentConfiguration.uri.path;

/// Current full URL (path + query) of [router].
Uri currentUri(GoRouter router) =>
    router.routerDelegate.currentConfiguration.uri;
