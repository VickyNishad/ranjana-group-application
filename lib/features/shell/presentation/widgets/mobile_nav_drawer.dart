import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_motion.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/social_media_links.dart';
import '../../../enquiry/domain/enquiry_request.dart';
import '../../../enquiry/presentation/widgets/enquiry_dialog.dart';
import '../nav_items.dart';
import 'brand_wordmark.dart';

/// Slide-in navigation for mobile and tablet widths: solid navy panel,
/// 52 px link rows with hairline dividers, call to action at the bottom.
class MobileNavDrawer extends StatelessWidget {
  const MobileNavDrawer({super.key, required this.location});

  final String location;

  /// Hairline dividers on the navy panel.
  static final divider = AppColors.white.withValues(alpha: 0.08);

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final width = MediaQuery.sizeOf(context).width;

    void goTo(String path) {
      Navigator.of(context).pop(); // close drawer
      context.go(path);
    }

    return Drawer(
      width: width < 400 ? width * 0.88 : 340,
      backgroundColor: AppColors.primary,
      elevation: 0,
      shape: const RoundedRectangleBorder(),
      semanticLabel: 'Site navigation',
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.xs,
            AppSpacing.md,
            AppSpacing.lg,
          ),
          children: [
            SizedBox(
              height: AppSpacing.headerHeight.mobile,
              child: Row(
                children: [
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: BrandWordmark(
                        compact: true,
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
            ),
            const SizedBox(height: AppSpacing.md),
            DecoratedBox(
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: divider)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final link in SiteNavigation.drawer)
                    _DrawerLink(
                      label: link.label,
                      active: link.isActive(location),
                      onTap: () => goTo(link.path),
                    ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            FilledButton(
              onPressed: () {
                final page = Navigator.of(context).context;
                Navigator.of(context).pop(); // close drawer
                showEnquiryDialog(page, type: RequestType.quote);
              },
              child: const Text('Get a Quote'),
            ),
            const SizedBox(height: AppSpacing.lg),
            Wrap(
              spacing: AppSpacing.md,
              children: [
                for (final link in SiteNavigation.legal)
                  TextButton(
                    onPressed: () => goTo(link.path),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.onPrimaryMuted,
                      padding: EdgeInsets.zero,
                      minimumSize: const Size(0, 40),
                      textStyle: text.bodySmall,
                    ),
                    child: Text(link.label),
                  ),
              ],
            ),
            const SocialMediaLinks(
              title: 'Follow us',
              padding: EdgeInsets.only(top: AppSpacing.md),
            ),
          ],
        ),
      ),
    );
  }
}

class _DrawerLink extends StatefulWidget {
  const _DrawerLink({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  State<_DrawerLink> createState() => _DrawerLinkState();
}

class _DrawerLinkState extends State<_DrawerLink> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final lit = widget.active || _hovered;
    final style = Theme.of(context).textTheme.titleMedium?.copyWith(
      fontSize: 16,
      fontWeight: FontWeight.w500,
      color: widget.active
          ? AppColors.accent
          : AppColors.white.withValues(alpha: lit ? 1 : 0.88),
    );
    return Semantics(
      selected: widget.active,
      button: true,
      child: InkWell(
        onTap: widget.onTap,
        onHover: (v) => setState(() => _hovered = v),
        hoverColor: AppColors.white.withValues(alpha: 0.04),
        child: Container(
          constraints: const BoxConstraints(minHeight: 52),
          alignment: Alignment.centerLeft,
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: MobileNavDrawer.divider)),
          ),
          child: Row(
            children: [
              // Active marker: 2 px orange bar.
              AnimatedContainer(
                duration: AppMotion.of(context, AppMotion.base),
                curve: AppMotion.standard,
                width: 2,
                height: 20,
                color: widget.active ? AppColors.accent : Colors.transparent,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(child: Text(widget.label, style: style)),
              Icon(
                Icons.chevron_right,
                size: 18,
                color: AppColors.white.withValues(alpha: lit ? 0.7 : 0.35),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
