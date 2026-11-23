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
    'assets/images/products/base-oil.jpg',
    alt: 'Ranjana base oil samples in two glass beakers',
    isSample: false,
  );
  static const lubricants = SiteImage(
    'assets/images/products/lubricant-oil.jpg',
    alt: 'Ranjana lubricant oil sample in a glass beaker',
    isSample: false,
  );
  static const grease = SiteImage(
    'assets/images/products/grease.jpg',
    alt: 'Ranjana grease samples in two tubs',
    isSample: false,
  );

  /// Ranjana banner artwork: oil and grease samples beside a branded drum.
  static const oilsBanner = SiteImage(
    'assets/images/hero-oils.jpg',
    wideAsset: 'assets/images/hero-oils-wide.jpg',
    ultraWideAsset: 'assets/images/hero-oils-xwide.jpg',
    alt:
        'Beakers of base oil, tubs of grease and a blue Ranjana Group of '
        'Industries drum in a re-refining plant, framed by golden oil',
    isSample: false,
  );

  // ---- Who We Are: real Ranjana Group site photos -------------------------
  static const whoWeAre1 = SiteImage(
    'assets/images/about/who_we_are_1.jpg',
    alt: 'Ranjana Group plant yard with storage tanks and production sheds',
    isSample: false,
  );
  static const whoWeAre2 = SiteImage(
    'assets/images/about/who_we_are_2.jpg',
    alt: 'Oil tanker trucks parked at the Ranjana Group facility',
    isSample: false,
  );
  static const whoWeAre3 = SiteImage(
    'assets/images/about/who_we_are_3.jpg',
    alt: 'Re-refining reactors and walkways inside the Ranjana Group plant',
    isSample: false,
  );
  static const whoWeAre4 = SiteImage(
    'assets/images/about/who_we_are_4.jpg',
    alt: 'Process piping and heat exchangers on the Ranjana Group plant floor',
    isSample: false,
  );

  /// Oil testing laboratory scene (carousel slide 3).
  static const laboratoryHero = SiteImage(
    'assets/images/hero-laboratory.jpg',
    alt:
        'Technicians testing oil samples in a laboratory, with beakers of '
        'base oil and bowls of grease in front',
    isSample: false,
  );

  /// Ranjana Group re-refining plant interior (carousel slide 4), 16:9.
  static const plantHero = SiteImage(
    'assets/images/hero-plant.jpg',
    alt:
        'Re-refining process equipment, piping and oil drums inside the '
        'Ranjana Group plant',
    isSample: false,
  );

  /// Homepage carousel banners (finished artwork with built-in text).
  static const carouselBanner1 = SiteImage(
    'assets/images/carousel-1.jpg',
    alt:
        "India's leading manufacturer of Re-Refined Base Oil (RRBO), "
        'high-performance lubricants and grease: Ranjana Group drum, oil '
        'samples and grease in a re-refining plant',
    isSample: false,
  );
  static const carouselBanner2 = SiteImage(
    'assets/images/carousel-2.jpg',
    alt:
        'Giving used oil a new purpose: Ranjana Group recycling and refining '
        'process, sustainability approach and products',
    isSample: false,
  );

  static const carouselBanner3 = SiteImage(
    'assets/images/carousel-3.jpg',
    alt:
        'Quality assured at every stage: Ranjana Group in-house laboratory '
        'and quality testing',
    isSample: false,
  );

  /// Ranjana Group storage tank farm (About page banner).
  static const aboutBanner = SiteImage(
    'assets/images/about/about-banner.jpg',
    alt: 'Storage tanks and oil drums at the Ranjana Group plant',
    isSample: false,
  );

  /// Ranjana Group in-house laboratory (Quality page banner).
  static const qualityBanner = SiteImage(
    'assets/images/about/quality-banner.jpg',
    alt: 'Technicians at work in the Ranjana Group in-house laboratory',
    isSample: false,
  );

  /// Ranjana Group facility interior (Manufacturing page, infrastructure).
  static const productionInfrastructure = SiteImage(
    'assets/images/about/production-infrastructure.jpg',
    alt: 'Inside the Ranjana Group facility: testing benches and equipment',
    isSample: false,
  );

  static const all = [
    oilsBanner,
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
