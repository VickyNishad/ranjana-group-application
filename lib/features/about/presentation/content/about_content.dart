import 'package:flutter/material.dart';

import '../../../../core/constants/company_info.dart';
import '../../../../core/widgets/feature_card.dart';
import '../../../../core/widgets/key_figures.dart';
import '../../../../core/widgets/timeline.dart';

/// About Us page copy.
///
/// CONTENT RULES: only the business description from the brief is stated
/// as fact. Vision, mission, history and expertise specifics are company
/// statements that must come from Ranjana Group — they are null here and
/// render as placeholders.
abstract final class AboutContent {
  static const intro =
      'Ranjana Group is engaged in used oil refining and in the manufacturing '
      'and selling of refined oil products.';

  // ---- Company overview ----------------------------------------------------
  // ---- About Ranjana (supplied text, use verbatim) ------------------------
  static const aboutEyebrow = 'About Ranjana';
  static const aboutTitle = 'Building value through responsible recycling.';
  static const aboutParagraphs = [
    'Ranjana Group of Industries was established in 2020 by Jaisingh K. '
        'Chavhan, Vijaysingh K. Chavhan and Vikramsingh Chavhan.',
    'The company focuses on processing domestically sourced used oil and '
        'manufacturing three product categories: Recycled Re-Refined Base Oil '
        '(RRBO), lubricants and grease. Its operations bring together oil '
        'recovery, processing and product manufacturing under one roof.',
  ];
  static const capabilities = [
    (
      number: '01',
      title: 'Domestic sourcing',
      body: 'Used oil sourced from across India.',
    ),
    (
      number: '02',
      title: 'In-house capabilities',
      body: 'Processing and manufacturing at the facility.',
    ),
  ];

  static final keyFacts = <KeyFigure>[
    (label: 'Established', value: CompanyInfo.yearEstablished),
    (label: 'Legal entity', value: CompanyInfo.legalEntityName),
    (label: 'Headquarters', value: 'Butibori, Nagpur, Maharashtra'),
    // Target markets are stated in the project brief.
    (label: 'Markets', value: 'India & International'),
  ];

  // ---- Vision & mission ----------------------------------------------------
  /// PLACEHOLDER — BUSINESS DATA REQUIRED (official statements).
  static const String? vision = null;

  /// PLACEHOLDER — BUSINESS DATA REQUIRED (official statements).
  static const String? mission = null;

  // ---- History -------------------------------------------------------------
  static const historyTitle = 'Our journey';
  static const historyIntro =
      'Key milestones in the development of Ranjana Group.';

  /// PLACEHOLDER — BUSINESS DATA REQUIRED: real milestones (year + event).
  static const history = <TimelineEntry>[
    TimelineEntry(),
    TimelineEntry(),
    TimelineEntry(),
  ];

  // ---- Manufacturing expertise -----------------------------------------------
  static const expertiseTitle = 'Manufacturing expertise';
  static const expertiseIntro =
      'The core activities behind our refined oil products.';
  static const expertise = <FeatureItem>[
    (
      icon: Icons.autorenew,
      title: 'Used oil re-refining',
      body: 'Processing used oil so it can return to productive use.',
    ),
    (
      icon: Icons.oil_barrel_outlined,
      title: 'Refined product manufacturing',
      body: 'Manufacturing refined oil products for industrial customers.',
    ),
    (
      icon: Icons.public,
      title: 'Domestic & export supply',
      body: 'Serving business buyers in India and international markets.',
    ),
  ];
}
