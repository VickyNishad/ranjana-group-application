import 'package:flutter_test/flutter_test.dart';
import 'package:ranjana_group/app/router/app_routes.dart';
import 'package:ranjana_group/features/shell/presentation/nav_items.dart';

void main() {
  const home = NavLink(AppRoutes.home);
  const products = NavLink(AppRoutes.products);

  test('home is active only on exact root', () {
    expect(home.isActive('/'), isTrue);
    expect(home.isActive('/about'), isFalse);
  });

  test('section link is active on its page and child pages only', () {
    expect(products.isActive('/products'), isTrue);
    expect(products.isActive('/products/demo-item'), isTrue);
    expect(products.isActive('/productsx'), isFalse);
    expect(products.isActive('/'), isFalse);
  });

  test('Company group is active when any child page is active', () {
    final group = SiteNavigation.primary.whereType<NavGroup>().firstWhere(
      (g) => g.label == 'Company',
    );
    expect(group.isActive('/quality'), isTrue);
    expect(group.isActive('/products'), isFalse);
  });

  test('Join Us group holds Partner With Us and Career', () {
    final group = SiteNavigation.primary.whereType<NavGroup>().firstWhere(
      (g) => g.label == 'Join Us',
    );
    expect(group.children.map((l) => l.path), [
      AppRoutes.partner.path,
      AppRoutes.career.path,
    ]);
    expect(group.isActive('/career'), isTrue);
  });

  test('Home is the first desktop menu item', () {
    final first = SiteNavigation.primary.first;
    expect(first, isA<NavLink>());
    expect((first as NavLink).path, AppRoutes.home.path);
  });

  test('every static page is reachable from the drawer or legal links', () {
    final reachable = {
      ...SiteNavigation.drawer.map((l) => l.path),
      ...SiteNavigation.legal.map((l) => l.path),
    };
    for (final r in AppRoutes.all.where((r) => !r.isDynamic)) {
      expect(reachable, contains(r.path), reason: r.path);
    }
  });

  test('labels come from the route registry', () {
    expect(products.label, AppRoutes.products.label);
  });
}
