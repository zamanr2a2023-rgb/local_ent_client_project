import 'package:flutter/material.dart';

import '../l10n/app_localizations_ext.dart';
import '../theme/primitives/app_size_primitives.dart';
import '../theme/semantic/app_color_semantics.dart';
import '../theme/semantic/app_spacing_semantics.dart';
import '../theme/semantic/app_tones.dart';
import '../theme/semantic/app_typography_semantics.dart';
import '../../features/trips/presentation/tokens/trip_status_presentation.dart';

class AppTimeline extends StatelessWidget {
  const AppTimeline({
    super.key,
    required this.items,
  });

  final List<TripStatusTimelineItem> items;

  @override
  Widget build(BuildContext context) {
    assert(() {
      debugPrint('AppTimeline: items=${items.length}');
      return true;
    }());

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: List.generate(
        items.length,
        (index) => _buildStep(
          context,
          items[index],
          isLast: index == items.length - 1,
        ),
      ),
    );
  }

  Widget _buildStep(
    BuildContext context,
    TripStatusTimelineItem item, {
    required bool isLast,
  }) {
    final colors = item.presentation.tone.colors();
    final label = item.presentation.localizedLabel(context.l10n);
    final indicatorColors = _indicatorColors(item, colors);
    final labelStyle = _labelStyle(item, colors);
    final connectorColor = _connectorColor(item, colors);

    return Padding(
      padding: EdgeInsets.only(
        bottom: isLast ? 0 : AppSpacingSemantics.gap.stack,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: AppSizePrimitives.iconMd,
                height: AppSizePrimitives.iconMd,
                decoration: BoxDecoration(
                  color: indicatorColors.background,
                  shape: BoxShape.circle,
                  border: indicatorColors.borderColor == null
                      ? null
                      : Border.all(color: indicatorColors.borderColor!),
                ),
                child: Icon(
                  item.presentation.icon.toIconData(),
                  size: AppSizePrimitives.iconSm,
                  color: indicatorColors.foreground,
                ),
              ),
              if (!isLast) ...[
                const SizedBox(height: AppSpacingSemantics.gap.compact),
                Container(
                  width: 2,
                  height: AppSpacingSemantics.gap.section,
                  color: connectorColor,
                ),
              ],
            ],
          ),
          const SizedBox(width: AppSpacingSemantics.gap.inline),
          Expanded(
            child: Text(
              label,
              style: labelStyle,
            ),
          ),
        ],
      ),
    );
  }

  _TimelineIndicatorColors _indicatorColors(
    TripStatusTimelineItem item,
    AppToneColors colors,
  ) {
    switch (item.state) {
      case TripStatusTimelineState.completed:
        return _TimelineIndicatorColors(
          background: colors.accent,
          foreground: AppColorSemantics.text.onAccent,
        );
      case TripStatusTimelineState.current:
        return _TimelineIndicatorColors(
          background: colors.background,
          foreground: colors.accent,
          borderColor: colors.accent,
        );
      case TripStatusTimelineState.upcoming:
        return _TimelineIndicatorColors(
          background: AppColorSemantics.surface.containerLow,
          foreground: AppColorSemantics.text.secondary,
          borderColor: AppColorSemantics.border.subtle,
        );
    }
  }

  TextStyle _labelStyle(
    TripStatusTimelineItem item,
    AppToneColors colors,
  ) {
    switch (item.state) {
      case TripStatusTimelineState.completed:
        return AppTypographySemantics.body.medium.copyWith(
          color: AppColorSemantics.text.primary,
        );
      case TripStatusTimelineState.current:
        return AppTypographySemantics.bodyStrong.medium.copyWith(
          color: colors.accent,
        );
      case TripStatusTimelineState.upcoming:
        return AppTypographySemantics.body.medium.copyWith(
          color: AppColorSemantics.text.secondary,
        );
    }
  }

  Color _connectorColor(
    TripStatusTimelineItem item,
    AppToneColors colors,
  ) {
    switch (item.state) {
      case TripStatusTimelineState.completed:
        return colors.accent;
      case TripStatusTimelineState.current:
        return colors.accent;
      case TripStatusTimelineState.upcoming:
        return AppColorSemantics.border.subtle;
    }
  }
}

class _TimelineIndicatorColors {
  const _TimelineIndicatorColors({
    required this.background,
    required this.foreground,
    this.borderColor,
  });

  final Color background;
  final Color foreground;
  final Color? borderColor;
}
