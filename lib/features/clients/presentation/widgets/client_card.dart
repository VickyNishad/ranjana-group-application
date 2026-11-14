import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/utils/link_launcher.dart';
import '../../domain/client.dart';

/// Client card with consistent, generous dimensions:
/// logo area → name → full company name → public profile.
///
/// * Logo: shown only for verified clients with a permitted logo file;
///   otherwise a fixed-size "Logo — permission required" frame.
/// * Profile: neutral public information about the company.
/// * Relationship description and website: verified clients only.
class ClientCard extends StatelessWidget {
  const ClientCard({super.key, required this.client});

  final Client client;

  static const double logoBoxHeight = 88;
  static const double minHeight = 300;
  static const logoPendingLabel = 'Logo — permission required';

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final logo = client.publicLogo;
    final description = client.publicDescription;
    final website = client.publicWebsite;

    return Container(
      constraints: const BoxConstraints(minHeight: minHeight),
      decoration: BoxDecoration(
        color: AppColors.white,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Logo area (fixed height so every card lines up).
          Container(
            key: const Key('client-logo-box'),
            height: logoBoxHeight,
            color: AppColors.lightGrey,
            padding: const EdgeInsets.all(AppSpacing.md),
            alignment: Alignment.center,
            child: logo != null
                ? Image.asset(
                    logo,
                    fit: BoxFit.contain,
                    semanticLabel: '${client.name} logo',
                  )
                : Semantics(
                    label: '${client.name}: $logoPendingLabel',
                    excludeSemantics: true,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.image_outlined,
                          color: AppColors.inkMuted,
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
          Container(height: 2, color: AppColors.gold),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    client.name,
                    style: const TextStyle(
                      fontFamily: AppTypography.headingFamily,
                      fontWeight: FontWeight.w700,
                      fontSize: 24,
                      height: 1.2,
                      color: AppColors.navy,
                    ),
                  ),
                ),
                if (client.legalName != null) ...[
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    client.legalName!,
                    style: text.labelMedium?.copyWith(
                      color: AppColors.goldText,
                    ),
                  ),
                ],
                if (client.profile != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    client.profile!,
                    key: const Key('client-profile'),
                    style: text.bodyMedium,
                  ),
                ],
                if (description != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Text(description, style: text.bodyMedium),
                ],
                if (website != null)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.xs),
                    child: TextButton(
                      onPressed: () => openExternalUrl(website),
                      style: TextButton.styleFrom(padding: EdgeInsets.zero),
                      child: Text(
                        'Visit website',
                        semanticsLabel: '${client.name} website',
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
