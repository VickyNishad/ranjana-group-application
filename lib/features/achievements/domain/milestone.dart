/// Kind of milestone (selects the icon).
enum MilestoneKind { award, certification, expansion, launch, export }

/// A dated company milestone or achievement shown on the timeline.
///
/// [isDemo] marks SAMPLE content: the UI tags it "DEMO DATA". Replace demo
/// entries with verified milestones (title, year and description supplied
/// by Ranjana Group) before publishing.
class Milestone {
  const Milestone({
    required this.year,
    required this.title,
    required this.description,
    required this.kind,
    this.isDemo = false,
  });

  final int year;
  final String title;
  final String description;
  final MilestoneKind kind;
  final bool isDemo;

  /// Distinct years, newest first (for the filter chips).
  static List<int> yearsOf(Iterable<Milestone> items) =>
      items.map((m) => m.year).toSet().toList()..sort((a, b) => b - a);

  /// Items for [year] (all when null), newest first, original order kept
  /// within a year.
  static List<Milestone> filter(List<Milestone> items, int? year) {
    final list = [
      for (final m in items)
        if (year == null || m.year == year) m,
    ];
    // Stable sort: newest year first.
    final indexed = list.asMap().entries.toList()
      ..sort((a, b) {
        final byYear = b.value.year - a.value.year;
        return byYear != 0 ? byYear : a.key - b.key;
      });
    return [for (final e in indexed) e.value];
  }
}
