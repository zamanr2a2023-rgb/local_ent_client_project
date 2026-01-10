import 'package:flutter/material.dart';

import '../../../../app/l10n/app_localizations_ext.dart';
import '../../../../app/theme/primitives/app_size_primitives.dart';
import '../../../../app/theme/semantic/app_spacing_semantics.dart';
import '../../../../app/theme/semantic/app_tones.dart';
import '../tokens/trip_status_presentation.dart';

class TripStatusTimeline extends StatelessWidget {
  const TripStatusTimeline({
    super.key,
    required this.items,
  });

  final List<TripStatusTimelineItem> items;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: items
          .map(
            (item) {
              final colors = item.presentation.tone.colors();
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
                padding: EdgeInsets.only(bottom: AppSpacingSemantics.gapInline),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      item.presentation.icon.toIconData(),
                      size: AppSizePrimitives.iconSm,
                      color: isUpcoming
                          ? colorScheme.onSurfaceVariant
                          : colors.foreground,
                    ),
                    SizedBox(width: AppSpacingSemantics.gapCompact),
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
