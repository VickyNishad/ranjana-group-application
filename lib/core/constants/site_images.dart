/// A photograph used on the site.
class SiteImage {
  const SiteImage(this.asset, {required this.alt, this.isSample = true});

  /// Asset path (bundled) or absolute URL.
  final String asset;

  /// Alt text describing what the photo ACTUALLY shows (for stock photos,
  /// never describe them as Ranjana Group facilities).
  final String alt;

  /// True for temporary stock photos. The UI tags these "SAMPLE IMAGE" so
  /// they are never mistaken for Ranjana Group facilities or products.
  final bool isSample;
}

/// Single registry of site photography.
///
/// All current entries are TEMPORARY SAMPLE stock photos (Unsplash License,
/// see assets/images/sample/CREDITS.md). To use real photography, add the
/// file under assets/images/ and replace the entry here with
/// `SiteImage('assets/images/<file>', alt: '…', isSample: false)`.
abstract final class SiteImages {
  static const _dir = 'assets/images/sample';

  static const refinery = SiteImage(
    '$_dir/refinery-columns.jpg',
    alt: 'Refinery distillation columns against a blue sky',
  );
  static const storageTanks = SiteImage(
    '$_dir/storage-tanks.jpg',
    alt: 'Large white industrial storage tanks',
  );
  static const steelTanks = SiteImage(
    '$_dir/steel-tanks.jpg',
    alt: 'Stainless steel process tanks with railings',
  );
  static const usedOilDrums = SiteImage(
    '$_dir/used-drums.jpg',
    alt: 'Stacked used oil drums',
  );
  static const laboratory = SiteImage(
    '$_dir/laboratory.jpg',
    alt: 'Laboratory technician holding a test tube sample',
  );
  static const productionLine = SiteImage(
    '$_dir/production-line.jpg',
    alt: 'Automated production line machinery in a factory',
  );
  static const plantInterior = SiteImage(
    '$_dir/plant-interior.jpg',
    alt: 'Interior of a large industrial plant with overhead cranes',
  );
  static const sustainability = SiteImage(
    '$_dir/sustainability.jpg',
    alt: 'Hands holding a young plant in soil',
  );

  static const all = [
    refinery,
    storageTanks,
    steelTanks,
    usedOilDrums,
    laboratory,
    productionLine,
    plantInterior,
    sustainability,
  ];
}
