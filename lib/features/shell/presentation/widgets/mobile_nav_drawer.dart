import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_effects.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/glass_surface.dart';
import '../../../../core/widgets/social_media_links.dart';
import '../nav_items.dart';
import 'brand_wordmark.dart';

/// Slide-in navigation for mobile and tablet widths.
class MobileNavDrawer extends StatelessWidget {
  const MobileNavDrawer({super.key, required this.location});

  final String location;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final width = MediaQuery.sizeOf(context).width;

    void goTo(String path) {
      Navigator.of(context).pop(); // close drawer
      context.go(path);
    }

    return Drawer(
      width: width < 400 ? width * 0.88 : 360,
      // Frosted navy glass over the page.
      backgroundColor: Colors.transparent,
      elevation: 0,
      shape: const RoundedRectangleBorder(),
      semanticLabel: 'Site navigation',
      child: GlassSurface(
        tint: AppColors.primary.withValues(alpha: 0.90),
        border: Border(left: BorderSide(color: AppEffects.glassBorder)),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.sm,
              AppSpacing.sm,
              AppSpacing.lg,
            ),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: BrandWordmark(
                        onNavigate: () => Navigator.of(context).pop(),
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    tooltip: 'Close menu',
                    icon: const Icon(Icons.close, color: AppColors.white),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              for (final link in SiteNavigation.drawer)
                _DrawerLink(
                  label: link.label,
                  active: link.isActive(location),
                  onTap: () => goTo(link.path),
                ),
              const SizedBox(height: AppSpacing.xl),
              Padding(
                padding: const EdgeInsets.only(right: AppSpacing.sm),
                child: FilledButton(
                  onPressed: () => goTo(SiteNavigation.quoteRoute.path),
                  child: const Text('Get a Quote'),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              Wrap(
                spacing: AppSpacing.md,
                children: [
                  for (final link in SiteNavigation.legal)
                    TextButton(
                      onPressed: () => goTo(link.path),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.onPrimaryMuted,
                        padding: EdgeInsets.zero,
                        textStyle: text.bodySmall,
                      ),
                      child: Text(link.label),
                    ),
                ],
              ),
              const SocialMediaLinks(
                title: 'Follow us',
                padding: EdgeInsets.only(top: AppSpacing.lg),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DrawerLink extends StatelessWidget {
  const _DrawerLink({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.titleMedium?.copyWith(
      color: active ? AppColors.accent : AppColors.white,
      fontSize: 18,
    );
    return Semantics(
      selected: active,
      button: true,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 52),
          alignment: Alignment.centerLeft,
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
          decoration: BoxDecoration(
            border: Border(
              left: BorderSide(
                color: active ? AppColors.accent : Colors.transparent,
                width: 3,
              ),
              bottom: const BorderSide(color: AppColors.primaryLight),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.only(left: AppSpacing.md),
            child: Text(label, style: style),
          ),
        ),
      ),
    );
  }
}
