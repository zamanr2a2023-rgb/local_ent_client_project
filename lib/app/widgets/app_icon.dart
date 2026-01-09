import 'package:flutter/material.dart';

import '../theme/primitives/app_size_primitives.dart';
import '../theme/semantic/app_tones.dart';

enum AppIconSize { small, medium, large }

class AppIcon extends StatelessWidget {
  const AppIcon(
    this.icon, {
    super.key,
    this.tone = Tone.neutral,
    this.size = AppIconSize.medium,
    this.semanticLabel,
  });

  final IconData icon;
  final Tone tone;
  final AppIconSize size;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    assert(() {
      debugPrint('AppIcon: size=${size.name} tone=${tone.name}');
      return true;
    }());

    return Icon(
      icon,
      size: _resolveSize(size),
      color: tone.colors().foreground,
      semanticLabel: semanticLabel,
    );
  }

  double _resolveSize(AppIconSize size) {
    switch (size) {
      case AppIconSize.small:
        return AppSizePrimitives.iconSm;
      case AppIconSize.medium:
        return AppSizePrimitives.iconMd;
      case AppIconSize.large:
        return AppSizePrimitives.iconLg;
    }
  }
}
