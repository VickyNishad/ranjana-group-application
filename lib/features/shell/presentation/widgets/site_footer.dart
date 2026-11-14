import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/constants/company_info.dart';
import '../../../../core/responsive/responsive.dart';
import '../nav_items.dart';
import 'brand_wordmark.dart';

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
      child: ColoredBox(
        color: AppColors.navyDeep,
        child: Padding(
          padding: EdgeInsets.only(
            top: AppSpacing.sectionVertical.resolve(bp) * 0.75,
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
                const Divider(color: AppColors.navyLight),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    runSpacing: AppSpacing.xs,
                    spacing: AppSpacing.lg,
                    children: [
                      Text(
                        '© ${DateTime.now().year} ${CompanyInfo.brandName}. All rights reserved.',
                        style: text.bodySmall?.copyWith(
                          color: AppColors.onNavyMuted,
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
          style: text.bodySmall?.copyWith(color: AppColors.onNavyMuted),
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
      header: true,
      child: Text(
        title.toUpperCase(),
        style: Theme.of(
          context,
        ).textTheme.labelSmall?.copyWith(color: AppColors.gold),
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
      style: TextButton.styleFrom(
        foregroundColor: small ? AppColors.onNavyMuted : AppColors.white,
        overlayColor: AppColors.white,
        minimumSize: const Size(0, 44),
        padding: const EdgeInsets.symmetric(horizontal: 0),
        alignment: Alignment.centerLeft,
        textStyle: (small ? text.bodySmall : text.bodyMedium)?.copyWith(
          fontWeight: FontWeight.w500,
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
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _ColumnTitle('Contact'),
        SizedBox(height: AppSpacing.sm),
        _ContactRow(label: 'Address', value: CompanyInfo.registeredAddress),
        _ContactRow(label: 'Phone', value: CompanyInfo.businessPhone),
        _ContactRow(label: 'Email', value: CompanyInfo.enquiryEmail),
        _ContactRow(label: 'WhatsApp', value: CompanyInfo.whatsappNumber),
      ],
    );
  }
}

/// Label + value. Placeholder values are visibly marked. (Real values
/// become tappable tel:/mailto:/wa.me links in Phase 6.)
class _ContactRow extends StatelessWidget {
  const _ContactRow({required this.label, required this.value});

  final String label;
  final String? value;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final missing = value == null;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: text.bodySmall?.copyWith(color: AppColors.onNavyMuted),
          ),
          Text(
            CompanyInfo.display(value),
            style: missing
                ? text.labelMedium?.copyWith(
                    color: AppColors.gold,
                    fontWeight: FontWeight.w600,
                  )
                : text.bodyMedium?.copyWith(color: AppColors.white),
          ),
        ],
      ),
    );
  }
}
