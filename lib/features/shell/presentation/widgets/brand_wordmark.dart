import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/constants/company_info.dart';

/// Brand mark: official logo plus the RANJANA GROUP wordmark.
/// Links to the home page.
class BrandWordmark extends StatelessWidget {
  const BrandWordmark({super.key, this.compact = false, this.onNavigate});

  /// Official logo artwork (150×200 source; replace with an SVG or a
  /// ≥1000 px PNG for sharper rendering at large sizes).
  static const logoAsset = 'assets/images/brand/logo.webp';

  /// Slightly smaller variant for the condensed header.
  final bool compact;

  /// Called before navigating (e.g. to close the drawer).
  final VoidCallback? onNavigate;

  @override
  Widget build(BuildContext context) {
    final mainSize = compact ? 17.0 : 19.0;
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
          constraints: const BoxConstraints(minHeight: 44),
          // Behaves like a logo image: fixed proportions (no text scaling)
          // and scales down rather than overflowing in tight spaces.
          child: MediaQuery.withNoTextScaling(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Official logo on a white tile (the artwork has a white
                  // background and red lettering, so it needs a light base
                  // over the navy header and photos).
                  Container(
                    height: mainSize * 2.3,
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Image.asset(
                      logoAsset,
                      fit: BoxFit.contain,
                      filterQuality: FilterQuality.high,
                      isAntiAlias: true,
                    ),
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
