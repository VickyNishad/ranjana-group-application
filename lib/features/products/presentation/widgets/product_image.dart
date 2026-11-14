import 'package:flutter/material.dart';

import '../../../../core/widgets/image_placeholder.dart';
import '../../domain/entities/product.dart';

/// Product photo with alt text; labelled placeholder when no image exists
/// or the image fails to load.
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
    final placeholder = ImagePlaceholder(
      semanticLabel: '${product.name} product image',
      icon: Icons.oil_barrel_outlined,
      aspectRatio: aspectRatio,
    );
    final url = product.imageUrl;
    if (url == null) return placeholder;

    final isNetwork = url.startsWith('http');
    return AspectRatio(
      aspectRatio: aspectRatio,
      child: isNetwork
          ? Image.network(
              url,
              fit: BoxFit.cover,
              semanticLabel: '${product.name} product image',
              errorBuilder: (_, _, _) => placeholder,
            )
          : Image.asset(
              url,
              fit: BoxFit.cover,
              semanticLabel: '${product.name} product image',
              errorBuilder: (_, _, _) => placeholder,
            ),
    );
  }
}
