import 'package:flutter/material.dart';

import '../theme/primitives/app_size_primitives.dart';
import '../theme/semantic/app_spacing_semantics.dart';

enum AppIconButtonVariant { primary, secondary, danger, neutral }

enum AppIconButtonSize { sm, md, lg }

class AppIconButton extends StatelessWidget {
  const AppIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.variant = AppIconButtonVariant.neutral,
    this.size = AppIconButtonSize.md,
    this.tooltip,
    this.semanticLabel,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final AppIconButtonVariant variant;
  final AppIconButtonSize size;
  final String? tooltip;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final resolvedOnPressed = onPressed == null
        ? null
        : () {
            debugPrint('AppIconButton: ${variant.name} pressed');
            onPressed?.call();
          };

    return IconButton(
      tooltip: tooltip,
      onPressed: resolvedOnPressed,
      icon: Icon(
        icon,
        size: _iconSize(),
        semanticLabel: semanticLabel,
      ),
      color: _foregroundColor(colorScheme),
      disabledColor: colorScheme.onSurface.withOpacity(0.38),
      padding: const EdgeInsets.all(AppSpacingSemantics.gap.compact),
      constraints: const BoxConstraints(
        minWidth: AppSpacingSemantics.control.minHeight,
        minHeight: AppSpacingSemantics.control.minHeight,
      ),
    );
  }

  double _iconSize() {
    switch (size) {
      case AppIconButtonSize.sm:
        return AppSizePrimitives.iconSm;
      case AppIconButtonSize.md:
        return AppSizePrimitives.iconMd;
      case AppIconButtonSize.lg:
        return AppSizePrimitives.iconLg;
    }
  }

  Color _foregroundColor(ColorScheme colorScheme) {
    switch (variant) {
      case AppIconButtonVariant.primary:
        return colorScheme.primary;
      case AppIconButtonVariant.secondary:
        return colorScheme.secondary;
      case AppIconButtonVariant.danger:
        return colorScheme.error;
      case AppIconButtonVariant.neutral:
        return colorScheme.onSurfaceVariant;
    }
  }
}
