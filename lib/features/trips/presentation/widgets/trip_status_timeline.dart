import 'package:flutter/material.dart';

import '../../../../app/l10n/app_localizations_ext.dart';
import '../../../../app/theme/primitives/app_size_primitives.dart';
import '../../../../app/theme/semantic/app_spacing_semantics.dart';
import '../tokens/trip_status_presentation.dart';

class TripStatusTimeline extends StatelessWidget {
  const TripStatusTimeline({
    super.key,
    required this.items,
  });

  final List<TripStatusTimelineItem> items;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: items
          .map(
            (item) {
              final colors = item.presentation.tone.colors(colorScheme);
              final isUpcoming = item.state == TripStatusTimelineState.upcoming;
              final isCurrent = item.state == TripStatusTimelineState.current;
              final labelStyle = textTheme.bodySmall?.copyWith(
                color: isUpcoming ? colorScheme.onSurfaceVariant : colors.foreground,
                fontWeight: isCurrent
                    ? FontWeight.w600
                    : item.presentation.emphasis == TripStatusEmphasis.strong
                        ? FontWeight.w600
                        : textTheme.bodySmall?.fontWeight,
              );

              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpacingSemantics.gap.inline),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      item.presentation.icon.toIconData(),
                      size: AppSizePrimitives.iconSm,
                      color: isUpcoming ? colorScheme.onSurfaceVariant : colors.foreground,
                    ),
                    const SizedBox(width: AppSpacingSemantics.gap.compact),
                    Expanded(
                      child: Text(
                        item.presentation.localizedLabel(context.l10n),
                        style: labelStyle,
                      ),
                    ),
                  ],
                ),
              );
            },
          )
          .toList(growable: false),
    );
  }
}
