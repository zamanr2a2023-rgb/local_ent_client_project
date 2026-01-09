import 'package:flutter/material.dart';

import '../theme/primitives/app_size_primitives.dart';
import '../theme/semantic/app_spacing_semantics.dart';
import 'app_loading_indicator.dart';

enum AppStateViewVariant { loading, empty, error }

class AppStateView extends StatelessWidget {
  const AppStateView({
    super.key,
    required this.variant,
    this.title,
    this.message,
    this.action,
  });

  final AppStateViewVariant variant;
  final String? title;
  final String? message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final icon = _iconForVariant();

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacingSemantics.inset.page),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (variant == AppStateViewVariant.loading)
                const AppLoadingIndicator()
              else
                Icon(icon, size: AppSizePrimitives.iconLg),
              if (title != null) ...[
                const SizedBox(height: AppSpacingSemantics.gap.stack),
                Text(
                  title!,
                  style: textTheme.titleMedium,
                  textAlign: TextAlign.center,
                ),
              ],
              if (message != null) ...[
                const SizedBox(height: AppSpacingSemantics.gap.compact),
                Text(
                  message!,
                  style: textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
              ],
              if (action != null) ...[
                const SizedBox(height: AppSpacingSemantics.gap.section),
                action!,
              ],
            ],
          ),
        ),
      ),
    );
  }

  IconData _iconForVariant() {
    switch (variant) {
      case AppStateViewVariant.loading:
        return Icons.hourglass_empty;
      case AppStateViewVariant.empty:
        return Icons.inbox_outlined;
      case AppStateViewVariant.error:
        return Icons.error_outline;
    }
  }
}
