import 'package:flutter/material.dart';

import '../../../../core/constants/site_images.dart';
import '../../../../core/widgets/site_image_view.dart';
import '../../domain/entities/product.dart';

/// Product photo with alt text. Demo products' photos are tagged as sample
/// images; products without a photo show the labelled placeholder.
class ProductImage extends StatelessWidget {
  const ProductImage({
    super.key,
    required this.product,
    this.aspectRatio = 16 / 10,
  });

  final Product product;
  final double aspectRatio;

  @override
  Widget build(BuildContext context) {
    final url = product.imageUrl;
    return SiteImageView(
      semanticLabel: '${product.name} product image',
      icon: Icons.oil_barrel_outlined,
      aspectRatio: aspectRatio,
      image: url == null
          ? null
          : SiteImage(
              url,
              alt: product.imageAlt ?? '${product.name} product image',
              isSample: product.isDemo,
            ),
    );
  }
}
