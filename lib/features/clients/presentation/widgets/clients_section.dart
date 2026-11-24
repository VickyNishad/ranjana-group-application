import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_motion.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/responsive/responsive.dart';
import '../../../../core/widgets/section_heading.dart';
import '../../../../core/widgets/site_section.dart';
import '../content/clients_content.dart';

/// Major Clients section: client logos only (no names, descriptions or
/// cards), supplied by Ranjana Group.
class ClientsSection extends StatelessWidget {
  const ClientsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final bp = context.breakpoint;
    final tile = bp.isMobile ? 150.0 : (bp.isTablet ? 190.0 : 220.0);

    return SiteSection(
      key: const Key('clients-section'),
      semanticLabel: 'Major clients',
      child: Column(
        children: [
          const SectionHeading(
            centered: true,
            eyebrow: ClientsContent.eyebrow,
            title: ClientsContent.title,
          ),
          SizedBox(height: AppSpacing.sectionContentGap.resolve(bp)),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: bp.isMobile ? AppSpacing.md : AppSpacing.xl,
            runSpacing: AppSpacing.md,
            children: [
              for (final logo in ClientsContent.logos)
                _LogoTile(logo: logo, size: tile),
              _MoreClientsTile(size: tile),
            ],
          ),
        ],
      ),
    );
  }
}

class _LogoTile extends StatefulWidget {
  const _LogoTile({required this.logo, required this.size});

  final ClientLogo logo;
  final double size;

  @override
  State<_LogoTile> createState() => _LogoTileState();
}

class _LogoTileState extends State<_LogoTile> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.disableAnimationsOf(context);
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedScale(
        scale: _hovered && !reduce ? 1.04 : 1,
        duration: reduce ? Duration.zero : AppMotion.medium,
        curve: AppMotion.standard,
        child: Container(
          width: widget.size,
          height: widget.size,
          padding: EdgeInsets.all(widget.size * 0.06),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            border: Border.all(color: AppColors.border),
          ),
          child: Image.asset(
            widget.logo.asset,
            semanticLabel: widget.logo.name,
            fit: BoxFit.contain,
            filterQuality: FilterQuality.high,
            isAntiAlias: true,
          ),
        ),
      ),
    );
  }
}

/// "10+ Others" tile after the logos, the same size as a logo tile.
class _MoreClientsTile extends StatelessWidget {
  const _MoreClientsTile({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Semantics(
      label: '${ClientsContent.moreCount} ${ClientsContent.moreLabel}',
      excludeSemantics: true,
      child: Container(
        key: const Key('clients-more'),
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              ClientsContent.moreCount,
              style: text.displaySmall?.copyWith(
                color: AppColors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              ClientsContent.moreLabel,
              style: text.titleMedium?.copyWith(color: AppColors.highlight),
            ),
          ],
        ),
      ),
    );
  }
}
