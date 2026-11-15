import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_spacing.dart';
import '../constants/social_links.dart';
import '../state/site_links_providers.dart';

/// Row of social media icon buttons for navy surfaces (footer, drawer,
/// header). Renders nothing when there is nothing to show.
///
/// * Verified links open in a new tab.
/// * Unverified links appear only in preview builds, greyed out, NOT
///   clickable, with a "URL pending" note.
class SocialMediaLinks extends ConsumerWidget {
  const SocialMediaLinks({
    super.key,
    this.title,
    this.compact = false,
    this.verifiedOnly = false,
    this.padding = EdgeInsets.zero,
  });

  /// Applied only when something is shown (no empty gaps in production).
  final EdgeInsetsGeometry padding;

  /// Optional heading, rendered only when at least one icon is shown.
  final String? title;

  /// Smaller buttons for the header.
  final bool compact;

  /// Never show placeholder icons (used by the header).
  final bool verifiedOnly;

  static const pendingNote = 'URL pending — PLACEHOLDER';

  static FaIconData iconFor(SocialPlatform p) => switch (p) {
    SocialPlatform.facebook => FontAwesomeIcons.facebookF,
    SocialPlatform.instagram => FontAwesomeIcons.instagram,
    SocialPlatform.linkedIn => FontAwesomeIcons.linkedinIn,
    SocialPlatform.youtube => FontAwesomeIcons.youtube,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final links = ref.watch(
      verifiedOnly ? verifiedSocialLinksProvider : visibleSocialLinksProvider,
    );
    if (links.isEmpty) return const SizedBox.shrink();
    final open = ref.watch(externalUrlOpenerProvider);
    final text = Theme.of(context).textTheme;
    final anyPending = links.any((l) => !l.isVerified);

    final buttons = Wrap(
      spacing: compact ? AppSpacing.xxs : AppSpacing.xs,
      runSpacing: AppSpacing.xs,
      children: [
        for (final link in links)
          _SocialButton(link: link, compact: compact, open: open),
      ],
    );

    if (compact) return Padding(padding: padding, child: buttons);
    final column = Column(
      key: const Key('social-media-links'),
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (title != null) ...[
          Semantics(
            container: true,
            header: true,
            // Same style as the footer column headings.
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title!.toUpperCase(),
                  style: text.labelSmall?.copyWith(color: AppColors.white),
                ),
                const SizedBox(height: AppSpacing.xs),
                Container(width: 28, height: 2, color: AppColors.accent),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        buttons,
        if (anyPending) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(
            pendingNote,
            style: text.bodySmall?.copyWith(color: AppColors.onPrimaryMuted),
          ),
        ],
      ],
    );
    return Padding(padding: padding, child: column);
  }
}

class _SocialButton extends StatelessWidget {
  const _SocialButton({
    required this.link,
    required this.compact,
    required this.open,
  });

  final SocialLink link;
  final bool compact;
  final Future<bool> Function(String) open;

  @override
  Widget build(BuildContext context) {
    final uri = link.verifiedUri;
    final label = link.platform.label;
    final size = compact ? 40.0 : 44.0;

    return IconButton(
      key: Key('social-${link.platform.name}'),
      tooltip: uri == null
          ? '$label — URL pending'
          : 'Ranjana Group on $label (opens in a new tab)',
      onPressed: uri == null ? null : () => open(uri.toString()),
      constraints: BoxConstraints.tightFor(width: size, height: size),
      padding: EdgeInsets.zero,
      style: ButtonStyle(
        shape: const WidgetStatePropertyAll(CircleBorder()),
        backgroundColor: WidgetStateProperty.resolveWith(
          (s) =>
              s.contains(WidgetState.hovered) || s.contains(WidgetState.focused)
              ? AppColors.accent
              : Colors.transparent,
        ),
        foregroundColor: WidgetStateProperty.resolveWith((s) {
          if (s.contains(WidgetState.disabled)) {
            return AppColors.onPrimaryMuted.withValues(alpha: 0.45);
          }
          return s.contains(WidgetState.hovered) ||
                  s.contains(WidgetState.focused)
              ? AppColors.primary
              : AppColors.white;
        }),
        side: WidgetStateProperty.resolveWith((s) {
          if (s.contains(WidgetState.focused)) {
            return const BorderSide(color: AppColors.white, width: 2);
          }
          if (s.contains(WidgetState.disabled)) {
            return BorderSide(
              color: AppColors.onPrimaryMuted.withValues(alpha: 0.3),
            );
          }
          return const BorderSide(color: AppColors.primaryLight);
        }),
        overlayColor: const WidgetStatePropertyAll(Colors.transparent),
      ),
      icon: FaIcon(SocialMediaLinks.iconFor(link.platform), size: 17),
    );
  }
}
