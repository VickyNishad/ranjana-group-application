import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/constants/site_images.dart';
import '../../../../core/widgets/site_image_view.dart';
import '../../../../core/widgets/site_section.dart';
import '../../../../core/widgets/split_layout.dart';
import '../content/home_content.dart';

/// Hero: headline + CTAs beside a refinery image (placeholder until real
/// photography is supplied). Stacks on phones/tablets.
class HomeHero extends StatelessWidget {
  const HomeHero({super.key});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return SiteSection(
      tone: SectionTone.navy,
      verticalScale: 1.1,
      reveal: false, // above the fold: show immediately
      semanticLabel: 'Introduction',
      child: SplitLayout(
        startFlex: 6,
        endFlex: 5,
        start: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(width: 56, height: 3, color: AppColors.gold),
            const SizedBox(height: AppSpacing.lg),
            Semantics(
              header: true,
              child: Text(
                HomeContent.heroHeadline,
                style: text.displayLarge?.copyWith(color: AppColors.white),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              HomeContent.heroSupporting,
              style: text.bodyLarge?.copyWith(color: AppColors.onNavyMuted),
            ),
            const SizedBox(height: AppSpacing.xl),
            Wrap(
              spacing: AppSpacing.md,
              runSpacing: AppSpacing.md,
              children: [
                FilledButton(
                  onPressed: () => context.go(AppRoutes.products.path),
                  child: const Text(HomeContent.heroPrimaryCta),
                ),
                OutlinedButton(
                  onPressed: () => context.go(AppRoutes.contact.path),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.white,
                    side: const BorderSide(color: AppColors.white, width: 1.5),
                  ),
                  child: const Text(HomeContent.heroSecondaryCta),
                ),
              ],
            ),
          ],
        ),
        end: const SiteImageView(
          key: Key('hero-image'),
          semanticLabel: 'Ranjana Group refinery plant',
          image: SiteImages.refinery,
          icon: Icons.factory_outlined,
          aspectRatio: 4 / 3,
        ),
      ),
    );
  }
}
