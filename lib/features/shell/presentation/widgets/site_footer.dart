import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/constants/company_info.dart';
import '../../../../core/responsive/responsive.dart';
import '../../../../core/widgets/site_section.dart';
import '../../../../core/widgets/social_media_links.dart';
import '../../../contact/presentation/widgets/contact_channels.dart';
import '../nav_items.dart';
import 'brand_wordmark.dart';
import 'floating_actions_layer.dart';

/// Site-wide footer. Contact details come from [CompanyInfo]; unknown values
/// show the standard placeholder and are not rendered as links.
class SiteFooter extends StatelessWidget {
  const SiteFooter({super.key});

  @override
  Widget build(BuildContext context) {
    final bp = context.breakpoint;
    final text = Theme.of(context).textTheme;

    return Semantics(
      container: true,
      label: 'Footer',
      child: DecoratedBox(
        // Solid deep navy; a hairline separates it from dark sections.
        decoration: BoxDecoration(
          color: AppColors.primaryDark,
          border: Border(
            top: BorderSide(color: AppColors.white.withValues(alpha: 0.06)),
          ),
        ),
        child: Padding(
          padding: EdgeInsets.only(
            top: AppSpacing.sectionVertical.resolve(bp) * 0.75,
            // Keeps the last footer line clear of the floating WhatsApp
            // button when scrolled to the very end.
            bottom: FloatingActionsScope.reservedBottomOf(context),
          ),
          child: ContentContainer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const ResponsiveGrid(
                  columns: ResponsiveValue(mobile: 1, tablet: 2, laptop: 4),
                  runSpacing: AppSpacing.xl,
                  spacing: AppSpacing.xl,
                  children: [
                    _BrandColumn(),
                    _LinkColumn(
                      title: 'Company',
                      links: SiteNavigation.footerCompany,
                    ),
                    _LinkColumn(
                      title: 'Explore',
                      links: SiteNavigation.footerExplore,
                    ),
                    _ContactColumn(),
                  ],
                ),
                const SizedBox(height: AppSpacing.xxl),
                Divider(color: AppColors.white.withValues(alpha: 0.08)),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    runSpacing: AppSpacing.xs,
                    spacing: AppSpacing.lg,
                    children: [
                      Text(
                        '© ${DateTime.now().year} ${CompanyInfo.legalEntityName ?? CompanyInfo.brandName}. All rights reserved.',
                        style: text.bodySmall?.copyWith(
                          color: AppColors.onPrimaryMuted,
                        ),
                      ),
                      Wrap(
                        spacing: AppSpacing.lg,
                        children: [
                          for (final link in SiteNavigation.legal)
                            _FooterLink(
                              label: link.label,
                              path: link.path,
                              small: true,
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BrandColumn extends StatelessWidget {
  const _BrandColumn();

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const BrandWordmark(),
        const SizedBox(height: AppSpacing.md),
        Text(
          CompanyInfo.tagline,
          style: text.titleMedium?.copyWith(color: AppColors.white),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          'Used oil re-refining and refined oil products manufacturing.',
          style: text.bodySmall?.copyWith(color: AppColors.onPrimaryMuted),
        ),
        const SocialMediaLinks(
          title: 'Follow us',
          verifiedOnly: true,
          padding: EdgeInsets.only(top: AppSpacing.lg),
        ),
      ],
    );
  }
}

class _ColumnTitle extends StatelessWidget {
  const _ColumnTitle(this.title);
  final String title;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      header: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title.toUpperCase(),
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: AppColors.white.withValues(alpha: 0.72),
            ),
          ),
        ],
      ),
    );
  }
}

class _LinkColumn extends StatelessWidget {
  const _LinkColumn({required this.title, required this.links});

  final String title;
  final List<NavLink> links;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _ColumnTitle(title),
        const SizedBox(height: AppSpacing.sm),
        for (final link in links)
          _FooterLink(label: link.label, path: link.path),
      ],
    );
  }
}

class _FooterLink extends StatelessWidget {
  const _FooterLink({
    required this.label,
    required this.path,
    this.small = false,
  });

  final String label;
  final String path;
  final bool small;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return TextButton(
      onPressed: () => context.go(path),
      style:
          TextButton.styleFrom(
            overlayColor: Colors.transparent,
            minimumSize: const Size(0, 40),
            // 40 px tall rows; no sideways tap padding, so short labels
            // (e.g. "News") stay left-aligned with the rest.
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            padding: const EdgeInsets.symmetric(horizontal: 0),
            alignment: Alignment.centerLeft,
            textStyle: text.bodySmall?.copyWith(
              fontSize: small ? 13 : 14,
              fontWeight: FontWeight.w400,
            ),
          ).copyWith(
            // Light-grey links; orange on hover / keyboard focus.
            foregroundColor: WidgetStateProperty.resolveWith(
              (s) =>
                  s.contains(WidgetState.hovered) ||
                      s.contains(WidgetState.focused) ||
                      s.contains(WidgetState.pressed)
                  ? AppColors.accent
                  : AppColors.onPrimaryMuted,
            ),
          ),
      child: Text(label),
    );
  }
}

class _ContactColumn extends StatelessWidget {
  const _ContactColumn();

  @override
  Widget build(BuildContext context) {
    // Same channel logic as the Contact page: links only for real values.
    return const SectionToneScope(
      tone: SectionTone.navy,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _ColumnTitle('Contact'),
          SizedBox(height: AppSpacing.sm),
          ContactChannelList(compact: true),
        ],
      ),
    );
  }
}
