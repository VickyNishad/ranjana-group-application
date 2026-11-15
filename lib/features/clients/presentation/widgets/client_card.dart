import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_buttons.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_effects.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/state/site_links_providers.dart';
import '../../domain/client.dart';

/// Client card: logo → short name → official company name → general
/// description → official website link (→ preview-only status chips).
///
/// * Logo: rendered only with written permission
///   ([ImagePermissionStatus.granted]); otherwise a fixed-size
///   "Logo — permission required" frame in preview builds
///   (omitted on the live site). Logos are never stretched
///   (`BoxFit.contain`).
/// * Height: the marquee gives every card the tallest card's height; the
///   website link is pinned to the bottom so cards line up.
class ClientCard extends ConsumerWidget {
  const ClientCard({super.key, required this.client, this.showStatus = false});

  final Client client;

  /// Show permission / verification chips (preview builds only).
  final bool showStatus;

  static const double logoBoxHeight = 72;
  static const logoPendingLabel = 'Logo — permission required';
  static const websiteLabel = 'Official website';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final logo = client.displayLogo;
    final website = client.websiteUri;

    return Container(
      key: Key('client-card-${client.id}'),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.white,
        border: Border.all(color: AppColors.border),
        borderRadius: const BorderRadius.all(
          Radius.circular(AppSpacing.radiusMd),
        ),
        boxShadow: AppEffects.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Live site without an approved logo: no empty frame. Preview
          // builds keep the "permission required" frame as a reminder.
          if (logo != null || showStatus)
            Container(
              key: const Key('client-logo-box'),
              height: logoBoxHeight,
              color: AppColors.surfaceMuted,
              padding: const EdgeInsets.all(AppSpacing.md),
              alignment: Alignment.center,
              child: logo != null
                  ? Image.asset(
                      logo,
                      fit: BoxFit.contain, // keep original proportions
                      semanticLabel: '${client.companyName} logo',
                    )
                  : Semantics(
                      label: '${client.shortName}: $logoPendingLabel',
                      excludeSemantics: true,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.image_outlined,
                            color: AppColors.textMuted,
                            size: 20,
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Flexible(
                            child: Text(
                              logoPendingLabel,
                              style: text.bodySmall?.copyWith(fontSize: 12),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ],
                      ),
                    ),
            ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    container: true,
                    header: true,
                    child: Text(
                      client.shortName,
                      style: text.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    client.companyName,
                    style: text.labelMedium?.copyWith(
                      color: AppColors.accentText,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  // Two lines keep cards compact; the full text is in the
                  // tooltip and is read in full by screen readers.
                  Tooltip(
                    message: client.shortDescription,
                    waitDuration: const Duration(milliseconds: 400),
                    child: Text(
                      client.shortDescription,
                      key: const Key('client-description'),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodySmall?.copyWith(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                  const Spacer(),
                  if (website != null)
                    Padding(
                      padding: const EdgeInsets.only(top: AppSpacing.xs),
                      child: TextButton.icon(
                        key: Key('client-website-${client.id}'),
                        onPressed: () => ref.read(externalUrlOpenerProvider)(
                          website.toString(),
                        ),
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                          foregroundColor: AppColors.accentText,
                        ).merge(AppButtons.small),
                        iconAlignment: IconAlignment.end,
                        icon: const Icon(Icons.open_in_new),
                        label: Text(
                          websiteLabel,
                          semanticsLabel:
                              '${client.companyName} official website '
                              '(opens in a new tab)',
                        ),
                      ),
                    ),
                  if (showStatus) ...[
                    const SizedBox(height: AppSpacing.xs),
                    Wrap(
                      spacing: AppSpacing.xs,
                      runSpacing: AppSpacing.xs,
                      children: [
                        _StatusChip(
                          'Logo permission: '
                          '${client.imagePermissionStatus.label}',
                        ),
                        _StatusChip(
                          client.isPublishable
                              ? 'Relationship verified'
                              : 'Relationship unverified',
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip(this.label);
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: const BoxDecoration(
        color: AppColors.noticeBg,
        borderRadius: BorderRadius.all(Radius.circular(AppSpacing.radiusXs)),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: AppColors.noticeText,
          fontSize: 11,
          letterSpacing: 0.2,
        ),
      ),
    );
  }
}
