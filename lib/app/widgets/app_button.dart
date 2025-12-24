import 'package:flutter/material.dart';

import '../theme/elevation.dart';
import '../theme/radius.dart';

enum AppButtonVariant { primary, secondary, danger }

class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.isLoading = false,
    this.leading,
    this.trailing,
    this.isFullWidth = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final bool isLoading;
  final Widget? leading;
  final Widget? trailing;
  final bool isFullWidth;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final resolvedStyle = _styleForVariant(colorScheme, textTheme);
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
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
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
              if (leading != null || isLoading) const SizedBox(width: 8),
              Text(label),
              if (trailing != null) const SizedBox(width: 8),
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
        );
    }
  }
}
