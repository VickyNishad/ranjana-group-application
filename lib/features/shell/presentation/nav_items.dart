import '../../../app/router/app_routes.dart';

/// Navigation entry: a single link or a labelled group of links.
sealed class NavEntry {
  const NavEntry(this.label);
  final String label;

  /// True if [location] is this entry's page or a child of it.
  bool isActive(String location);
}

final class NavLink extends NavEntry {
  /// Uses the route's own label from the registry.
  const NavLink(this.route) : super('');

  final AppRoute route;

  String get path => route.path;

  @override
  String get label => route.label;

  @override
  bool isActive(String location) {
    if (path == '/') return location == '/';
    return location == path || location.startsWith('$path/');
  }
}

final class NavGroup extends NavEntry {
  const NavGroup(super.label, this.children);
  final List<NavLink> children;

  @override
  bool isActive(String location) => children.any((c) => c.isActive(location));
}

/// Single source for all site navigation menus.
abstract final class SiteNavigation {
  /// Desktop header.
  static const primary = <NavEntry>[
    NavLink(AppRoutes.home),
    NavLink(AppRoutes.products),
    NavGroup('Company', [
      NavLink(AppRoutes.about),
      NavLink(AppRoutes.manufacturing),
      NavLink(AppRoutes.quality),
      NavLink(AppRoutes.sustainability),
    ]),
    NavLink(AppRoutes.industries),
    NavLink(AppRoutes.news),
    NavGroup('Join Us', [
      NavLink(AppRoutes.partner),
      NavLink(AppRoutes.career),
    ]),
    NavLink(AppRoutes.contact),
  ];

  /// Flat list for the mobile/tablet drawer.
  static const drawer = <NavLink>[
    NavLink(AppRoutes.home),
    NavLink(AppRoutes.products),
    NavLink(AppRoutes.about),
    NavLink(AppRoutes.manufacturing),
    NavLink(AppRoutes.quality),
    NavLink(AppRoutes.sustainability),
    NavLink(AppRoutes.industries),
    NavLink(AppRoutes.news),
    NavLink(AppRoutes.partner),
    NavLink(AppRoutes.career),
    NavLink(AppRoutes.contact),
  ];

  static const footerCompany = <NavLink>[
    NavLink(AppRoutes.about),
    NavLink(AppRoutes.manufacturing),
    NavLink(AppRoutes.quality),
    NavLink(AppRoutes.sustainability),
    NavLink(AppRoutes.career),
  ];

  static const footerExplore = <NavLink>[
    NavLink(AppRoutes.products),
    NavLink(AppRoutes.industries),
    NavLink(AppRoutes.news),
    NavLink(AppRoutes.partner),
    NavLink(AppRoutes.contact),
  ];

  static const legal = <NavLink>[
    NavLink(AppRoutes.privacy),
    NavLink(AppRoutes.terms),
  ];

  /// Primary call to action ("Get a Quote") target.
  static const quoteRoute = AppRoutes.contact;
}
