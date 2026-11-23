import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/state/motion_providers.dart';
import '../../../../core/widgets/hero_carousel.dart';
import '../../../shell/presentation/widgets/site_shell.dart';
import '../content/hero_slides.dart';

/// Homepage hero: full-screen cinematic carousel fed by [HeroSlides].
/// Runs underneath the floating header, so its content is inset by the
/// header's measured height.
class HeroCarouselSection extends ConsumerWidget {
  const HeroCarouselSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final header = HeaderScope.maybeOf(context);
    final ambient = ref.watch(ambientMotionProvider);

    Widget carousel(double inset) => HeroCarousel(
      key: const Key('hero-carousel'),
      slides: HeroSlides.slides,
      semanticLabel: 'Ranjana Group highlights',
      topInset: inset,
      ambientMotion: ambient,
      // Banner images only: no counter, progress bars, pause or arrows.
      showControls: false,
    );

    if (header == null || !header.extendBehindHeader) return carousel(0);
    return ValueListenableBuilder<double>(
      valueListenable: header.height,
      builder: (_, h, _) => carousel(h),
    );
  }
}
