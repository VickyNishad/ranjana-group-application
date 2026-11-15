import '../../../../app/router/app_routes.dart';
import '../../../../core/constants/site_images.dart';
import '../../../../core/widgets/hero_carousel.dart';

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
      highlight: 'Refined Value.',
      body:
          'Delivering quality-focused refined oil products through '
          'responsible processing and reliable manufacturing.',
      image: SiteImages.refinery,
      primary: _explore,
      secondary: _quote,
    ),
    HeroSlide(
      headline: 'Giving Used Oil a Second Life',
      highlight: 'Second Life',
      body:
          'Returning used oil to productive use through re-refining and '
          'responsible processing.',
      image: SiteImages.usedOilDrums,
      primary: _explore,
      secondary: _quote,
    ),
    HeroSlide(
      headline: 'Base Oil, Lubricants and Grease',
      highlight: 'Lubricants and Grease',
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
