import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_spacing.dart';

class Crumb {
  const Crumb(this.label, [this.path]);
  final String label;

  /// Null for the current page (rendered as plain text).
  final String? path;
}

/// "Home / Products / Name" trail. Wraps on narrow screens.
class Breadcrumbs extends StatelessWidget {
  const Breadcrumbs({super.key, required this.crumbs});

  final List<Crumb> crumbs;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme.bodySmall;
    return Semantics(
      container: true,
      label: 'Breadcrumb',
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: AppSpacing.xxs,
        runSpacing: AppSpacing.xxs,
        children: [
          for (var i = 0; i < crumbs.length; i++) ...[
            if (crumbs[i].path != null)
              InkWell(
                onTap: () => context.go(crumbs[i].path!),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                  child: Text(
                    crumbs[i].label,
                    style: text?.copyWith(
                      color: AppColors.accentText,
                      decoration: TextDecoration.underline,
                      decorationColor: AppColors.accentText,
                    ),
                  ),
                ),
              )
            else
              Text(
                crumbs[i].label,
                style: text?.copyWith(color: AppColors.textSecondary),
              ),
            if (i < crumbs.length - 1)
              ExcludeSemantics(child: Text('/', style: text)),
          ],
        ],
      ),
    );
  }
}
