import 'package:flutter/material.dart';

import '../theme/semantic/app_spacing_semantics.dart';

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
    final baseStyle = Theme.of(context).elevatedButtonTheme.style;

    final resolvedStyle = _resolveStyle(
      colorScheme,
      baseStyle,
    );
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
              SizedBox(width: AppSpacingSemantics.control.inlineGap),
            Text(label),
            if (trailing != null)
              SizedBox(width: AppSpacingSemantics.control.inlineGap),
            if (trailing != null) trailing!,
          ],
        ),
      ),
    );
  }

  ButtonStyle _resolveStyle(
    ColorScheme colorScheme,
    ButtonStyle? baseStyle,
  ) {
    final disabledBackground =
        baseStyle?.backgroundColor?.resolve({WidgetState.disabled});
    final disabledForeground =
        baseStyle?.foregroundColor?.resolve({WidgetState.disabled});
    final sizeStyle = _styleForSize();
    final variantStyle = _styleForVariant(
      colorScheme,
      disabledBackground,
      disabledForeground,
    );
    final resolvedBase = baseStyle ?? const ButtonStyle();
    return resolvedBase.merge(sizeStyle).merge(variantStyle);
  }

  ButtonStyle _styleForSize() {
    switch (size) {
      case AppButtonSize.sm:
        return ButtonStyle(
          padding: MaterialStateProperty.all(
            AppSpacingSemantics.control.paddingCompact,
          ),
        );
      case AppButtonSize.md:
        return const ButtonStyle();
      case AppButtonSize.lg:
        return ButtonStyle(
          padding: MaterialStateProperty.all(
            AppSpacingSemantics.control.paddingSpacious,
          ),
        );
    }
  }

  ButtonStyle _styleForVariant(
    ColorScheme colorScheme,
    Color? disabledBackground,
    Color? disabledForeground,
  ) {
    switch (variant) {
      case AppButtonVariant.primary:
        return ButtonStyle(
          backgroundColor: MaterialStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled) &&
                disabledBackground != null) {
              return disabledBackground;
            }
            return colorScheme.primary;
          }),
          foregroundColor: MaterialStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled) &&
                disabledForeground != null) {
              return disabledForeground;
            }
            return colorScheme.onPrimary;
          }),
        );
      case AppButtonVariant.secondary:
        return ButtonStyle(
          backgroundColor: MaterialStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled) &&
                disabledBackground != null) {
              return disabledBackground;
            }
            return colorScheme.secondaryContainer;
          }),
          foregroundColor: MaterialStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled) &&
                disabledForeground != null) {
              return disabledForeground;
            }
            return colorScheme.onSecondaryContainer;
          }),
          side: MaterialStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled) &&
                disabledForeground != null) {
              return BorderSide(color: disabledForeground);
            }
            return BorderSide(color: colorScheme.secondary);
          }),
        );
      case AppButtonVariant.danger:
        return ButtonStyle(
          backgroundColor: MaterialStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled) &&
                disabledBackground != null) {
              return disabledBackground;
            }
            return colorScheme.error;
          }),
          foregroundColor: MaterialStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled) &&
                disabledForeground != null) {
              return disabledForeground;
            }
            return colorScheme.onError;
          }),
        );
    }
  }
}
