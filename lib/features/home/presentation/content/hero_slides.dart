import '../../../../app/router/app_routes.dart';
import '../../../../core/constants/site_images.dart';

/// A call-to-action button on a slide.
class SlideAction {
  const SlideAction(this.label, this.path);
  final String label;
  final String path;
}

/// One hero carousel slide. Content is configurable: replace text and
/// images here when Ranjana Group supplies final copy and photography.
class HeroSlide {
  const HeroSlide({
    required this.headline,
    required this.body,
    required this.image,
    required this.primary,
    this.secondary,
  });

  final String headline;
  final String body;

  /// Background photo (sample stock photos are tagged SAMPLE IMAGE).
  final SiteImage image;
  final SlideAction primary;
  final SlideAction? secondary;
}

/// Homepage carousel slides.
///
/// CONTENT RULES: slide 1 uses the headline and text supplied in the brief;
/// slides 2–3 only restate the brief (used oil re-refining, responsible
/// processing, India + international B2B buyers). No capacities, rankings,
/// certifications or customer claims.
abstract final class HeroSlides {
  static const _explore = SlideAction('Explore Products', '/products');
  static const _quote = SlideAction('Request a Quote', '/contact');

  static const slides = <HeroSlide>[
    HeroSlide(
      headline: 'Transforming Used Oil Into Refined Value.',
      body:
          'Delivering quality-focused refined oil products through '
          'responsible processing and reliable manufacturing.',
      image: SiteImages.refinery,
      primary: _explore,
      secondary: _quote,
    ),
    HeroSlide(
      headline: 'Responsible Used Oil Re-refining',
      body:
          'Returning used oil to productive use through re-refining and '
          'responsible processing.',
      image: SiteImages.usedOilDrums,
      primary: _explore,
      secondary: _quote,
    ),
    HeroSlide(
      headline: 'Base Oil, Lubricants and Grease',
      body:
          'Refined oil products for business buyers in India and '
          'international markets. Request a quotation for your requirement.',
      image: SiteImages.plantInterior,
      primary: _explore,
      secondary: _quote,
    ),
  ];

  /// Paths used by slide actions (validated by tests against the router).
  static final actionPaths = {AppRoutes.products.path, AppRoutes.contact.path};
}
