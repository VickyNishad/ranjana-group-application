import 'package:flutter/material.dart';

import '../../../../core/widgets/feature_card.dart';
import '../../../../core/widgets/key_figures.dart';

typedef ProcessStep = ({IconData icon, String title, String body});
typedef FacilityArea = ({IconData icon, String label, String? detail});

/// Manufacturing & Infrastructure page copy.
///
/// Process steps and copy supplied by Ranjana Group (Nov 2026). Capacities
/// and other figures stay null (hidden) until supplied.
abstract final class ManufacturingContent {
  // ---- Refinery overview ---------------------------------------------------
  static const overviewTitle = 'Refinery overview';
  static const overviewBody =
      'We source used oil from across India and process it through our '
      'in-house manufacturing facilities at MIDC Butibori, Nagpur. Our '
      'operations bring together oil recovery, processing and product '
      'manufacturing under one roof, producing Re-Refined Base Oil (RRBO), '
      'lubricants and grease for industrial applications.';
  static const overviewFigures = <KeyFigure>[
    (label: 'Plant location', value: 'MIDC Butibori, Nagpur'),
    (label: 'Processing capacity', value: null),
    (label: 'Storage capacity', value: null),
    (label: 'Site area', value: null),
  ];

  // ---- Processing capabilities ---------------------------------------------
  static const processTitle = 'Processing capabilities';
  static const processIntro =
      'Used oil is processed through key stages such as dehydration, '
      'filtration, distillation, re-refining and blending.';
  static const processSteps = <ProcessStep>[
    (
      icon: Icons.local_shipping_outlined,
      title: 'Collection',
      body: 'Sourcing used oil domestically from across India.',
    ),
    (
      icon: Icons.water_drop_outlined,
      title: 'Dehydration',
      body: 'Removing water content for efficient processing.',
    ),
    (
      icon: Icons.local_fire_department_outlined,
      title: 'Distillation',
      body: 'Separating oil components to recover valuable base oil.',
    ),
    (
      icon: Icons.filter_alt_outlined,
      title: 'Filtration',
      body: 'Removing suspended impurities.',
    ),
    (
      icon: Icons.science_outlined,
      title: 'Blending',
      body: 'Formulating RRBO, lubricants and grease.',
    ),
  ];

  // ---- Machinery -----------------------------------------------------------
  static const machineryTitle = 'Machinery & equipment';
  static const machineryIntro =
      'Equipment used across processing, testing and handling at our '
      'facility.';
  static const machineryGroups = <FeatureItem>[
    (
      icon: Icons.precision_manufacturing_outlined,
      title: 'Processing equipment',
      body: 'Equipment used to re-refine used oil into refined products.',
    ),
    (
      icon: Icons.biotech_outlined,
      title: 'Testing equipment',
      body: 'Instruments used to test incoming material and finished products.',
    ),
    (
      icon: Icons.inventory_2_outlined,
      title: 'Handling & packaging',
      body: 'Equipment for material handling, filling and dispatch.',
    ),
  ];

  // ---- Production infrastructure --------------------------------------------
  static const infraTitle = 'Production infrastructure';
  static const infraIntro =
      'An overview of the facilities behind our refined oil products.';
  static const facilityAreas = <FacilityArea>[
    (
      icon: Icons.factory_outlined,
      label: 'Refinery & processing plant',
      detail: null,
    ),
    (icon: Icons.warehouse_outlined, label: 'Storage area', detail: null),
    (icon: Icons.biotech_outlined, label: 'Laboratory', detail: null),
    (
      icon: Icons.local_shipping_outlined,
      label: 'Packaging & dispatch',
      detail: null,
    ),
  ];

  // ---- Storage -------------------------------------------------------------
  static const storageTitle = 'Storage facilities';
  static const storageBody =
      'Tank storage for incoming used oil and finished refined products, '
      'with drum handling for dispatch.';
  static const storageFigures = <KeyFigure>[
    (label: 'Raw material storage', value: null),
    (label: 'Finished product storage', value: null),
    (label: 'Storage tanks', value: null),
    (label: 'Dispatch capacity', value: null),
  ];
}
