import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/responsive/responsive.dart';
import '../../../../core/widgets/section_heading.dart';
import '../../../../core/widgets/site_section.dart';
import '../content/leadership_content.dart';

/// Homepage "Leadership & Management": heading, intro and one card per
/// leader (initials badge or portrait, role, name, responsibilities,
/// qualification and honours).
class LeadershipSection extends StatelessWidget {
  const LeadershipSection({super.key});

  @override
  Widget build(BuildContext context) {
    final bp = context.breakpoint;
    final columns = bp.isMobile ? 1 : (bp.isTablet ? 2 : 4);
    const gap = AppSpacing.md;
    return SiteSection(
      key: const Key('leadership-section'),
      tone: SectionTone.grey,
      semanticLabel: 'Leadership and management',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeading(
            eyebrow: LeadershipContent.eyebrow,
            title: LeadershipContent.title,
            intro: LeadershipContent.intro,
          ),
          SizedBox(height: AppSpacing.sectionContentGap.resolve(bp)),
          // Rows of [columns] cards; cards in a row share the same height.
          Column(
            children: [
              for (
                var r = 0;
                r < LeadershipContent.leaders.length;
                r += columns
              ) ...[
                if (r > 0) const SizedBox(height: gap),
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var i = r; i < r + columns; i++) ...[
                        if (i > r) const SizedBox(width: gap),
                        Expanded(
                          child: i < LeadershipContent.leaders.length
                              ? _LeaderCard(
                                  leader: LeadershipContent.leaders[i],
                                )
                              : const SizedBox.shrink(),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _LeaderCard extends StatelessWidget {
  const _LeaderCard({required this.leader});

  final Leader leader;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Semantics(
      container: true,
      // Keep role, name (heading) and details as separate nodes so the
      // heading is announced on its own.
      explicitChildNodes: true,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: const BorderRadius.all(
            Radius.circular(AppSpacing.radiusMd),
          ),
          border: Border.all(color: AppColors.border),
          boxShadow: const [
            BoxShadow(
              color: AppColors.shadow,
              blurRadius: 16,
              offset: Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _Avatar(leader: leader),
            const SizedBox(height: AppSpacing.md),
            Text(
              leader.role.toUpperCase(),
              style: text.labelSmall?.copyWith(
                color: AppColors.accentText,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.6,
              ),
            ),
            const SizedBox(height: AppSpacing.xxs),
            Semantics(
              header: true,
              child: Text(leader.name, style: text.titleLarge),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(leader.bio, style: text.bodySmall?.copyWith(height: 1.55)),
            if (leader.qualification != null || leader.honour != null) ...[
              const SizedBox(height: AppSpacing.md),
              const Divider(height: 1, color: AppColors.border),
              const SizedBox(height: AppSpacing.sm),
            ],
            if (leader.qualification != null)
              _Fact(icon: Icons.school_outlined, text: leader.qualification!),
            if (leader.honour != null) ...[
              const SizedBox(height: AppSpacing.xs),
              _Fact(
                icon: Icons.emoji_events_outlined,
                text: leader.honour!,
                highlight: true,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.leader});

  final Leader leader;

  @override
  Widget build(BuildContext context) {
    const size = 64.0;
    final photo = leader.photo;
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.secondary, AppColors.primary],
        ),
      ),
      clipBehavior: Clip.antiAlias,
      alignment: Alignment.center,
      child: photo != null
          ? Image.asset(
              photo,
              fit: BoxFit.cover,
              width: size,
              height: size,
              semanticLabel: leader.name,
            )
          : ExcludeSemantics(
              child: Text(
                leader.initials,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: AppColors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact({required this.icon, required this.text, this.highlight = false});

  final IconData icon;
  final String text;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodySmall?.copyWith(
      color: highlight ? AppColors.accentText : AppColors.textPrimary,
      fontWeight: FontWeight.w600,
    );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: AppColors.accentText),
        const SizedBox(width: AppSpacing.xs),
        Expanded(child: Text(text, style: style)),
      ],
    );
  }
}
