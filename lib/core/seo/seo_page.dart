import 'package:flutter/widgets.dart';

import '../../app/theme/app_colors.dart';
import 'meta_service.dart';
import 'page_meta.dart';

/// Wraps a page and applies its [PageMeta] to the document when shown or
/// when the metadata changes (e.g. a product page after data loads).
class SeoPage extends StatefulWidget {
  const SeoPage({super.key, required this.meta, required this.child});

  final PageMeta meta;
  final Widget child;

  @override
  State<SeoPage> createState() => _SeoPageState();
}

class _SeoPageState extends State<SeoPage> {
  @override
  void initState() {
    super.initState();
    applyPageMeta(widget.meta);
  }

  @override
  void didUpdateWidget(SeoPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.meta.documentTitle != widget.meta.documentTitle ||
        oldWidget.meta.description != widget.meta.description ||
        oldWidget.meta.path != widget.meta.path ||
        oldWidget.meta.noIndex != widget.meta.noIndex) {
      applyPageMeta(widget.meta);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Title(
      title: widget.meta.documentTitle,
      color: AppColors.primary,
      child: widget.child,
    );
  }
}
