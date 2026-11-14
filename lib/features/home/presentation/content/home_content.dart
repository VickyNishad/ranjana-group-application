import 'package:flutter/material.dart';

/// All home-page copy in one place for easy review and replacement.
///
/// CONTENT RULES: no unverified facts. Statements below only restate the
/// business description from the project brief (used oil refining; refined
/// oil products manufacturing and selling; India + export markets) or
/// describe page purpose. Everything company-specific that has not been
/// supplied is null / marked as a placeholder.
abstract final class HomeContent {
  // ---- Hero (copy supplied in the brief) ----------------------------------
  static const heroHeadline = 'Transforming Used Oil Into Refined Value.';
  static const heroSupporting =
      'Delivering quality-focused refined oil products through responsible '
      'processing and reliable manufacturing.';
  static const heroPrimaryCta = 'Explore Our Products';
  static const heroSecondaryCta = 'Get a Quote';

  // ---- Introduction --------------------------------------------------------
  static const introEyebrow = 'Who We Are';
  static const introTitle = 'Used oil refining and refined oil products';
  static const introBody =
      'Ranjana Group is engaged in used oil refining and in the manufacturing '
      'and selling of refined oil products for business customers in India '
      'and international markets.';

  /// Key figures. Values are null until verified figures are supplied.
  static const stats = <({String label, String? value})>[
    (label: 'Years of operation', value: null),
    (label: 'Processing capacity', value: null),
    (label: 'Product grades', value: null),
    (label: 'Export markets', value: null),
  ];

  // ---- Featured products ---------------------------------------------------
  static const productsEyebrow = 'Product Catalogue';
  static const productsTitle = 'Featured products';
  static const productsIntro =
      'Explore refined oil products with grades, technical specifications '
      'and TDS/SDS documents.';

  /// DEMO DATA — replaced by the products repository (featured items) in
  /// Phase 4. Names are intentionally generic; no real products implied.
  static const demoFeatured =
      <({String slug, String name, String category, String summary})>[
        (
          slug: 'demo-product-a',
          name: 'Demo Product A',
          category: 'Demo Category',
          summary:
              'Sample product card. Real product name and description pending.',
        ),
        (
          slug: 'demo-product-b',
          name: 'Demo Product B',
          category: 'Demo Category',
          summary:
              'Sample product card. Real product name and description pending.',
        ),
        (
          slug: 'demo-product-c',
          name: 'Demo Product C',
          category: 'Demo Category',
          summary:
              'Sample product card. Real product name and description pending.',
        ),
      ];

  // ---- Manufacturing capabilities -----------------------------------------
  static const processEyebrow = 'Manufacturing Capabilities';
  static const processTitle = 'From used oil to refined product';
  static const processIntro =
      'A typical used oil re-refining flow. The exact Ranjana Group process '
      'will be confirmed and detailed on the Manufacturing page.';
  static const processSteps = <({IconData icon, String title, String body})>[
    (
      icon: Icons.local_shipping_outlined,
      title: 'Collection',
      body: 'Sourcing and receiving used oil for processing.',
    ),
    (
      icon: Icons.science_outlined,
      title: 'Testing',
      body: 'Assessment of incoming material before processing.',
    ),
    (
      icon: Icons.precision_manufacturing_outlined,
      title: 'Re-refining',
      body: 'Processing of used oil into refined oil products.',
    ),
    (
      icon: Icons.fact_check_outlined,
      title: 'Quality Control',
      body: 'Verification of output against product specifications.',
    ),
    (
      icon: Icons.inventory_2_outlined,
      title: 'Packaging & Dispatch',
      body: 'Packing and delivery to domestic and export customers.',
    ),
  ];

  // ---- Infrastructure ------------------------------------------------------
  static const infraEyebrow = 'Infrastructure';
  static const infraTitle = 'Production infrastructure';
  static const infraIntro =
      'An overview of the facilities behind our refined oil products.';

  /// Facility areas. Details (capacity, equipment) are placeholders.
  static const infraItems = <({IconData icon, String label, String? detail})>[
    (
      icon: Icons.factory_outlined,
      label: 'Refinery & processing plant',
      detail: null,
    ),
    (icon: Icons.warehouse_outlined, label: 'Storage facilities', detail: null),
    (icon: Icons.biotech_outlined, label: 'Laboratory', detail: null),
    (
      icon: Icons.local_shipping_outlined,
      label: 'Packaging & dispatch',
      detail: null,
    ),
  ];

  // ---- Quality -------------------------------------------------------------
  static const qualityEyebrow = 'Quality Assurance';
  static const qualityTitle = 'Quality at every stage';
  static const qualityCards = <({IconData icon, String title, String body})>[
    (
      icon: Icons.verified_outlined,
      title: 'Quality Assurance',
      body: 'Defined procedures for consistent refined oil products.',
    ),
    (
      icon: Icons.biotech_outlined,
      title: 'Laboratory Testing',
      body: 'Testing of raw material and finished products.',
    ),
    (
      icon: Icons.rule_outlined,
      title: 'Quality Control',
      body: 'Checks against product specifications before dispatch.',
    ),
  ];
  static const certificationsNote =
      'Certifications will be listed here only once verified documents are '
      'provided.';

  // ---- Industries ----------------------------------------------------------
  static const industriesEyebrow = 'Industries We Serve';
  static const industriesTitle = 'Serving industrial customers';
  static const industriesIntro =
      'Refined oil products for business customers across industrial sectors.';

  /// Number of sector tiles to show until real sectors are supplied.
  static const industryPlaceholderCount = 6;

  // ---- Sustainability -----------------------------------------------------
  static const sustainabilityEyebrow = 'Sustainability';
  static const sustainabilityTitle = 'Giving used oil a second life';
  static const sustainabilityIntro =
      'Re-refining returns used oil to productive use instead of treating it '
      'as waste.';
  static const sustainabilityPillars = <({IconData icon, String title})>[
    (icon: Icons.autorenew, title: 'Used Oil Re-refining'),
    (icon: Icons.recycling, title: 'Resource Recovery'),
    (icon: Icons.delete_outline, title: 'Waste Reduction'),
    (icon: Icons.eco_outlined, title: 'Environmental Responsibility'),
  ];

  // ---- Enquiry CTA ---------------------------------------------------------
  static const ctaTitle = 'Looking for bulk supply?';
  static const ctaBody =
      'Share your product, grade, quantity and delivery location. Enquiries '
      'are welcome from buyers in India and international markets.';
  static const ctaPrimary = 'Request a Quote';
  static const ctaSecondary = 'View Products';
}
