import 'package:flutter/material.dart';

import 'floating_actions_layer.dart';
import 'mobile_nav_drawer.dart';
import 'site_header.dart';

/// Persistent layout around every route: header + page + drawer.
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
  bool _condensed = false;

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
    return Scaffold(
      key: _scaffoldKey,
      endDrawer: MobileNavDrawer(location: widget.location),
      body: Column(
        children: [
          SiteHeader(
            location: widget.location,
            condensed: _condensed,
            onOpenMenu: () => _scaffoldKey.currentState?.openEndDrawer(),
          ),
          Expanded(
            // Floating controls (WhatsApp) are pinned to this page viewport
            // and never scroll with the page.
            child: FloatingActionsLayer(
              // Own semantics container: the nested page route adds a
              // BlockSemantics barrier that would otherwise hide the header
              // (painted earlier in the same container) from screen readers.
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
        ],
      ),
    );
  }
}
