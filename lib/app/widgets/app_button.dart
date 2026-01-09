import 'package:flutter/material.dart';

import '../theme/primitives/app_size_primitives.dart';
import '../theme/elevation.dart';
import '../theme/radius.dart';
import '../theme/spacing.dart';

enum AppButtonVariant { primary, secondary, danger }

enum AppButtonSize { sm, md, lg }

class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.size = AppButtonSize.md,
    this.isLoading = false,
    this.leading,
    this.trailing,
    this.isFullWidth = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final AppButtonSize size;
  final bool isLoading;
  final Widget? leading;
  final Widget? trailing;
  final bool isFullWidth;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final resolvedStyle = _styleForVariant(colorScheme, textTheme);
    final resolvedPadding = _paddingForSize();
    final resolvedOnPressed = onPressed == null || isLoading
        ? null
        : () {
            debugPrint('AppButton: ${variant.name} pressed');
            onPressed?.call();
          };

    return SizedBox(
      width: isFullWidth ? double.infinity : null,
      child: ElevatedButton(
        style: resolvedStyle,
        onPressed: resolvedOnPressed,
        child: Padding(
          padding: resolvedPadding,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (isLoading)
                SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      resolvedStyle.foregroundColor?.resolve({
                            WidgetState.pressed,
                          }) ??
                          colorScheme.onPrimary,
                    ),
                  ),
                )
              else if (leading != null)
                leading!,
              if (leading != null || isLoading)
                const SizedBox(width: AppSpacing.sm),
              Text(label),
              if (trailing != null) const SizedBox(width: AppSpacing.sm),
              if (trailing != null) trailing!,
            ],
          ),
        ),
      ),
    );
  }

  ButtonStyle _styleForVariant(ColorScheme colorScheme, TextTheme textTheme) {
    switch (variant) {
      case AppButtonVariant.primary:
        return ElevatedButton.styleFrom(
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          textStyle: textTheme.labelLarge,
          shape: RoundedRectangleBorder(borderRadius: AppRadius.button),
          elevation: AppElevation.floating,
          shadowColor: AppElevation.shadow,
          surfaceTintColor: AppElevation.surfaceTint,
          minimumSize: const Size(0, AppSizePrimitives.tapTargetHeight),
        );
      case AppButtonVariant.secondary:
        return ElevatedButton.styleFrom(
          backgroundColor: colorScheme.secondaryContainer,
          foregroundColor: colorScheme.onSecondaryContainer,
          textStyle: textTheme.labelLarge,
          shape: RoundedRectangleBorder(borderRadius: AppRadius.button),
          elevation: AppElevation.floating,
          shadowColor: AppElevation.shadow,
          surfaceTintColor: AppElevation.surfaceTint,
          side: BorderSide(color: colorScheme.secondary),
          minimumSize: const Size(0, AppSizePrimitives.tapTargetHeight),
        );
      case AppButtonVariant.danger:
        return ElevatedButton.styleFrom(
          backgroundColor: colorScheme.error,
          foregroundColor: colorScheme.onError,
          textStyle: textTheme.labelLarge,
          shape: RoundedRectangleBorder(borderRadius: AppRadius.button),
          elevation: AppElevation.floating,
          shadowColor: AppElevation.shadow,
          surfaceTintColor: AppElevation.surfaceTint,
          minimumSize: const Size(0, AppSizePrimitives.tapTargetHeight),
        );
    }
  }

  EdgeInsets _paddingForSize() {
    switch (size) {
      case AppButtonSize.sm:
        return const EdgeInsets.symmetric(
          vertical: AppSpacing.sm,
          horizontal: AppSpacing.md,
        );
      case AppButtonSize.md:
        return const EdgeInsets.symmetric(
          vertical: AppSpacing.md,
          horizontal: AppSpacing.lg,
        );
      case AppButtonSize.lg:
        return const EdgeInsets.symmetric(
          vertical: AppSpacing.lg,
          horizontal: AppSpacing.xl,
        );
    }
  }
}
