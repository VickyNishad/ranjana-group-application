/// A photograph used on the site.
class SiteImage {
  const SiteImage(
    this.asset, {
    required this.alt,
    this.isSample = true,
    this.wideAsset,
    this.ultraWideAsset,
  });

  /// Asset path (bundled) or absolute URL.
  final String asset;

  /// Optional higher-resolution variant (≥1920 px) used when the image is
  /// rendered wider than [wideThreshold] physical pixels (e.g. full-width
  /// hero on large screens). Same photo, same licence.
  final String? wideAsset;

  /// Optional 2560 px variant for very large screens (rendered wider than
  /// [ultraWideThreshold] physical pixels). Same photo, same licence.
  final String? ultraWideAsset;

  /// Physical pixel width above which [wideAsset] is preferred.
  static const double wideThreshold = 1280;

  /// Physical pixel width above which [ultraWideAsset] is preferred.
  static const double ultraWideThreshold = 1920;

  /// Asset to load for a given rendered width (logical px × device ratio).
  String assetFor(double physicalWidth) {
    if (ultraWideAsset != null && physicalWidth > ultraWideThreshold) {
      return ultraWideAsset!;
    }
    return (wideAsset != null && physicalWidth > wideThreshold)
        ? wideAsset!
        : asset;
  }

  /// Alt text describing what the photo ACTUALLY shows (for stock photos,
  /// never describe them as Ranjana Group facilities).
  final String alt;

  /// True for temporary stock photos. The UI tags these "SAMPLE IMAGE" so
  /// they are never mistaken for Ranjana Group facilities or products.
  final bool isSample;

  /// All files backing this image (standard + wide variants).
  List<String> get files => [asset, ?wideAsset, ?ultraWideAsset];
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
    wideAsset: '$_dir/refinery-columns-wide.jpg',
    ultraWideAsset: '$_dir/refinery-columns-xwide.jpg',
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
    wideAsset: '$_dir/used-drums-wide.jpg',
    ultraWideAsset: '$_dir/used-drums-xwide.jpg',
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
    wideAsset: '$_dir/plant-interior-wide.jpg',
    ultraWideAsset: '$_dir/plant-interior-xwide.jpg',
    alt: 'Interior of a large industrial plant with overhead cranes',
  );
  static const sustainability = SiteImage(
    '$_dir/sustainability.jpg',
    alt: 'Hands holding a young plant in soil',
  );

  // ---- Product category images (sample stock photos) ----------------------
  static const baseOil = SiteImage(
    '$_dir/base-oil.jpg',
    alt: 'Golden oil pouring from a metal spout',
  );
  static const lubricants = SiteImage(
    '$_dir/lubricants.jpg',
    alt: 'Close-up of an engine with yellow hoses',
  );
  static const grease = SiteImage(
    '$_dir/grease.jpg',
    alt: 'Heavy industrial gear and drive shaft',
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
    baseOil,
    lubricants,
    grease,
  ];

  /// Looks up a registered image by its standard asset path.
  static SiteImage? byAsset(String asset) {
    for (final i in all) {
      if (i.asset == asset) return i;
    }
    return null;
  }
}
