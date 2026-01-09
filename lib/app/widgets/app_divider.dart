import 'package:flutter/material.dart';

import '../theme/semantic/app_color_semantics.dart';

enum AppDividerEmphasis { subtle, defaultBorder }

class AppDivider extends StatelessWidget {
  const AppDivider({
    super.key,
    this.emphasis = AppDividerEmphasis.subtle,
    this.indent,
    this.endIndent,
  });

  final AppDividerEmphasis emphasis;
  final double? indent;
  final double? endIndent;

  @override
  Widget build(BuildContext context) {
    assert(() {
      debugPrint('AppDivider: emphasis=${emphasis.name}');
      return true;
    }());

    return Divider(
      color: _resolveColor(emphasis),
      indent: indent,
      endIndent: endIndent,
    );
  }

  Color _resolveColor(AppDividerEmphasis emphasis) {
    switch (emphasis) {
      case AppDividerEmphasis.subtle:
        return AppColorSemantics.border.subtle;
      case AppDividerEmphasis.defaultBorder:
        return AppColorSemantics.border.defaultBorder;
    }
  }
}
