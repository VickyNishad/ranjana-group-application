import 'package:flutter/material.dart';

import '../../../../core/widgets/hero_carousel.dart';
import '../content/hero_slides.dart';

/// Homepage hero: full-width carousel fed by [HeroSlides] content.
class HeroCarouselSection extends StatelessWidget {
  const HeroCarouselSection({super.key});

  @override
  Widget build(BuildContext context) {
    return const HeroCarousel(
      key: Key('hero-carousel'),
      slides: HeroSlides.slides,
      semanticLabel: 'Ranjana Group highlights',
    );
  }
}
