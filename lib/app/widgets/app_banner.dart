import 'package:flutter/material.dart';

import '../theme/radius.dart';
import '../theme/semantic/app_spacing_semantics.dart';
import '../theme/semantic/app_tones.dart';

class AppBanner extends StatelessWidget {
  const AppBanner({
    super.key,
    required this.title,
    required this.message,
    this.tone = Tone.info,
    this.action,
  });

  final String title;
  final String message;
  final Tone tone;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = tone.colors();
    final icon = _iconForTone();

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.background,
        borderRadius: AppRadius.card,
        border: Border.all(color: colors.accent),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacingSemantics.inset.card),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: colors.foreground),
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
  IconData _iconForTone() {
    switch (tone) {
      case Tone.neutral:
      case Tone.info:
        return Icons.info_outline;
      case Tone.success:
        return Icons.check_circle_outline;
      case Tone.warning:
        return Icons.warning_amber_outlined;
      case Tone.error:
        return Icons.error_outline;
    }
  }
}
