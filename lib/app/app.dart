import 'package:flutter/material.dart';

import '../core/constants/company_info.dart';
import '../core/responsive/breakpoints.dart';
import 'foundation_preview_page.dart';
import 'theme/app_theme.dart';

/// Root widget.
///
/// The theme is resolved per viewport breakpoint inside `builder`, so the
/// whole type scale adapts responsively without per-widget size logic.
class RanjanaApp extends StatelessWidget {
  const RanjanaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: CompanyInfo.brandName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.forBreakpoint(Breakpoint.laptop),
      builder: (context, child) {
        final bp = Breakpoint.fromWidth(MediaQuery.sizeOf(context).width);
        return Theme(data: AppTheme.forBreakpoint(bp), child: child!);
      },
      // TEMPORARY (Phase 1): replaced by MaterialApp.router in Phase 2.
      home: const FoundationPreviewPage(),
    );
  }
}
