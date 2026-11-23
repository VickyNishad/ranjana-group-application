/// Leadership & Management — supplied by Ranjana Group (Nov 2026). Verbatim.
abstract final class LeadershipContent {
  static const eyebrow = 'Leadership & Management';
  static const title = 'Leadership Driving Excellence';
  static const intro =
      'Ranjana Group of Industries is guided by an experienced leadership '
      'team responsible for business strategy, technical operations, '
      'procurement, sales and manufacturing activities. Each leader plays an '
      "important role in ensuring smooth operations and the company's "
      'continued growth.';

  static const leaders = <Leader>[
    Leader(
      name: 'Jaisingh Chavhan',
      role: 'Managing Director',
      bio:
          'Leads the overall organisation, business strategy, corporate '
          'vision, key decisions and long-term growth of Ranjana Group of '
          'Industries.',
      qualification: 'MBA',
      honour: 'National Award recipient – Sarvshrestha Divyangjan, 2022',
    ),
    Leader(
      name: 'VijaySingh Chavhan',
      role: 'Director – Technical & Operations',
      bio:
          'Oversees technical operations, manufacturing activities, '
          'production processes and plant operations to support efficient '
          'and consistent production.',
      qualification: 'B.Com',
    ),
    Leader(
      name: 'Vikramsingh Chavhan',
      role: 'Director – Purchase & Sales',
      bio:
          'Manages procurement, purchasing, sales operations, supplier '
          'coordination and customer relationships to support business '
          'development.',
      qualification: 'B.E.',
    ),
    Leader(
      name: 'Murlidhar Deshmukh',
      role: 'Plant Head',
      bio:
          'Oversees day-to-day plant activities, production coordination, '
          'workforce management and execution of operational activities.',
    ),
  ];
}

class Leader {
  const Leader({
    required this.name,
    required this.role,
    required this.bio,
    this.qualification,
    this.honour,
    this.photo,
  });

  final String name;
  final String role;
  final String bio;
  final String? qualification;
  final String? honour;

  /// Optional portrait asset; initials are shown until one is supplied.
  final String? photo;

  String get initials => name
      .split(' ')
      .where((w) => w.isNotEmpty)
      .take(2)
      .map((w) => w[0])
      .join();
}
