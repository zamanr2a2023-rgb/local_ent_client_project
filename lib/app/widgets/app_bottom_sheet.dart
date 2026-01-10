import 'package:flutter/material.dart';

import '../theme/radius.dart';
import '../theme/semantic/app_color_semantics.dart';
import '../theme/semantic/app_spacing_semantics.dart';
import '../theme/typography.dart';

class AppBottomSheet extends StatelessWidget {
  const AppBottomSheet({
    super.key,
    required this.child,
    this.title,
    this.subtitle,
    this.showDragHandle = true,
  });

  final Widget child;
  final String? title;
  final String? subtitle;
  final bool showDragHandle;

  static Future<T?> show<T>({
    required BuildContext context,
    required Widget child,
    String? title,
    String? subtitle,
    bool showDragHandle = true,
    bool isScrollControlled = true,
  }) {
    debugPrint('AppBottomSheet: showing sheet');
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: isScrollControlled,
      showDragHandle: showDragHandle,
      barrierColor: AppColorSemantics.surface.scrim,
      builder: (context) => AppBottomSheet(
        title: title,
        subtitle: subtitle,
        showDragHandle: showDragHandle,
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          left: AppSpacingSemantics.insetSheet,
          right: AppSpacingSemantics.insetSheet,
          bottom: MediaQuery.of(context).viewInsets.bottom +
              AppSpacingSemantics.insetSheet,
          top: AppSpacingSemantics.insetSheet,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (title != null) Text(title!, style: textTheme.title),
            if (subtitle != null) ...[
              SizedBox(height: AppSpacingSemantics.gapCompact),
              Text(subtitle!, style: textTheme.body),
            ],
            if (title != null || subtitle != null)
              SizedBox(height: AppSpacingSemantics.gapSection),
            DecoratedBox(
              decoration: BoxDecoration(
                color: AppColorSemantics.surface.overlay,
                borderRadius: AppRadius.sheet,
              ),
              child: child,
            ),
          ],
        ),
      ),
    );
  }
}
