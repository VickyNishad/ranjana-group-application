import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_motion.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/constants/company_info.dart';
import '../../../../core/responsive/responsive.dart';
import '../../domain/milestone.dart';

/// Interactive milestones timeline for dark (navy) sections.
///
/// * Year filter chips (All + one per year, newest first).
/// * Glowing vertical rail with a node per milestone. Tablet and up: cards
///   alternate left / right of a centred rail. Phones: rail on the left,
///   cards beside it.
/// * The newest visible milestone and any hovered card are highlighted
///   (amber node glow + card border).
/// * Filtering cross-fades; all motion is instant with reduced motion.
class MilestonesTimeline extends StatefulWidget {
  const MilestonesTimeline({super.key, required this.items});

  final List<Milestone> items;

  /// Vertical offset of a node from the top of its card.
  static const double nodeTop = 18;

  @override
  State<MilestonesTimeline> createState() => _MilestonesTimelineState();
}

class _MilestonesTimelineState extends State<MilestonesTimeline> {
  /// Selected year (null = all).
  int? _year;
  int? _hovered;

  void _onHover(int index, bool hovered) => setState(() {
    _hovered = hovered ? index : (_hovered == index ? null : _hovered);
  });

  @override
  Widget build(BuildContext context) {
    final years = Milestone.yearsOf(widget.items);
    final visible = Milestone.filter(widget.items, _year);
    final wide = !context.breakpoint.isMobile;
    final duration = AppMotion.of(context, AppMotion.medium);

    return Column(
      children: [
        _YearFilters(
          years: years,
          selected: _year,
          onSelected: (y) => setState(() {
            _year = y;
            _hovered = null;
          }),
        ),
        const SizedBox(height: AppSpacing.xl),
        AnimatedSize(
          duration: duration,
          curve: AppMotion.standard,
          alignment: Alignment.topCenter,
          child: AnimatedSwitcher(
            duration: duration,
            switchInCurve: AppMotion.standard,
            switchOutCurve: AppMotion.exit,
            layoutBuilder: (current, previous) => Stack(
              alignment: Alignment.topCenter,
              children: [...previous, ?current],
            ),
            child: KeyedSubtree(
              key: ValueKey('milestones-${_year ?? 'all'}'),
              child: wide
                  ? _StaggeredTimeline(
                      items: visible,
                      highlightedIndex: _hovered ?? 0,
                      onHover: _onHover,
                    )
                  : Column(
                      children: [
                        for (var i = 0; i < visible.length; i++)
                          _TimelineRow(
                            key: ValueKey('milestone-row-$i'),
                            milestone: visible[i],
                            index: i,
                            count: visible.length,
                            highlighted: i == (_hovered ?? 0),
                            onHover: (h) => _onHover(i, h),
                          ),
                      ],
                    ),
            ),
          ),
        ),
      ],
    );
  }
}

class _YearFilters extends StatelessWidget {
  const _YearFilters({
    required this.years,
    required this.selected,
    required this.onSelected,
  });

  final List<int> years;
  final int? selected;
  final ValueChanged<int?> onSelected;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: 'Filter milestones by year',
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: AppSpacing.xs,
        runSpacing: AppSpacing.xs,
        children: [
          _FilterChip(
            key: const Key('milestone-filter-all'),
            label: 'All',
            icon: Icons.emoji_events_outlined,
            selected: selected == null,
            onTap: () => onSelected(null),
          ),
          for (final y in years)
            _FilterChip(
              key: Key('milestone-filter-$y'),
              label: '$y',
              icon: Icons.military_tech_outlined,
              selected: selected == y,
              onTap: () => onSelected(y),
            ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    super.key,
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  static const _radius = BorderRadius.all(Radius.circular(20));

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      selected: selected,
      label: label == 'All' ? 'All years' : 'Year $label',
      excludeSemantics: true,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: _radius,
          hoverColor: AppColors.white.withValues(alpha: 0.06),
          child: AnimatedContainer(
            duration: AppMotion.of(context, AppMotion.fast),
            curve: AppMotion.standard,
            constraints: const BoxConstraints(minHeight: 40),
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: selected
                  ? AppColors.highlight.withValues(alpha: 0.16)
                  : AppColors.white.withValues(alpha: 0.05),
              borderRadius: _radius,
              border: Border.all(
                color: selected
                    ? AppColors.highlight.withValues(alpha: 0.8)
                    : AppColors.white.withValues(alpha: 0.14),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  icon,
                  size: 16,
                  color: selected
                      ? AppColors.highlight
                      : AppColors.white.withValues(alpha: 0.7),
                ),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: text.labelLarge?.copyWith(
                    color: selected
                        ? AppColors.white
                        : AppColors.white.withValues(alpha: 0.8),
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

class _TimelineRow extends StatelessWidget {
  const _TimelineRow({
    super.key,
    required this.milestone,
    required this.index,
    required this.count,
    required this.highlighted,
    required this.onHover,
  });

  final Milestone milestone;
  final int index;
  final int count;
  final bool highlighted;
  final ValueChanged<bool> onHover;

  static const double _connector = 20;

  @override
  Widget build(BuildContext context) {
    final isLast = index == count - 1;
    final gap = isLast ? 0.0 : AppSpacing.lg;
    final card = _MilestoneCard(
      milestone: milestone,
      highlighted: highlighted,
      onHover: onHover,
    );
    Widget connector() => Padding(
      padding: const EdgeInsets.only(top: MilestonesTimeline.nodeTop + 6),
      child: AnimatedContainer(
        duration: AppMotion.of(context, AppMotion.base),
        width: _connector,
        height: 2,
        color: highlighted
            ? AppColors.highlight.withValues(alpha: 0.8)
            : AppColors.white.withValues(alpha: 0.2),
      ),
    );

    _Rail rail(double width) => _Rail(
      width: width,
      first: index == 0,
      last: isLast,
      highlighted: highlighted,
    );

    // The rail is a background layer stretched to the row's natural
    // height (no intrinsic measuring, so wrapped text is never clipped).
    return Stack(
      children: [
        Positioned(left: 0, top: 0, bottom: 0, child: rail(24)),
        Padding(
          padding: EdgeInsets.only(left: 24, bottom: gap),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              connector(),
              Expanded(child: card),
            ],
          ),
        ),
      ],
    );
  }
}

/// Tablet and up: two staggered columns around one centred rail. The newest
/// milestone starts the right column; the next starts the left column a
/// little lower, so cards interleave like a timeline.
class _StaggeredTimeline extends StatelessWidget {
  const _StaggeredTimeline({
    required this.items,
    required this.highlightedIndex,
    required this.onHover,
  });

  final List<Milestone> items;
  final int highlightedIndex;
  final void Function(int index, bool hovered) onHover;

  static const double _node = 14;
  static const double _connector = 20;

  /// How much lower the left column starts.
  static const double _leftOffset = 96;

  Widget _entry(BuildContext context, int i, {required bool right}) {
    final highlighted = i == highlightedIndex;
    final duration = AppMotion.of(context, AppMotion.base);
    final node = Padding(
      padding: const EdgeInsets.only(top: MilestonesTimeline.nodeTop),
      child: _Node(highlighted: highlighted, size: _node),
    );
    final connector = Padding(
      padding: const EdgeInsets.only(
        top: MilestonesTimeline.nodeTop + _node / 2 - 1,
      ),
      child: AnimatedContainer(
        duration: duration,
        width: _connector,
        height: 2,
        color: highlighted
            ? AppColors.highlight.withValues(alpha: 0.8)
            : AppColors.white.withValues(alpha: 0.2),
      ),
    );
    final card = Flexible(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: _MilestoneCard(
          milestone: items[i],
          highlighted: highlighted,
          onHover: (h) => onHover(i, h),
        ),
      ),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      child: Row(
        mainAxisAlignment: right
            ? MainAxisAlignment.start
            : MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: right ? [node, connector, card] : [card, connector, node],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Columns overlap the centre line by half a node, so every node sits
    // exactly on the rail.
    const half = _node / 2;
    return Stack(
      children: [
        // One rail from the first node down, fading out at the end.
        Positioned(
          top: MilestonesTimeline.nodeTop + half,
          bottom: 0,
          left: 0,
          right: 0,
          child: Center(
            child: SizedBox(
              width: 2,
              height: double.infinity,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      AppColors.highlight.withValues(alpha: 0.55),
                      AppColors.accent.withValues(alpha: 0.25),
                      AppColors.accent.withValues(alpha: 0),
                    ],
                    stops: const [0, 0.8, 1],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.highlight.withValues(alpha: 0.25),
                      blurRadius: 6,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Transform.translate(
                offset: const Offset(half, 0),
                child: Padding(
                  padding: const EdgeInsets.only(top: _leftOffset),
                  child: Column(
                    children: [
                      for (var i = 1; i < items.length; i += 2)
                        _entry(context, i, right: false),
                    ],
                  ),
                ),
              ),
            ),
            Expanded(
              child: Transform.translate(
                offset: const Offset(-half, 0),
                child: Column(
                  children: [
                    for (var i = 0; i < items.length; i += 2)
                      _entry(context, i, right: true),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Glowing timeline node.
class _Node extends StatelessWidget {
  const _Node({required this.highlighted, required this.size});

  final bool highlighted;
  final double size;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      key: const Key('milestone-node'),
      duration: AppMotion.of(context, AppMotion.base),
      curve: AppMotion.standard,
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: highlighted ? AppColors.highlight : AppColors.primary,
        border: Border.all(
          color: highlighted
              ? AppColors.white.withValues(alpha: 0.9)
              : AppColors.highlight.withValues(alpha: 0.6),
          width: 2,
        ),
        boxShadow: highlighted
            ? [
                BoxShadow(
                  color: AppColors.highlight.withValues(alpha: 0.6),
                  blurRadius: 14,
                  spreadRadius: 2,
                ),
              ]
            : const [],
      ),
    );
  }
}

/// Vertical line segment with a node; segments join into one rail.
class _Rail extends StatelessWidget {
  const _Rail({
    required this.width,
    required this.first,
    required this.last,
    required this.highlighted,
  });

  final double width;
  final bool first;
  final bool last;
  final bool highlighted;

  static const double _node = 14;

  @override
  Widget build(BuildContext context) {
    const nodeCenter = MilestonesTimeline.nodeTop + _node / 2;
    final x = width / 2;
    return SizedBox(
      width: width,
      height: double.infinity,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          if (!(first && last))
            Positioned(
              left: x - 1,
              width: 2,
              top: first ? nodeCenter : 0,
              bottom: last ? null : 0,
              height: last ? nodeCenter : null,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      AppColors.highlight.withValues(alpha: 0.45),
                      AppColors.accent.withValues(alpha: 0.2),
                    ],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.highlight.withValues(alpha: 0.25),
                      blurRadius: 6,
                    ),
                  ],
                ),
              ),
            ),
          Positioned(
            left: x - _node / 2,
            top: MilestonesTimeline.nodeTop,
            child: _Node(highlighted: highlighted, size: _node),
          ),
        ],
      ),
    );
  }
}

class _MilestoneCard extends StatelessWidget {
  const _MilestoneCard({
    required this.milestone,
    required this.highlighted,
    required this.onHover,
  });

  final Milestone milestone;
  final bool highlighted;
  final ValueChanged<bool> onHover;

  static IconData iconFor(MilestoneKind kind) => switch (kind) {
    MilestoneKind.award => Icons.emoji_events_outlined,
    MilestoneKind.certification => Icons.workspace_premium_outlined,
    MilestoneKind.expansion => Icons.factory_outlined,
    MilestoneKind.launch => Icons.rocket_launch_outlined,
    MilestoneKind.export => Icons.public,
  };

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final m = milestone;
    return MouseRegion(
      onEnter: (_) => onHover(true),
      onExit: (_) => onHover(false),
      child: AnimatedContainer(
        key: Key('milestone-card-${m.year}-${m.title}'),
        duration: AppMotion.of(context, AppMotion.base),
        curve: AppMotion.standard,
        padding: EdgeInsets.all(
          AppSpacing.cardPadding.resolve(context.breakpoint),
        ),
        decoration: BoxDecoration(
          color: AppColors.white.withValues(alpha: highlighted ? 0.09 : 0.05),
          borderRadius: const BorderRadius.all(
            Radius.circular(AppSpacing.radiusMd),
          ),
          border: Border.all(
            color: highlighted
                ? AppColors.highlight.withValues(alpha: 0.6)
                : AppColors.white.withValues(alpha: 0.12),
          ),
          boxShadow: highlighted
              ? [
                  BoxShadow(
                    color: AppColors.highlight.withValues(alpha: 0.16),
                    blurRadius: 24,
                    offset: const Offset(0, 6),
                  ),
                ]
              : const [],
        ),
        child: Semantics(
          container: true,
          explicitChildNodes: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Wrap(
                      spacing: AppSpacing.xs,
                      runSpacing: AppSpacing.xxs,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.highlight.withValues(alpha: 0.14),
                            borderRadius: const BorderRadius.all(
                              Radius.circular(AppSpacing.radiusXs),
                            ),
                          ),
                          child: Text(
                            '${m.year}',
                            style: text.labelLarge?.copyWith(
                              color: AppColors.highlight,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        if (m.isDemo) const _DemoTag(),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Icon(iconFor(m.kind), size: 20, color: AppColors.highlight),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Semantics(
                container: true,
                header: true,
                child: Text(
                  m.title,
                  style: text.titleMedium?.copyWith(color: AppColors.white),
                ),
              ),
              const SizedBox(height: AppSpacing.xxs),
              Text(
                m.description,
                style: text.bodySmall?.copyWith(
                  color: AppColors.onPrimaryMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DemoTag extends StatelessWidget {
  const _DemoTag();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: const BoxDecoration(
        color: AppColors.noticeBg,
        borderRadius: BorderRadius.all(Radius.circular(AppSpacing.radiusXs)),
      ),
      child: Text(
        kDemoDataLabel,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: AppColors.noticeText,
          fontSize: 10,
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}
