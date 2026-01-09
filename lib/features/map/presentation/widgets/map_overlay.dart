import 'package:flutter/material.dart';

import '../../../../app/theme/semantic/app_spacing_semantics.dart';

class MapOverlay extends StatelessWidget {
  const MapOverlay({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacingSemantics.gap.section),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: padding,
        child: child,
      ),
    );
  }
}
