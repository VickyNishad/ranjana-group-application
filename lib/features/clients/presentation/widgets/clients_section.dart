import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/responsive/responsive.dart';
import '../../../../core/widgets/section_heading.dart';
import '../../../../core/widgets/site_section.dart';
import '../../domain/client.dart';
import '../content/clients_content.dart';
import '../providers/clients_provider.dart';
import 'client_card.dart';

/// Major Clients section.
///
/// Production builds: renders NOTHING (not even spacing) until at least one
/// client is verified. Preview builds: shows unverified names under a
/// prominent "UNVERIFIED — NOT FOR PUBLICATION" banner.
class ClientsSection extends ConsumerWidget {
  const ClientsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final clients = ref.watch(visibleClientsProvider);
    if (clients.isEmpty) return const SizedBox.shrink();

    return SiteSection(
      key: const Key('clients-section'),
      semanticLabel: 'Major clients',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (ClientVisibility.needsUnverifiedBanner(clients)) ...[
            const _UnverifiedBanner(),
            const SizedBox(height: AppSpacing.xl),
          ],
          const SectionHeading(
            eyebrow: ClientsContent.eyebrow,
            title: ClientsContent.title,
            intro: ClientsContent.intro,
          ),
          const SizedBox(height: AppSpacing.xl),
          ResponsiveGrid(
            columns: const ResponsiveValue(
              xs: 2,
              mobile: 2,
              tablet: 3,
              laptop: 5,
            ),
            minItemWidth: 120,
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.md,
            alignment: WrapAlignment.center,
            children: [for (final c in clients) ClientCard(client: c)],
          ),
        ],
      ),
    );
  }
}

class _UnverifiedBanner extends StatelessWidget {
  const _UnverifiedBanner();

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Semantics(
      container: true,
      child: Container(
        key: const Key('clients-unverified-banner'),
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.error.withValues(alpha: 0.08),
          border: const Border(
            left: BorderSide(color: AppColors.error, width: 4),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.warning_amber_rounded, color: AppColors.error),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    ClientVisibility.unverifiedBanner,
                    style: text.titleMedium?.copyWith(color: AppColors.error),
                  ),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    'Preview only. These names are shown for layout review. '
                    'Client relationships and permission to publish them '
                    'have not been confirmed. This section is hidden in '
                    'production builds.',
                    style: text.bodySmall?.copyWith(color: AppColors.ink),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
