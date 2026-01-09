import 'package:flutter/material.dart';

import '../theme/semantic/app_spacing_semantics.dart';

class AppCheckbox extends StatelessWidget {
  const AppCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    this.label,
    this.description,
    this.enabled = true,
    this.debugLabel,
  });

  final bool value;
  final ValueChanged<bool?>? onChanged;
  final String? label;
  final String? description;
  final bool enabled;
  final String? debugLabel;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final resolvedOnChanged = enabled && onChanged != null
        ? (bool? nextValue) {
            debugPrint(
              'AppCheckbox: ${debugLabel ?? label ?? 'checkbox'} changed to $nextValue',
            );
            onChanged?.call(nextValue);
          }
        : null;

    return ConstrainedBox(
      constraints: const BoxConstraints(
        minHeight: AppSpacingSemantics.control.minHeight,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Checkbox(
            value: value,
            onChanged: resolvedOnChanged,
            activeColor: colorScheme.primary,
            checkColor: colorScheme.onPrimary,
            side: BorderSide(color: colorScheme.outline),
          ),
          const SizedBox(width: AppSpacingSemantics.gap.inline),
          if (label != null || description != null)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(
                  top: AppSpacingSemantics.gap.compact,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (label != null)
                      Text(label!, style: textTheme.bodyMedium),
                    if (description != null)
                      Padding(
                        padding: const EdgeInsets.only(
                          top: AppSpacingSemantics.gap.compact,
                        ),
                        child: Text(
                          description!,
                          style: textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
