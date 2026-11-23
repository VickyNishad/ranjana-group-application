import 'package:flutter/material.dart';

import '../../../../core/widgets/feature_card.dart';
import '../../../manufacturing/presentation/content/manufacturing_content.dart';

/// Quality & Certifications page copy.
///
/// CONTENT RULES: sections describe what each quality area covers. The
/// specific tests, instruments, standards and procedures used by Ranjana
/// Group are not stated until confirmed. Certifications come only from
/// `verifiedCertifications` (currently empty).
abstract final class QualityContent {
  static const intro =
      'How refined oil product quality is assured, tested and controlled — '
      'from incoming material to dispatch.';

  // ---- Quality assurance ----------------------------------------------------
  static const qaTitle = 'Quality assurance';
  static const qaBody =
      'Our in-house laboratory plays an important role in our manufacturing '
      'process. Through product testing and quality checks, we focus on '
      'maintaining consistency and delivering dependable RRBO, lubricants '
      'and grease for industrial applications.';

  // ---- Laboratory testing ------------------------------------------------------
  static const labTitle = 'Laboratory testing';
  static const labIntro =
      'Dedicated laboratory facilities for product testing at each stage of '
      'production.';
  static const labStages = <FeatureItem>[
    (
      icon: Icons.input,
      title: 'Incoming material',
      body: 'Assessment of used oil before it enters processing.',
    ),
    (
      icon: Icons.sync,
      title: 'In-process checks',
      body: 'Monitoring during processing to keep output on specification.',
    ),
    (
      icon: Icons.verified_outlined,
      title: 'Finished product',
      body: 'Testing of refined products against their specifications.',
    ),
  ];

  // ---- Quality control ----------------------------------------------------------
  static const qcTitle = 'Quality control';
  static const qcIntro =
      'Monitoring product quality during manufacturing, before a batch is '
      'released.';
  static const qcSteps = <ProcessStep>[
    (
      icon: Icons.colorize_outlined,
      title: 'Sampling',
      body: 'Representative samples are drawn from each batch.',
    ),
    (
      icon: Icons.biotech_outlined,
      title: 'Testing',
      body: 'Samples are tested for the product’s key properties.',
    ),
    (
      icon: Icons.rule_outlined,
      title: 'Review',
      body: 'Results are compared with the product specification.',
    ),
    (
      icon: Icons.local_shipping_outlined,
      title: 'Release',
      body: 'Only conforming batches are released for dispatch.',
    ),
  ];

  // ---- Certifications ------------------------------------------------------------
  static const certTitle = 'Certifications';
  static const certEmpty =
      'Certifications will be listed here only once verified certificate '
      'documents are provided.';
}
