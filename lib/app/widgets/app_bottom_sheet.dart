import 'package:flutter/material.dart';

import '../theme/radius.dart';
import '../theme/semantic/app_spacing_semantics.dart';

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
          left: AppSpacingSemantics.inset.sheet,
          right: AppSpacingSemantics.inset.sheet,
          bottom: MediaQuery.of(context).viewInsets.bottom +
              AppSpacingSemantics.inset.sheet,
          top: AppSpacingSemantics.inset.sheet,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (title != null) Text(title!, style: textTheme.titleLarge),
            if (subtitle != null) ...[
              const SizedBox(height: AppSpacingSemantics.gap.compact),
              Text(subtitle!, style: textTheme.bodyMedium),
            ],
            if (title != null || subtitle != null)
              const SizedBox(height: AppSpacingSemantics.gap.section),
            DecoratedBox(
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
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
