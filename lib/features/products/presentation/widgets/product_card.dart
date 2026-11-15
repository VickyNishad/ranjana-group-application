import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_buttons.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_effects.dart';
import '../../../../app/theme/app_motion.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/constants/company_info.dart';
import '../../../../core/responsive/responsive.dart';
import '../../../../core/widgets/hover_zoom.dart';
import '../../domain/entities/product.dart';
import '../../domain/usecases/catalogue_rules.dart';
import '../providers/product_providers.dart';
import 'product_image.dart';

/// Catalogue card used on the homepage, the Products page and in related
/// products: image, category, name, short description, applications,
/// "View Details" and "Request an Enquiry".
///
/// Consistent dimensions: description and applications use fixed line
/// counts, so cards in a row match in height. Hover / keyboard focus lifts
/// the card slightly with a deeper shadow (instant when reduced motion is requested).
class ProductCard extends ConsumerStatefulWidget {
  const ProductCard({super.key, required this.product});

  final Product product;

  /// Shown on real products whose details are not yet supplied.
  static const pendingTag = 'DETAILS PENDING';
  static const enquiryLabel = 'Request an Enquiry';
  static const applicationsPending = 'To be confirmed';

  /// Text for the applications line.
  static String applicationsText(Product p) =>
      p.applications.isEmpty ? applicationsPending : p.applications.join(', ');

  @override
  ConsumerState<ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends ConsumerState<ProductCard> {
  bool _hovered = false;
  bool _focused = false;

  bool get _raised => _hovered || _focused;

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final text = Theme.of(context).textTheme;
    final category = CatalogueRules.distinctCategoryLabel(
      product,
      ref.watch(categoryNameProvider(product.categorySlug)),
    );
    final detailsPath = AppRoutes.productPath(product.slug);
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : AppMotion.base;

    final pad = AppSpacing.cardPadding.resolve(context.breakpoint);
    const radius = BorderRadius.all(Radius.circular(AppSpacing.radiusLg));

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: Focus(
        canRequestFocus: false,
        skipTraversal: true,
        onFocusChange: (f) => setState(() => _focused = f),
        child: AnimatedContainer(
          key: const Key('product-card-surface'),
          duration: duration,
          curve: AppMotion.standard,
          transform: Matrix4.translationValues(
            0,
            _raised ? -AppMotion.hoverLift : 0,
            0,
          ),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: radius,
            border: Border.all(
              color: _raised ? AppColors.inputBorder : AppColors.border,
            ),
            boxShadow: _raised
                ? AppEffects.cardShadowRaised
                : AppEffects.cardShadow,
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              InkWell(
                onTap: () => context.go(detailsPath),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Subtle photo zoom while the card is hovered/focused.
                    HoverZoom(
                      active: _raised,
                      imageOnly: true,
                      child: ProductImage(product: product),
                    ),
                    Padding(
                      padding: EdgeInsets.fromLTRB(pad, pad, pad, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Category label only when it adds information;
                          // status tags always stay visible.
                          if (category != null ||
                              product.isDemo ||
                              product.isContentPending) ...[
                            Wrap(
                              spacing: AppSpacing.xs,
                              runSpacing: AppSpacing.xxs,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                if (category != null)
                                  Text(
                                    category.toUpperCase(),
                                    style: text.labelSmall,
                                  ),
                                if (product.isDemo) const _Tag(kDemoDataLabel),
                                if (product.isContentPending)
                                  const _Tag(ProductCard.pendingTag),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.xs),
                          ],
                          // Title + description share one reserved block, so
                          // spare space falls below the text (not under a
                          // one-line title) and cards in a row line up.
                          _Lines(
                            segments: [
                              (text.titleLarge, 2),
                              (text.bodyMedium, 2),
                            ],
                            gap: AppSpacing.xxs,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Semantics(
                                  container: true,
                                  header: true,
                                  child: Text(
                                    product.name,
                                    style: text.titleLarge,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.xxs),
                                Text(
                                  product.shortDescription,
                                  style: text.bodyMedium,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          _Lines(
                            segments: [(text.bodySmall, 1)],
                            child: Text.rich(
                              TextSpan(
                                children: [
                                  TextSpan(
                                    text: 'Applications: ',
                                    style: text.bodySmall?.copyWith(
                                      color: AppColors.primary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  TextSpan(
                                    text: ProductCard.applicationsText(product),
                                    style: text.bodySmall,
                                  ),
                                ],
                              ),
                              key: const Key('product-card-applications'),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  pad - AppSpacing.xxs,
                  AppSpacing.sm,
                  pad,
                  pad - AppSpacing.xxs,
                ),
                child: Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    TextButton.icon(
                      onPressed: () => context.go(detailsPath),
                      iconAlignment: IconAlignment.end,
                      icon: const Icon(Icons.arrow_forward),
                      label: Text(
                        'View Details',
                        semanticsLabel: 'View details of ${product.name}',
                      ),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.accentText,
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.xxs,
                        ),
                      ).merge(AppButtons.small),
                    ),
                    OutlinedButton(
                      onPressed: () => context.go(
                        AppRoutes.contactPath(product: product.slug),
                      ),
                      style: AppButtons.small,
                      child: Text(
                        ProductCard.enquiryLabel,
                        semanticsLabel:
                            'Request an enquiry for ${product.name}',
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: const BoxDecoration(
        color: AppColors.noticeBg,
        borderRadius: BorderRadius.all(Radius.circular(AppSpacing.radiusXs)),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: AppColors.noticeText,
          letterSpacing: 0.8,
          fontSize: 11,
        ),
      ),
    );
  }
}

/// Reserves the height of [segments] — each `(style, lines)` — plus [gap]
/// between segments (scaled with the user's text size), so cards with
/// shorter text keep the same height as their neighbours.
class _Lines extends StatelessWidget {
  const _Lines({required this.segments, this.gap = 0, required this.child});

  final List<(TextStyle?, int)> segments;
  final double gap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    // Measure real lines with the same style and text scale, so the
    // reserved space matches the font's actual line metrics.
    final base = DefaultTextStyle.of(context).style;
    var height = gap * (segments.length - 1);
    for (final (style, lines) in segments) {
      final painter = TextPainter(
        text: TextSpan(
          text: List.filled(lines, 'Xg').join('\n'),
          style: base.merge(style),
        ),
        textScaler: MediaQuery.textScalerOf(context),
        textDirection: Directionality.of(context),
        maxLines: lines,
      )..layout();
      height += painter.height;
      painter.dispose();
    }
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: height),
      child: Align(alignment: Alignment.topLeft, child: child),
    );
  }
}
