import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_spacing.dart';
import '../responsive/responsive.dart';

/// Title band at the top of inner pages: eyebrow, H1 and optional intro.
class PageHeader extends StatelessWidget {
  const PageHeader({super.key, required this.title, this.eyebrow, this.intro});

  final String title;
  final String? eyebrow;
  final String? intro;

  @override
  Widget build(BuildContext context) {
    final bp = context.breakpoint;
    final text = Theme.of(context).textTheme;
    final pad = AppSpacing.sectionVertical.resolve(bp) * 0.75;

    return ColoredBox(
      color: AppColors.surfaceMuted,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: pad),
        child: ContentContainer(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (eyebrow != null) ...[
                Row(
                  children: [
                    Container(width: 32, height: 2, color: AppColors.accent),
                    const SizedBox(width: AppSpacing.sm),
                    Flexible(
                      child: Text(
                        eyebrow!.toUpperCase(),
                        style: text.labelSmall,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
              ],
              Semantics(
                container: true,
                header: true,
                child: Text(title, style: text.headlineLarge),
              ),
              if (intro != null) ...[
                const SizedBox(height: AppSpacing.md),
                ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: AppSpacing.readingWidth,
                  ),
                  child: Text(intro!, style: text.bodyLarge),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
