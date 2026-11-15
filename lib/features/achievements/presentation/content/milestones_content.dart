import '../../domain/milestone.dart';

/// Milestones & Achievements timeline content.
///
/// ALL ENTRIES BELOW ARE DUMMY / DEMO CONTENT (requested as layout
/// placeholders). They are tagged "DEMO DATA" in the UI and must be
/// replaced with verified milestones supplied by Ranjana Group — real award
/// names, issuing bodies, certificates and years — before publishing.
abstract final class MilestonesContent {
  static const eyebrow = 'Our Journey';
  static const title = 'Our Milestones & Achievements';

  /// DEMO: replace with the verified number of years in business.
  static const subtitle = '25+ Years of Trust';
  static const subtitleIsDemo = true;

  static const items = <Milestone>[
    Milestone(
      year: 2026,
      kind: MilestoneKind.award,
      title: 'Industry Excellence Award',
      description:
          'Sample text — replace with the verified award, the issuing '
          'body and the reason it was received.',
      isDemo: true,
    ),
    Milestone(
      year: 2025,
      kind: MilestoneKind.certification,
      title: 'Quality Management Certification',
      description:
          'Sample text — replace with the actual certificate, standard '
          'and certifying body.',
      isDemo: true,
    ),
    Milestone(
      year: 2025,
      kind: MilestoneKind.expansion,
      title: 'Re-refining Capacity Expansion',
      description:
          'Sample text — replace with verified details of the expansion '
          'and the new capacity.',
      isDemo: true,
    ),
    Milestone(
      year: 2024,
      kind: MilestoneKind.export,
      title: 'First Export Shipment',
      description:
          'Sample text — replace with the verified destination market and '
          'date of the first export order.',
      isDemo: true,
    ),
    Milestone(
      year: 2023,
      kind: MilestoneKind.launch,
      title: 'Product Range Expansion',
      description:
          'Sample text — replace with the verified products added to the '
          'range and when they were introduced.',
      isDemo: true,
    ),
    Milestone(
      year: 2022,
      kind: MilestoneKind.expansion,
      title: 'Plant Modernisation',
      description:
          'Sample text — replace with verified details of the plant '
          'upgrade and what it improved.',
      isDemo: true,
    ),
  ];
}
