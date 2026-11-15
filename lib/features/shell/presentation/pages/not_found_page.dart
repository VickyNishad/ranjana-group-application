import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/responsive/responsive.dart';
import '../widgets/site_page.dart';

class NotFoundPage extends StatelessWidget {
  const NotFoundPage({super.key});

  @override
  Widget build(BuildContext context) {
    final bp = context.breakpoint;
    final text = Theme.of(context).textTheme;

    return SitePage(
      sections: [
        Padding(
          padding: EdgeInsets.symmetric(
            vertical: AppSpacing.sectionVertical.resolve(bp) * 1.5,
          ),
          child: ContentContainer(
            maxWidth: AppSpacing.readingWidth,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('ERROR 404', style: text.labelSmall),
                const SizedBox(height: AppSpacing.md),
                Semantics(
                  container: true,
                  header: true,
                  child: Text('Page not found', style: text.headlineLarge),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  'The page you are looking for does not exist or may have moved.',
                  style: text.bodyLarge,
                ),
                const SizedBox(height: AppSpacing.xl),
                Wrap(
                  spacing: AppSpacing.md,
                  runSpacing: AppSpacing.md,
                  children: [
                    FilledButton(
                      onPressed: () => context.go(AppRoutes.home.path),
                      child: const Text('Back to Home'),
                    ),
                    OutlinedButton(
                      onPressed: () => context.go(AppRoutes.products.path),
                      child: const Text('View Products'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
