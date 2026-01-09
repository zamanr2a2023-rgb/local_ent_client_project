import 'package:flutter/widgets.dart';

import '../theme/semantic/app_spacing_semantics.dart';

enum AppSpacerSize {
  compact,
  inline,
  stack,
  section,
  insetPage,
  insetCard,
  insetSheet,
  controlInlineGap,
}

class AppSpacer extends StatelessWidget {
  const AppSpacer({
    super.key,
    required this.size,
    this.axis = Axis.vertical,
  });

  final AppSpacerSize size;
  final Axis axis;

  factory AppSpacer.compact({Key? key, Axis axis = Axis.vertical}) =>
      AppSpacer(key: key, size: AppSpacerSize.compact, axis: axis);

  factory AppSpacer.inline({Key? key, Axis axis = Axis.horizontal}) =>
      AppSpacer(key: key, size: AppSpacerSize.inline, axis: axis);

  factory AppSpacer.stack({Key? key, Axis axis = Axis.vertical}) =>
      AppSpacer(key: key, size: AppSpacerSize.stack, axis: axis);

  factory AppSpacer.section({Key? key, Axis axis = Axis.vertical}) =>
      AppSpacer(key: key, size: AppSpacerSize.section, axis: axis);

  factory AppSpacer.insetPage({Key? key, Axis axis = Axis.vertical}) =>
      AppSpacer(key: key, size: AppSpacerSize.insetPage, axis: axis);

  factory AppSpacer.insetCard({Key? key, Axis axis = Axis.vertical}) =>
      AppSpacer(key: key, size: AppSpacerSize.insetCard, axis: axis);

  factory AppSpacer.insetSheet({Key? key, Axis axis = Axis.vertical}) =>
      AppSpacer(key: key, size: AppSpacerSize.insetSheet, axis: axis);

  factory AppSpacer.controlInlineGap({Key? key, Axis axis = Axis.horizontal}) =>
      AppSpacer(key: key, size: AppSpacerSize.controlInlineGap, axis: axis);

  @override
  Widget build(BuildContext context) {
    assert(() {
      debugPrint('AppSpacer: size=${size.name} axis=${axis.name}');
      return true;
    }());

    final dimension = _resolveSize(size);

    return SizedBox(
      width: axis == Axis.horizontal ? dimension : null,
      height: axis == Axis.vertical ? dimension : null,
    );
  }

  double _resolveSize(AppSpacerSize size) {
    switch (size) {
      case AppSpacerSize.compact:
        return AppSpacingSemantics.gap.compact;
      case AppSpacerSize.inline:
        return AppSpacingSemantics.gap.inline;
      case AppSpacerSize.stack:
        return AppSpacingSemantics.gap.stack;
      case AppSpacerSize.section:
        return AppSpacingSemantics.gap.section;
      case AppSpacerSize.insetPage:
        return AppSpacingSemantics.inset.page;
      case AppSpacerSize.insetCard:
        return AppSpacingSemantics.inset.card;
      case AppSpacerSize.insetSheet:
        return AppSpacingSemantics.inset.sheet;
      case AppSpacerSize.controlInlineGap:
        return AppSpacingSemantics.control.inlineGap;
    }
  }
}
