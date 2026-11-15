import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/constants/company_info.dart';
import '../../../../core/responsive/responsive.dart';
import '../../../../core/utils/contact_links.dart';
import '../../../../core/utils/link_launcher.dart';
import '../../../../core/widgets/image_placeholder.dart';
import '../../../../core/widgets/site_section.dart';
import '../providers/contact_details_provider.dart';

/// Business location. Until an address is supplied this is a labelled
/// placeholder; with an address it offers "Open in Google Maps".
///
/// An embedded interactive map (iframe) can be added once the real address
/// is confirmed; a link avoids loading third-party map scripts/cookies
/// before a privacy review.
class LocationMapPanel extends ConsumerWidget {
  const LocationMapPanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final details = ref.watch(contactDetailsProvider);
    final location = details.mapLocation;
    final text = Theme.of(context).textTheme;

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: SectionTone.white.cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const ImagePlaceholder(
            semanticLabel: 'Map of the Ranjana Group location',
            icon: Icons.map_outlined,
            aspectRatio: 21 / 9,
            caption: 'Map pending',
          ),
          Padding(
            padding: EdgeInsets.all(
              AppSpacing.cardPadding.resolve(context.breakpoint),
            ),
            child: Wrap(
              spacing: AppSpacing.lg,
              runSpacing: AppSpacing.md,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Business location', style: text.titleMedium),
                    Text(
                      CompanyInfo.display(details.address),
                      style: details.address == null
                          ? text.labelMedium?.copyWith(
                              color: AppColors.accentText,
                              fontWeight: FontWeight.w600,
                            )
                          : text.bodyMedium,
                    ),
                  ],
                ),
                if (location != null)
                  OutlinedButton.icon(
                    key: const Key('open-in-maps'),
                    onPressed: () => openExternalUrl(
                      ContactLinks.mapsSearch(location).toString(),
                    ),
                    icon: const Icon(Icons.open_in_new),
                    label: const Text('Open in Google Maps'),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
