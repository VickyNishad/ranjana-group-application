import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ranjana_group/app/app.dart';
import 'package:ranjana_group/app/router/app_router.dart';

/// The full app starting at [location], plus the router for assertions.
({Widget app, GoRouter router}) buildTestApp({String location = '/'}) {
  final router = createAppRouter(initialLocation: location);
  return (
    app: ProviderScope(
      overrides: [appRouterProvider.overrideWithValue(router)],
      child: const RanjanaApp(),
    ),
    router: router,
  );
}

/// Current URL path of [router].
String currentPath(GoRouter router) =>
    router.routerDelegate.currentConfiguration.uri.path;
