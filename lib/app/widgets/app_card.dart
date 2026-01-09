import 'package:flutter/material.dart';

import '../theme/elevation.dart';
import '../theme/radius.dart';
import '../theme/semantic/app_spacing_semantics.dart';

class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final content = Padding(
      padding: padding ?? const EdgeInsets.all(AppSpacingSemantics.inset.card),
      child: child,
    );

    return Card(
      margin: margin ?? const EdgeInsets.all(AppSpacingSemantics.gap.inline),
      color: theme.colorScheme.surface,
      elevation: AppElevation.card,
      shadowColor: AppElevation.shadow,
      surfaceTintColor: AppElevation.surfaceTint,
      shape: RoundedRectangleBorder(borderRadius: AppRadius.card),
      child: onTap == null
          ? content
          : InkWell(borderRadius: AppRadius.card, onTap: onTap, child: content),
    );
  }
}
