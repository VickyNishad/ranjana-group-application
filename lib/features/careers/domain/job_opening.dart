/// One published job opening. Optional fields are left null when the
/// company has not provided them, and are then not shown at all (no empty
/// labels).
class JobOpening {
  const JobOpening({
    required this.slug,
    required this.title,
    required this.department,
    required this.summary,
    this.location,
    this.employmentType,
    this.experience,
    this.responsibilities = const [],
    this.qualifications = const [],
    this.applicationInstructions,
    this.isSample = false,
  });

  /// URL id: `/career/<slug>` (lowercase letters, digits and hyphens).
  final String slug;
  final String title;

  /// One of the career areas, e.g. 'Quality & Laboratory'.
  final String department;
  final String summary;
  final String? location;

  /// e.g. 'Full-time'.
  final String? employmentType;

  /// e.g. '2–4 years in lubricant blending'.
  final String? experience;
  final List<String> responsibilities;
  final List<String> qualifications;

  /// Extra instructions shown above the Apply button.
  final String? applicationInstructions;

  /// Development sample: never shown in production builds, and labelled
  /// SAMPLE wherever it is shown.
  final bool isSample;

  /// Whether [query] (title or keyword) matches this opening.
  bool matches(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    return [
      title,
      department,
      summary,
      ?location,
      ?employmentType,
      ...responsibilities,
      ...qualifications,
    ].any((s) => s.toLowerCase().contains(q));
  }
}
