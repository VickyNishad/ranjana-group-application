import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_motion.dart';
import '../../../../core/widgets/header_scope.dart';
import 'floating_actions_layer.dart';
import 'mobile_nav_drawer.dart';
import 'site_header.dart';

export '../../../../core/widgets/header_scope.dart';

/// Routes whose first section is a dark, full-bleed cinematic image (hero or
/// banner). On these the header floats transparently over the image at the
/// top of the page; everywhere else (and after scrolling) it is navy glass
/// and the page starts below it.
bool hasCinematicTop(String location) => _cinematicTops.contains(location);

/// Home (hero) and every page that opens with a [PageHeader] banner.
/// Product details, news articles and the 404 page open with content and
/// keep the glass header with a spacer.
final _cinematicTops = {
  AppRoutes.home.path,
  AppRoutes.about.path,
  AppRoutes.products.path,
  AppRoutes.manufacturing.path,
  AppRoutes.quality.path,
  AppRoutes.sustainability.path,
  AppRoutes.industries.path,
  AppRoutes.news.path,
  AppRoutes.contact.path,
  AppRoutes.privacy.path,
  AppRoutes.terms.path,
};

/// Persistent layout around every route: floating header over the page,
/// plus the navigation drawer.
class SiteShell extends StatefulWidget {
  const SiteShell({super.key, required this.location, required this.child});

  /// Current URL path (for active-link highlighting).
  final String location;
  final Widget child;

  @override
  State<SiteShell> createState() => _SiteShellState();
}

class _SiteShellState extends State<SiteShell> {
  static const _condenseAfter = 24.0;

  final _scaffoldKey = GlobalKey<ScaffoldState>();
  final _headerHeight = ValueNotifier<double>(0);
  bool _condensed = false;

  @override
  void initState() {
    super.initState();
    FocusManager.instance.addListener(_revealFocusBelowHeader);
  }

  @override
  void dispose() {
    FocusManager.instance.removeListener(_revealFocusBelowHeader);
    _headerHeight.dispose();
    super.dispose();
  }

  /// Equivalent of CSS `scroll-padding-top`: when keyboard focus moves to
  /// something hidden underneath the floating header, scroll the page just
  /// enough to reveal it.
  void _revealFocusBelowHeader() {
    final focusContext = FocusManager.instance.primaryFocus?.context;
    if (focusContext == null) return;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !focusContext.mounted) return;
      final box = focusContext.findRenderObject();
      if (box is! RenderBox || !box.attached || !box.hasSize) return;
      // Header controls themselves need no adjustment.
      final headerBox = _headerKey.currentContext?.findRenderObject();
      if (headerBox is RenderBox &&
          headerBox.attached &&
          _isDescendant(box, headerBox)) {
        return;
      }
      final scrollable = Scrollable.maybeOf(focusContext, axis: Axis.vertical);
      if (scrollable == null) return;
      final top = box.localToGlobal(Offset.zero).dy;
      final clearance = _headerHeight.value + 16;
      if (top >= clearance) return;
      final position = scrollable.position;
      final target = (position.pixels - (clearance - top)).clamp(
        position.minScrollExtent,
        position.maxScrollExtent,
      );
      if (MediaQuery.disableAnimationsOf(context)) {
        position.jumpTo(target);
      } else {
        position.animateTo(
          target,
          duration: AppMotion.base,
          curve: AppMotion.standard,
        );
      }
    });
  }

  static bool _isDescendant(RenderObject node, RenderObject ancestor) {
    RenderObject? n = node;
    while (n != null) {
      if (identical(n, ancestor)) return true;
      n = n.parent;
    }
    return false;
  }

  final _headerKey = GlobalKey();

  @override
  void didUpdateWidget(SiteShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    // New page starts at the top: restore the full header.
    if (oldWidget.location != widget.location && _condensed) {
      _condensed = false;
    }
  }

  bool _onScroll(ScrollUpdateNotification n) {
    if (n.depth != 0 || n.metrics.axis != Axis.vertical) return false;
    final condensed = n.metrics.pixels > _condenseAfter;
    if (condensed != _condensed) setState(() => _condensed = condensed);
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final cinematic = hasCinematicTop(widget.location);
    return Scaffold(
      key: _scaffoldKey,
      endDrawer: MobileNavDrawer(location: widget.location),
      drawerScrimColor: AppColors.primaryDark.withValues(alpha: 0.55),
      body: HeaderScope(
        height: _headerHeight,
        extendBehindHeader: cinematic,
        child: Semantics(
          explicitChildNodes: true,
          child: Stack(
            children: [
              // Page fills the viewport; the header floats above it.
              Positioned.fill(
                child: Semantics(
                  sortKey: const OrdinalSortKey(1),
                  child: FloatingActionsLayer(
                    location: widget.location,
                    // Own semantics container: the nested page route adds a
                    // BlockSemantics barrier that would otherwise hide the
                    // header from screen readers.
                    child: Semantics(
                      container: true,
                      explicitChildNodes: true,
                      child: NotificationListener<ScrollUpdateNotification>(
                        onNotification: _onScroll,
                        child: widget.child,
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                // Read first by screen readers although painted last.
                child: Semantics(
                  sortKey: const OrdinalSortKey(0),
                  child: _HeightReporter(
                    key: _headerKey,
                    // Only the expanded height counts, so the page does not
                    // jump when the header condenses on scroll.
                    onHeight: (h) {
                      if (!_condensed) _headerHeight.value = h;
                    },
                    child: SiteHeader(
                      location: widget.location,
                      condensed: _condensed,
                      transparent: cinematic && !_condensed,
                      onOpenMenu: () =>
                          _scaffoldKey.currentState?.openEndDrawer(),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Reports its child's laid-out height after each layout pass.
class _HeightReporter extends SingleChildRenderObjectWidget {
  const _HeightReporter({
    super.key,
    required this.onHeight,
    required super.child,
  });

  final ValueChanged<double> onHeight;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderHeightReporter(onHeight);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderHeightReporter renderObject,
  ) => renderObject.onHeight = onHeight;
}

class _RenderHeightReporter extends RenderProxyBox {
  _RenderHeightReporter(this.onHeight);

  ValueChanged<double> onHeight;
  double? _last;

  @override
  void performLayout() {
    super.performLayout();
    final h = size.height;
    if (h != _last) {
      _last = h;
      // Never notify listeners during layout.
      SchedulerBinding.instance.addPostFrameCallback((_) => onHeight(h));
    }
  }
}
