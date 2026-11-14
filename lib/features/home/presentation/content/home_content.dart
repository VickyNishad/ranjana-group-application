import 'package:flutter/material.dart';

import '../../../../core/widgets/feature_card.dart';
import '../../../manufacturing/presentation/content/manufacturing_content.dart';

/// All home-page copy in one place for easy review and replacement.
/// (Carousel slides: hero_slides.dart. Clients, achievements and products
/// have their own content files.)
///
/// CONTENT RULES: no unverified facts. Statements below only restate the
/// business description from the project brief (used oil refining; refined
/// oil products manufacturing and selling; India + export markets) or
/// describe page purpose. Everything company-specific that has not been
/// supplied is null / marked as a placeholder.
abstract final class HomeContent {
  // ---- Introduction --------------------------------------------------------
  static const introEyebrow = 'Who We Are';
  static const introTitle = 'Used oil refining and refined oil products';
  static const introBody =
      'Ranjana Group is engaged in used oil refining and in the manufacturing '
      'and selling of refined oil products for business customers in India '
      'and international markets.';

  // ---- Products ------------------------------------------------------------
  static const productsEyebrow = 'Products';
  static const productsTitle = 'Our products';
  static const productsIntro =
      'Base oil, lubricants and grease. Grades, technical specifications '
      'and TDS/SDS documents will be published for each product.';

  // ---- Manufacturing & Quality ---------------------------------------------
  static const manufacturingQualityEyebrow = 'Manufacturing & Quality';
  static const processTitle = 'From used oil to refined product';
  static const processIntro =
      'A typical used oil re-refining flow. The exact Ranjana Group process '
      'will be confirmed and detailed on the Manufacturing page.';
  static const processSteps = ManufacturingContent.processSteps;

  static const qualityTitle = 'Quality at every stage';
  static const qualityCards = <FeatureItem>[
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
}
