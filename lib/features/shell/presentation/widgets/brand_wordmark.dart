import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/constants/company_info.dart';

/// TEMPORARY typographic wordmark until the official logo (SVG) is supplied.
/// Links to the home page.
class BrandWordmark extends StatelessWidget {
  const BrandWordmark({super.key, this.compact = false, this.onNavigate});

  /// Slightly smaller variant for the condensed header.
  final bool compact;

  /// Called before navigating (e.g. to close the drawer).
  final VoidCallback? onNavigate;

  @override
  Widget build(BuildContext context) {
    final mainSize = compact ? 18.0 : 20.0;
    return Semantics(
      container: true,
      link: true,
      label: '${CompanyInfo.brandName} — home',
      excludeSemantics: true,
      child: InkWell(
        onTap: () {
          onNavigate?.call();
          context.go(AppRoutes.home.path);
        },
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          // Behaves like a logo image: fixed proportions (no text scaling)
          // and scales down rather than overflowing in tight spaces.
          child: MediaQuery.withNoTextScaling(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 4,
                    height: mainSize * 1.9,
                    color: AppColors.accent,
                  ),
                  const SizedBox(width: 10),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'RANJANA',
                        style: TextStyle(
                          fontFamily: AppTypography.headingFamily,
                          fontWeight: FontWeight.w700,
                          fontSize: mainSize,
                          height: 1,
                          letterSpacing: 1.5,
                          color: AppColors.white,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'GROUP',
                        style: TextStyle(
                          fontFamily: AppTypography.headingFamily,
                          fontWeight: FontWeight.w600,
                          fontSize: mainSize * 0.5,
                          height: 1,
                          letterSpacing: mainSize * 0.42,
                          color: AppColors.accent,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
