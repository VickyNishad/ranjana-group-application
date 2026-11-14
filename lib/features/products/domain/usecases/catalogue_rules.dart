import '../entities/product.dart';
import '../entities/product_query.dart';

/// Pure catalogue business rules (filtering, related products, featured).
/// Kept out of widgets so they are unit-testable.
abstract final class CatalogueRules {
  /// Filters by category and a case-insensitive search across name,
  /// descriptions, grades and applications. Preserves input order.
  ///
  /// Every search term must match. Terms of 1–2 characters must match the
  /// start of a word (so "product c" finds "Product C", not every text
  /// containing the letter c); longer terms match anywhere.
  static List<Product> filter(List<Product> products, ProductQuery query) {
    final terms = _words(query.search);

    return products.where((p) {
      if (query.categorySlug != null && p.categorySlug != query.categorySlug) {
        return false;
      }
      if (terms.isEmpty) return true;
      final haystack = [
        p.name,
        p.shortDescription,
        p.fullDescription,
        ...p.grades,
        ...p.applications,
      ].join(' ').toLowerCase();
      final words = _words(haystack);
      return terms.every(
        (t) => t.length <= 2
            ? words.any((w) => w.startsWith(t))
            : haystack.contains(t),
      );
    }).toList();
  }

  static List<String> _words(String text) => text
      .toLowerCase()
      .split(RegExp(r'[\s,.;:()/]+'))
      .where((t) => t.isNotEmpty)
      .toList();

  /// Other products in the same category first, then others; excludes
  /// [product] itself.
  static List<Product> related(
    List<Product> products,
    Product product, {
    int limit = 3,
  }) {
    final others = products.where((p) => p.slug != product.slug);
    final sameCategory = others.where(
      (p) => p.categorySlug == product.categorySlug,
    );
    final rest = others.where((p) => p.categorySlug != product.categorySlug);
    return [...sameCategory, ...rest].take(limit).toList();
  }

  /// Whether category filtering is useful: true only when at least one
  /// category holds more than one product. (While each supplied category
  /// is a single entry, a filter would just duplicate the product list.)
  static bool hasMultiProductCategory(List<Product> products) {
    final counts = <String, int>{};
    for (final p in products) {
      counts[p.categorySlug] = (counts[p.categorySlug] ?? 0) + 1;
    }
    return counts.values.any((c) => c > 1);
  }

  /// Category label to show for [product], or null when it would only
  /// repeat the product name (e.g. category "Grease" / product "Grease").
  static String? distinctCategoryLabel(Product product, String categoryName) =>
      categoryName.trim().toLowerCase() == product.name.trim().toLowerCase()
      ? null
      : categoryName;

  /// Featured products, falling back to the first items if none flagged.
  static List<Product> featured(List<Product> products, {int limit = 3}) {
    final flagged = products.where((p) => p.isFeatured).toList();
    return (flagged.isEmpty ? products : flagged).take(limit).toList();
  }
}
