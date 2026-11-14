import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/utils/link_launcher.dart';
import '../../domain/client.dart';

/// Client card with consistent dimensions.
///
/// Shows the client name. A logo, description and website appear ONLY for
/// verified clients (see [Client.publicLogo] etc.) — unverified entries are
/// names only.
class ClientCard extends StatelessWidget {
  const ClientCard({super.key, required this.client});

  final Client client;

  static const double logoHeight = 48;
  static const double minHeight = 132;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final logo = client.publicLogo;
    final description = client.publicDescription;
    final website = client.publicWebsite;

    return Container(
      constraints: const BoxConstraints(minHeight: minHeight),
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.white,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (logo != null)
            SizedBox(
              height: logoHeight,
              child: Image.asset(
                logo,
                fit: BoxFit.contain,
                semanticLabel: '${client.name} logo',
              ),
            )
          else
            Text(
              client.name,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: AppTypography.headingFamily,
                fontWeight: FontWeight.w700,
                fontSize: 22,
                height: 1.2,
                letterSpacing: 0.5,
                color: AppColors.navy,
              ),
            ),
          if (description != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              description,
              textAlign: TextAlign.center,
              style: text.bodySmall,
            ),
          ],
          if (website != null)
            TextButton(
              onPressed: () => openExternalUrl(website),
              child: Text(
                'Visit website',
                semanticsLabel: '${client.name} website',
              ),
            ),
        ],
      ),
    );
  }
}
