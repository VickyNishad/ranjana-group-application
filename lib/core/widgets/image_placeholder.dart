import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_spacing.dart';

/// Branded stand-in for photography that has not been supplied yet.
///
/// Deliberately NOT a stock photo: it must never be mistaken for a real
/// image of Ranjana Group facilities. Carries alt text via [semanticLabel]
/// so it can be swapped for a real image without changing accessibility.
class ImagePlaceholder extends StatelessWidget {
  const ImagePlaceholder({
    super.key,
    required this.semanticLabel,
    this.icon = Icons.factory_outlined,
    this.aspectRatio = 4 / 3,
    this.caption = 'Image pending',
  });

  /// Alt text describing the intended image.
  final String semanticLabel;
  final IconData icon;
  final double aspectRatio;
  final String caption;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Semantics(
      image: true,
      label: '$semanticLabel (image pending)',
      excludeSemantics: true,
      child: AspectRatio(
        aspectRatio: aspectRatio,
        child: ClipRect(
          child: CustomPaint(
            painter: const _BlueprintPainter(),
            child: LayoutBuilder(
              builder: (context, c) {
                final iconSize = (c.maxWidth * 0.14).clamp(28.0, 72.0);
                return Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            icon,
                            size: iconSize,
                            color: AppColors.accent.withValues(alpha: 0.75),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            caption.toUpperCase(),
                            style: text.labelSmall?.copyWith(
                              color: AppColors.onPrimaryMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// Navy panel with a faint technical-drawing grid.
class _BlueprintPainter extends CustomPainter {
  const _BlueprintPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = AppColors.placeholderFill,
    );
    final line = Paint()
      ..color = AppColors.white.withValues(alpha: 0.05)
      ..strokeWidth = 1;
    const step = 28.0;
    for (var x = step; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), line);
    }
    for (var y = step; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), line);
    }
    final accent = Paint()
      ..color = AppColors.accent.withValues(alpha: 0.5)
      ..strokeWidth = 3;
    canvas.drawLine(Offset.zero, Offset(size.width * 0.25, 0), accent);
  }

  @override
  bool shouldRepaint(_BlueprintPainter oldDelegate) => false;
}
