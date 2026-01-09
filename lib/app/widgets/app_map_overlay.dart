import 'package:flutter/material.dart';

import '../theme/elevation.dart';
import '../theme/radius.dart';
import '../theme/semantic/app_spacing_semantics.dart';

class AppMapOverlay extends StatelessWidget {
  const AppMapOverlay({
    super.key,
    required this.child,
    this.maxHeightFactor = 0.4,
    this.padding = const EdgeInsets.all(AppSpacingSemantics.inset.sheet),
  });

  final Widget child;
  final double maxHeightFactor;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final maxHeight = MediaQuery.of(context).size.height * maxHeightFactor;

    return Align(
      alignment: Alignment.bottomCenter,
      child: Padding(
        padding: padding,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: maxHeight),
          child: Material(
            color: colorScheme.surface,
            elevation: AppElevation.sheet,
            shadowColor: AppElevation.shadow,
            surfaceTintColor: AppElevation.surfaceTint,
            shape: RoundedRectangleBorder(borderRadius: AppRadius.sheet),
            child: SafeArea(
              top: false,
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}
