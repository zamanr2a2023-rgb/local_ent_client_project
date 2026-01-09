import 'package:flutter/material.dart';

import '../theme/radius.dart';
import '../theme/semantic/app_spacing_semantics.dart';

enum AppBannerVariant { info, warning, error }

class AppBanner extends StatelessWidget {
  const AppBanner({
    super.key,
    required this.title,
    required this.message,
    this.variant = AppBannerVariant.info,
    this.action,
  });

  final String title;
  final String message;
  final AppBannerVariant variant;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final colors = _colorsForVariant(colorScheme);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.background,
        borderRadius: AppRadius.card,
        border: Border.all(color: colors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacingSemantics.inset.card),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(colors.icon, color: colors.foreground),
            const SizedBox(width: AppSpacingSemantics.gap.stack),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: textTheme.titleMedium?.copyWith(
                      color: colors.foreground,
                    ),
                  ),
                  const SizedBox(height: AppSpacingSemantics.gap.compact),
                  Text(
                    message,
                    style: textTheme.bodyMedium?.copyWith(
                      color: colors.foreground,
                    ),
                  ),
                ],
              ),
            ),
            if (action != null) ...[
              const SizedBox(width: AppSpacingSemantics.gap.inline),
              action!,
            ],
          ],
        ),
      ),
    );
  }

  _BannerColors _colorsForVariant(ColorScheme colorScheme) {
    switch (variant) {
      case AppBannerVariant.info:
        return _BannerColors(
          background: colorScheme.secondaryContainer,
          foreground: colorScheme.onSecondaryContainer,
          border: colorScheme.secondary,
          icon: Icons.info_outline,
        );
      case AppBannerVariant.warning:
        return _BannerColors(
          background: colorScheme.tertiaryContainer,
          foreground: colorScheme.onTertiaryContainer,
          border: colorScheme.tertiary,
          icon: Icons.warning_amber_outlined,
        );
      case AppBannerVariant.error:
        return _BannerColors(
          background: colorScheme.errorContainer,
          foreground: colorScheme.onErrorContainer,
          border: colorScheme.error,
          icon: Icons.error_outline,
        );
    }
  }
}

class _BannerColors {
  const _BannerColors({
    required this.background,
    required this.foreground,
    required this.border,
    required this.icon,
  });

  final Color background;
  final Color foreground;
  final Color border;
  final IconData icon;
}
