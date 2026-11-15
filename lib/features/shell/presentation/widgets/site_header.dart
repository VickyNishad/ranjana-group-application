import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_effects.dart';
import '../../../../app/theme/app_motion.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/responsive/responsive.dart';
import '../../../../core/widgets/glass_surface.dart';
import '../../../../core/widgets/social_media_links.dart';
import '../nav_items.dart';
import 'brand_wordmark.dart';

/// Whether the full horizontal navigation fits. Accounts for user text
/// scaling: at large text sizes the drawer is used even on wide screens so
/// nav labels never clip or overflow.
bool useFullNavigation(BuildContext context) {
  final width = MediaQuery.sizeOf(context).width;
  final scale = MediaQuery.textScalerOf(context).scale(1);
  return Breakpoint.fromWidth(width / scale).usesFullNavigation;
}

/// Site header: navy bar, condenses after the page is scrolled.
class SiteHeader extends StatelessWidget {
  const SiteHeader({
    super.key,
    required this.location,
    required this.condensed,
    required this.onOpenMenu,
    this.transparent = false,
  });

  final String location;
  final bool condensed;
  final VoidCallback onOpenMenu;

  /// Over a cinematic image at the top of the page: no background, only a
  /// soft dark fade for legibility. Otherwise: frosted navy glass.
  final bool transparent;

  @override
  Widget build(BuildContext context) {
    final bp = context.breakpoint;
    final full = useFullNavigation(context);
    final baseHeight = AppSpacing.headerHeight.resolve(bp);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    final bar = AnimatedContainer(
      key: const Key('site-header-bar'),
      duration: reduceMotion ? Duration.zero : AppMotion.base,
      curve: Curves.easeOut,
      // Vertically centre the bar's content within the header height.
      alignment: Alignment.center,
      // Min (not fixed) height: grows with text scale so nothing clips.
      constraints: BoxConstraints(
        minHeight: condensed ? baseHeight - 12 : baseHeight,
      ),
      decoration: BoxDecoration(
        gradient: transparent ? AppEffects.headerScrim : null,
        boxShadow: condensed
            ? const [
                BoxShadow(
                  color: AppColors.shadowStrong,
                  blurRadius: 18,
                  offset: Offset(0, 4),
                ),
              ]
            : const [],
      ),
      child: _content(bp, full),
    );

    return Semantics(
      container: true,
      header: true,
      child: transparent
          ? bar
          : GlassSurface(
              // Solid navy at rest on light-topped pages; frosted glass
              // once content scrolls underneath.
              tint: condensed ? null : AppColors.primary,
              border: Border(bottom: BorderSide(color: AppEffects.glassBorder)),
              child: bar,
            ),
    );
  }

  Widget _content(Breakpoint bp, bool full) {
    return ContentContainer(
      child: Row(
        children: [
          BrandWordmark(compact: condensed),
          const Spacer(),
          if (full)
            _DesktopNav(location: location)
          else ...[
            if (bp.isTablet) ...[
              const _QuoteButton(),
              const SizedBox(width: AppSpacing.xs),
            ],
            IconButton(
              onPressed: onOpenMenu,
              tooltip: 'Open menu',
              icon: const Icon(Icons.menu, color: AppColors.white),
            ),
          ],
        ],
      ),
    );
  }
}

class _DesktopNav extends StatelessWidget {
  const _DesktopNav({required this.location});

  final String location;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final entry in SiteNavigation.primary)
          switch (entry) {
            NavLink() => _HeaderLink(
              label: entry.label,
              active: entry.isActive(location),
              onPressed: () => context.go(entry.path),
            ),
            NavGroup() => _HeaderGroup(group: entry, location: location),
          },
        // Compact social icons only where there is room (>= 1440 px) and
        // only verified links — never placeholders in the header.
        if (context.breakpoint >= Breakpoint.desktop)
          const SocialMediaLinks(
            compact: true,
            verifiedOnly: true,
            padding: EdgeInsets.only(left: AppSpacing.sm),
          ),
        const SizedBox(width: AppSpacing.md),
        const _QuoteButton(),
      ],
    );
  }
}

/// Text link with a gold underline when active.
class _HeaderLink extends StatelessWidget {
  const _HeaderLink({
    required this.label,
    required this.active,
    required this.onPressed,
    this.trailing,
  });

  final String label;
  final bool active;
  final VoidCallback onPressed;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: active,
      child: TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          foregroundColor: AppColors.white,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          overlayColor: AppColors.white,
        ),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 6),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: active ? AppColors.accent : Colors.transparent,
                width: 2,
              ),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [Text(label), ?trailing],
          ),
        ),
      ),
    );
  }
}

/// "Company" dropdown — keyboard accessible via MenuAnchor.
class _HeaderGroup extends StatelessWidget {
  const _HeaderGroup({required this.group, required this.location});

  final NavGroup group;
  final String location;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return MenuAnchor(
      alignmentOffset: const Offset(0, 4),
      style: const MenuStyle(
        backgroundColor: WidgetStatePropertyAll(AppColors.white),
        padding: WidgetStatePropertyAll(EdgeInsets.symmetric(vertical: 8)),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.all(
              Radius.circular(AppSpacing.radiusSm),
            ),
          ),
        ),
      ),
      menuChildren: [
        for (final link in group.children)
          MenuItemButton(
            onPressed: () => context.go(link.path),
            style: MenuItemButton.styleFrom(
              minimumSize: const Size(220, 48),
              padding: const EdgeInsets.symmetric(horizontal: 20),
            ),
            child: Text(
              link.label,
              style: text.labelLarge?.copyWith(
                color: link.isActive(location)
                    ? AppColors.accentText
                    : AppColors.primary,
              ),
            ),
          ),
      ],
      builder: (context, controller, _) => _HeaderLink(
        label: group.label,
        active: group.isActive(location),
        onPressed: () =>
            controller.isOpen ? controller.close() : controller.open(),
        trailing: Icon(
          controller.isOpen ? Icons.expand_less : Icons.expand_more,
          size: 18,
          semanticLabel: controller.isOpen ? 'collapse' : 'expand',
        ),
      ),
    );
  }
}

class _QuoteButton extends StatelessWidget {
  const _QuoteButton();

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: () => context.go(SiteNavigation.quoteRoute.path),
      style: FilledButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 20),
      ),
      child: const Text('Get a Quote'),
    );
  }
}
