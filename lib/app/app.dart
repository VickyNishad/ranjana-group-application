import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/constants/company_info.dart';
import '../core/responsive/breakpoints.dart';
import 'router/app_router.dart';
import 'theme/app_theme.dart';

/// Root widget.
///
/// The theme is resolved per viewport breakpoint inside `builder`, so the
/// whole type scale adapts responsively without per-widget size logic.
class RanjanaApp extends ConsumerWidget {
  const RanjanaApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: CompanyInfo.brandName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.forBreakpoint(Breakpoint.laptop),
      routerConfig: ref.watch(appRouterProvider),
      builder: (context, child) {
        final bp = Breakpoint.fromWidth(MediaQuery.sizeOf(context).width);
        return Theme(data: AppTheme.forBreakpoint(bp), child: child!);
      },
    );
  }
}
