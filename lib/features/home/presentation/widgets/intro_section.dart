import 'package:flutter/material.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/arrow_link.dart';
import '../../../../core/widgets/section_heading.dart';
import '../../../../core/widgets/site_section.dart';
import '../../../../core/widgets/split_layout.dart';
import '../content/home_content.dart';
import 'who_we_are_gallery.dart';

/// Company introduction. (Key figures live in the Achievements section.)
class IntroSection extends StatelessWidget {
  const IntroSection({super.key});

  @override
  Widget build(BuildContext context) {
    return SiteSection(
      semanticLabel: 'Company introduction',
      child: SplitLayout(
        startFlex: 6,
        endFlex: 5,
        start: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionHeading(
              eyebrow: HomeContent.introEyebrow,
              title: HomeContent.introTitle,
            ),
            // Lead paragraph slightly larger and darker; the rest as calm
            // body copy with generous line spacing, at a reading width.
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 620),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var i = 0; i < HomeContent.introParagraphs.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.md),
                      child: Text.rich(
                        _withBold(
                          HomeContent.introParagraphs[i],
                          i == 0
                              ? Theme.of(context).textTheme.bodyLarge?.copyWith(
                                  fontSize: 17,
                                  height: 1.7,
                                  color: AppColors.textPrimary,
                                )
                              : Theme.of(
                                  context,
                                ).textTheme.bodyMedium?.copyWith(
                                  fontSize: 15.5,
                                  height: 1.75,
                                  color: AppColors.textSecondary,
                                ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            ArrowLink(label: 'About Ranjana Group', path: AppRoutes.about.path),
          ],
        ),
        end: const WhoWeAreGallery(),
      ),
    );
  }
}

/// Splits [text] on *asterisks*: odd segments are bold.
TextSpan _withBold(String text, TextStyle? style) {
  final parts = text.split('*');
  return TextSpan(
    style: style,
    children: [
      for (var i = 0; i < parts.length; i++)
        if (parts[i].isNotEmpty)
          TextSpan(
            text: parts[i],
            style: i.isOdd
                ? const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  )
                : null,
          ),
    ],
  );
}
