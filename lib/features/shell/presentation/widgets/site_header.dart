import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_buttons.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_effects.dart';
import '../../../../app/theme/app_motion.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/responsive/responsive.dart';
import '../../../../core/widgets/glass_surface.dart';
import '../../../../core/widgets/social_media_links.dart';
import '../../../enquiry/domain/enquiry_request.dart';
import '../../../enquiry/presentation/widgets/enquiry_dialog.dart';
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

/// Site header: compact navy bar (72 px on desktop) that shrinks to 60 px
/// once the page scrolls.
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
  /// soft dark fade for legibility. Otherwise: solid navy at rest, frosted
  /// navy glass once content scrolls underneath.
  final bool transparent;

  /// Soft shadow under the scrolled header.
  static const _scrolledShadow = [
    BoxShadow(color: Color(0x1F071D3A), blurRadius: 16, offset: Offset(0, 4)),
  ];

  @override
  Widget build(BuildContext context) {
    final bp = context.breakpoint;
    final full = useFullNavigation(context);
    final height =
        (condensed ? AppSpacing.headerHeightCondensed : AppSpacing.headerHeight)
            .resolve(bp);

    final bar = AnimatedContainer(
      key: const Key('site-header-bar'),
      duration: AppMotion.of(context, AppMotion.base),
      curve: AppMotion.standard,
      // Vertically centre the bar's content within the header height.
      alignment: Alignment.center,
      // Min (not fixed) height: grows with text scale so nothing clips.
      constraints: BoxConstraints(minHeight: height),
      decoration: BoxDecoration(
        gradient: transparent ? AppEffects.headerScrim : null,
        boxShadow: condensed ? _scrolledShadow : const [],
      ),
      child: _content(bp, full),
    );

    return Semantics(
      container: true,
      header: true,
      child: transparent
          ? bar
          : GlassSurface(
              tint: condensed ? null : AppColors.primary,
              border: Border(
                bottom: BorderSide(
                  color: AppColors.white.withValues(alpha: 0.08),
                ),
              ),
              child: bar,
            ),
    );
  }

  Widget _content(Breakpoint bp, bool full) {
    return ContentContainer(
      child: Row(
        children: [
          BrandWordmark(compact: condensed || !full),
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
              icon: const Icon(Icons.menu, color: AppColors.white, size: 24),
            ),
          ],
        ],
      ),
    );
  }
}

/// Horizontal navigation with one orange indicator that slides to the
/// active item.
class _DesktopNav extends StatefulWidget {
  const _DesktopNav({required this.location});

  final String location;

  @override
  State<_DesktopNav> createState() => _DesktopNavState();
}

class _DesktopNavState extends State<_DesktopNav> {
  final _stackKey = GlobalKey();
  final _itemKeys = <String, GlobalKey>{};

  /// Indicator position relative to the nav (null: no active item).
  Rect? _indicator;

  /// False until the indicator has been placed once, so it appears in
  /// place instead of sliding in from the left on first paint.
  bool _placed = false;

  GlobalKey _keyFor(String label) =>
      _itemKeys.putIfAbsent(label, GlobalKey.new);

  bool _isActive(NavEntry entry) => switch (entry) {
    NavLink() => entry.isActive(widget.location),
    NavGroup() => entry.isActive(widget.location),
  };

  void _measure() {
    if (!mounted) return;
    final stack = _stackKey.currentContext?.findRenderObject() as RenderBox?;
    Rect? next;
    for (final entry in SiteNavigation.primary) {
      if (!_isActive(entry)) continue;
      final box =
          _itemKeys[entry.label]?.currentContext?.findRenderObject()
              as RenderBox?;
      if (stack == null || box == null || !box.hasSize) break;
      final topLeft = box.localToGlobal(Offset.zero, ancestor: stack);
      next = Rect.fromLTWH(
        topLeft.dx + _HeaderLink.hPad,
        topLeft.dy + box.size.height / 2 + 13,
        box.size.width - 2 * _HeaderLink.hPad,
        2,
      );
      break;
    }
    if (next != _indicator) {
      setState(() => _indicator = next);
    } else if (!_placed && next != null) {
      setState(() => _placed = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Re-measure after every layout (route, size or text-scale changes);
    // setState only fires when the position actually changes.
    WidgetsBinding.instance.addPostFrameCallback((_) => _measure());
    final indicator = _indicator;

    return Stack(
      key: _stackKey,
      clipBehavior: Clip.none,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final entry in SiteNavigation.primary)
              KeyedSubtree(
                key: _keyFor(entry.label),
                child: switch (entry) {
                  NavLink() => _HeaderLink(
                    label: entry.label,
                    active: entry.isActive(widget.location),
                    onPressed: () => context.go(entry.path),
                  ),
                  NavGroup() => _HeaderGroup(
                    group: entry,
                    location: widget.location,
                  ),
                },
              ),
            // Compact social icons only where there is room (>= 1440 px)
            // and only verified links — never placeholders in the header.
            if (context.breakpoint >= Breakpoint.desktop)
              const SocialMediaLinks(
                compact: true,
                verifiedOnly: true,
                padding: EdgeInsets.only(left: AppSpacing.xs),
              ),
            const SizedBox(width: AppSpacing.sm),
            const _QuoteButton(),
          ],
        ),
        if (indicator != null)
          AnimatedPositioned(
            key: const Key('nav-active-indicator'),
            duration: _placed
                ? AppMotion.of(context, AppMotion.base)
                : Duration.zero,
            curve: AppMotion.standard,
            left: indicator.left,
            top: indicator.top,
            width: indicator.width,
            height: indicator.height,
            child: const IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.accent,
                  borderRadius: BorderRadius.all(Radius.circular(1)),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Navigation text link: white at 85 % opacity, full white on hover,
/// focus or when active (the indicator marks the active page).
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

  /// Horizontal padding inside each link (the indicator spans the text).
  static const double hPad = 6;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.labelLarge?.copyWith(
      fontWeight: FontWeight.w500,
      letterSpacing: 0.1,
    );
    return Semantics(
      selected: active,
      child: TextButton(
        onPressed: onPressed,
        style:
            TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: hPad),
              minimumSize: const Size(40, 40),
              textStyle: style,
              overlayColor: Colors.transparent,
            ).copyWith(
              foregroundColor: WidgetStateProperty.resolveWith(
                (s) =>
                    active ||
                        s.contains(WidgetState.hovered) ||
                        s.contains(WidgetState.focused)
                    ? AppColors.white
                    : AppColors.white.withValues(alpha: 0.85),
              ),
            ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [Text(label), ?trailing],
        ),
      ),
    );
  }
}

/// "Company" dropdown — keyboard accessible via MenuAnchor. Panel styling
/// comes from the theme's menu style.
class _HeaderGroup extends StatelessWidget {
  const _HeaderGroup({required this.group, required this.location});

  final NavGroup group;
  final String location;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return MenuAnchor(
      alignmentOffset: const Offset(0, 6),
      menuChildren: [
        for (final link in group.children)
          MenuItemButton(
            onPressed: () => context.go(link.path),
            style: MenuItemButton.styleFrom(
              minimumSize: const Size(200, 44),
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            ),
            child: Text(
              link.label,
              style: text.labelLarge?.copyWith(
                fontWeight: FontWeight.w500,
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
        trailing: Padding(
          padding: const EdgeInsets.only(left: 2),
          child: AnimatedRotation(
            turns: controller.isOpen ? 0.5 : 0,
            duration: AppMotion.of(context, AppMotion.base),
            curve: AppMotion.standard,
            child: Icon(
              Icons.expand_more,
              size: 18,
              semanticLabel: controller.isOpen ? 'collapse' : 'expand',
            ),
          ),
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
      onPressed: () => showEnquiryDialog(context, type: RequestType.quote),
      style: AppButtons.compact,
      child: const Text('Get a Quote'),
    );
  }
}
