import 'package:flutter/material.dart';

import '../../../../core/widgets/feature_card.dart';
import '../../../../core/widgets/key_figures.dart';

typedef ProcessStep = ({IconData icon, String title, String body});
typedef FacilityArea = ({IconData icon, String label, String? detail});

/// Manufacturing & Infrastructure page copy.
///
/// CONTENT RULES: the process below is a GENERIC used-oil re-refining flow
/// and is labelled "to be confirmed" on screen. All capacities, locations,
/// equipment and storage details are null until verified data is supplied.
abstract final class ManufacturingContent {
  // ---- Refinery overview ---------------------------------------------------
  static const overviewTitle = 'Refinery overview';
  static const overviewBody =
      'Ranjana Group re-refines used oil and manufactures refined oil '
      'products for business customers in India and international markets. '
      'Details of the refinery site, processing capacity and operations will '
      'be published here once confirmed.';
  static const overviewFigures = <KeyFigure>[
    (label: 'Plant location', value: null),
    (label: 'Processing capacity', value: null),
    (label: 'Storage capacity', value: null),
    (label: 'Site area', value: null),
  ];

  // ---- Processing capabilities ---------------------------------------------
  static const processTitle = 'Processing capabilities';
  static const processIntro =
      'A typical used oil re-refining flow. The exact Ranjana Group process '
      'stages, technology and controls are to be confirmed.';
  static const processSteps = <ProcessStep>[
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

  // ---- Machinery -----------------------------------------------------------
  static const machineryTitle = 'Machinery & equipment';
  static const machineryIntro =
      'Equipment used across processing, testing and handling. Specific '
      'machinery, makes and capacities will be listed once confirmed.';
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
      'Storage for incoming used oil and finished refined products. Storage '
      'types and capacities will be published once confirmed.';
  static const storageFigures = <KeyFigure>[
    (label: 'Raw material storage', value: null),
    (label: 'Finished product storage', value: null),
    (label: 'Storage tanks', value: null),
    (label: 'Dispatch capacity', value: null),
  ];
}
