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
