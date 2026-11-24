import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_theme.dart';
import '../../domain/entities/product.dart';

/// Search box for the catalogue.
class ProductSearchField extends StatelessWidget {
  const ProductSearchField({
    super.key,
    required this.controller,
    required this.onChanged,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: controller,
      builder: (context, value, _) => TextField(
        key: const Key('product-search'),
        controller: controller,
        onChanged: onChanged,
        textInputAction: TextInputAction.search,
        style: AppTheme.inputText(context),
        decoration: InputDecoration(
          // Placeholder-style label (stays the accessible name).
          labelText: 'Search products',
          floatingLabelBehavior: FloatingLabelBehavior.never,
          prefixIcon: const Icon(Icons.search, size: 20),
          suffixIcon: value.text.isEmpty
              ? null
              : IconButton(
                  tooltip: 'Clear search',
                  icon: const Icon(Icons.close, size: 18),
                  style: IconButton.styleFrom(
                    minimumSize: const Size(32, 32),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  onPressed: () {
                    controller.clear();
                    onChanged('');
                  },
                ),
        ),
      ),
    );
  }
}

/// Category selector in three presentations:
/// desktop sidebar list, tablet chips, mobile bottom-sheet button.
class CategoryFilter extends StatelessWidget {
  const CategoryFilter.sidebar({
    super.key,
    required this.categories,
    required this.selected,
    required this.onSelected,
  }) : _style = _Style.sidebar;

  const CategoryFilter.chips({
    super.key,
    required this.categories,
    required this.selected,
    required this.onSelected,
  }) : _style = _Style.chips;

  const CategoryFilter.sheet({
    super.key,
    required this.categories,
    required this.selected,
    required this.onSelected,
  }) : _style = _Style.sheet;

  final List<ProductCategory> categories;

  /// Selected category slug; null = all products.
  final String? selected;
  final ValueChanged<String?> onSelected;
  final _Style _style;

  static const allLabel = 'All products';

  String get _selectedName {
    for (final c in categories) {
      if (c.slug == selected) return c.name;
    }
    return allLabel;
  }

  List<(String?, String)> get _options => [
    (null, allLabel),
    for (final c in categories) (c.slug, c.name),
  ];

  @override
  Widget build(BuildContext context) => switch (_style) {
    _Style.sidebar => _sidebar(context),
    _Style.chips => _chips(context),
    _Style.sheet => _sheetButton(context),
  };

  Widget _sidebar(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Semantics(
      container: true,
      label: 'Product categories',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('CATEGORIES', style: text.labelSmall),
          const SizedBox(height: AppSpacing.sm),
          for (final (slug, name) in _options)
            Semantics(
              selected: slug == selected,
              button: true,
              child: InkWell(
                onTap: () => onSelected(slug),
                child: Container(
                  constraints: const BoxConstraints(minHeight: 44),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.sm,
                  ),
                  alignment: Alignment.centerLeft,
                  decoration: BoxDecoration(
                    color: slug == selected
                        ? AppColors.accent.withValues(alpha: 0.08)
                        : null,
                    borderRadius: const BorderRadius.all(
                      Radius.circular(AppSpacing.radiusSm),
                    ),
                  ),
                  child: Text(
                    name,
                    style: text.bodyMedium?.copyWith(
                      color: slug == selected
                          ? AppColors.accentText
                          : AppColors.primary,
                      fontWeight: slug == selected
                          ? FontWeight.w600
                          : FontWeight.w400,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _chips(BuildContext context) {
    return Semantics(
      container: true,
      label: 'Product categories',
      child: Wrap(
        spacing: AppSpacing.xs,
        runSpacing: AppSpacing.xs,
        children: [
          for (final (slug, name) in _options)
            ChoiceChip(
              label: Text(name),
              selected: slug == selected,
              onSelected: (_) => onSelected(slug),
            ),
        ],
      ),
    );
  }

  Widget _sheetButton(BuildContext context) {
    return OutlinedButton.icon(
      key: const Key('category-sheet-button'),
      onPressed: () => _openSheet(context),
      icon: const Icon(Icons.tune),
      label: Text('Category: $_selectedName'),
    );
  }

  Future<void> _openSheet(BuildContext context) async {
    final text = Theme.of(context).textTheme;
    final picked = await showModalBottomSheet<(String?,)>(
      context: context,
      // Above the floating WhatsApp / Enquiry buttons (like dialogs).
      useRootNavigator: true,
      showDragHandle: true,
      useSafeArea: true,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSpacing.radiusLg),
        ),
      ),
      builder: (sheetContext) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.only(bottom: AppSpacing.lg),
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: Text('Filter by category', style: text.titleLarge),
            ),
            const SizedBox(height: AppSpacing.xs),
            for (final (slug, name) in _options)
              ListTile(
                minTileHeight: 52,
                title: Text(name),
                selected: slug == selected,
                selectedColor: AppColors.accentText,
                trailing: slug == selected ? const Icon(Icons.check) : null,
                onTap: () => Navigator.of(sheetContext).pop((slug,)),
              ),
          ],
        ),
      ),
    );
    if (picked != null) onSelected(picked.$1);
  }
}

enum _Style { sidebar, chips, sheet }
