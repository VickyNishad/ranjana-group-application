import 'package:flutter/material.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/constants/site_images.dart';
import '../../../../core/widgets/hero_carousel.dart';

/// Homepage carousel: finished banner images supplied by Ranjana Group
/// (Nov 2026). The text is part of each image, so the slides show the
/// image only — no headline, paragraph or buttons on top. They rotate every
/// 10 seconds and loop from the last back to the first.
abstract final class HeroSlides {
  static const _explore = SlideAction('Explore Products', '/products');
  static const _quote = SlideAction('Request a Quote', '/contact');

  /// Pixel size of the banner artwork (both images share it).
  static const _bannerSize = Size(2400, 1340);

  static const slides = <HeroSlide>[
    HeroSlide(
      headline: "India's Leading Manufacturer of Re-Refined Base Oil (RRBO)",
      body: 'High-Performance Lubricants & Grease',
      image: SiteImages.carouselBanner1,
      imageOnly: true,
      canvasSize: _bannerSize,
      primary: _explore,
      secondary: _quote,
    ),
    HeroSlide(
      headline: 'Giving Used Oil a New Purpose',
      body: 'Our recycling and refining process',
      image: SiteImages.carouselBanner2,
      imageOnly: true,
      canvasSize: _bannerSize,
      primary: _explore,
      secondary: _quote,
    ),
    HeroSlide(
      headline: 'Quality Assured at Every Stage',
      body: 'In-House Laboratory & Quality Testing',
      image: SiteImages.carouselBanner3,
      imageOnly: true,
      canvasSize: _bannerSize,
      primary: _explore,
      secondary: _quote,
    ),
  ];

  /// Paths used by slide actions (validated by tests against the router).
  static final actionPaths = {AppRoutes.products.path, AppRoutes.contact.path};
}
