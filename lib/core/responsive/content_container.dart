import 'package:flutter/widgets.dart';

import '../../app/theme/app_spacing.dart';
import 'responsive_builder.dart';

/// Centres content, caps it at the site's max content width, and applies
/// the responsive horizontal page gutter. Every page section should place
/// its content inside one of these so edges align across the whole site.
class ContentContainer extends StatelessWidget {
  const ContentContainer({super.key, required this.child, this.maxWidth});

  final Widget child;

  /// Overrides the default responsive max width (e.g. narrow text columns).
  final double? maxWidth;

  @override
  Widget build(BuildContext context) {
    final bp = context.breakpoint;
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth:
              (maxWidth ?? AppSpacing.maxContentWidth.resolve(bp)) +
              AppSpacing.pageGutter.resolve(bp) * 2,
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: AppSpacing.pageGutter.resolve(bp),
          ),
          child: child,
        ),
      ),
    );
  }
}
