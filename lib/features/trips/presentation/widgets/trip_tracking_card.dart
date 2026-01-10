import 'package:flutter/material.dart';

import '../../../../app/theme/semantic/app_spacing_semantics.dart';
import '../../../../app/widgets/app_card.dart';

class TripTrackingDetail {
  const TripTrackingDetail({required this.label, required this.value});

  final String label;
  final String value;
}

class TripTrackingCard extends StatelessWidget {
  const TripTrackingCard({
    super.key,
    required this.title,
    required this.statusLabel,
    required this.statusValue,
    required this.details,
    this.timeline,
    this.footer,
  });

  final String title;
  final String statusLabel;
  final String statusValue;
  final List<TripTrackingDetail> details;
  final Widget? timeline;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return AppCard(
      padding: EdgeInsets.all(AppSpacingSemantics.gapSection),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(title, style: textTheme.titleMedium),
          SizedBox(height: AppSpacingSemantics.gapInline),
          _TripTrackingRow(label: statusLabel, value: statusValue),
          if (timeline != null) ...[
            SizedBox(height: AppSpacingSemantics.gapStack),
            timeline!,
          ],
          if (details.isNotEmpty) ...[
            SizedBox(height: AppSpacingSemantics.gapStack),
            ...details
                .map(
                  (detail) => Padding(
                    padding: EdgeInsets.only(bottom: AppSpacingSemantics.gapInline),
                    child: _TripTrackingRow(
                      label: detail.label,
                      value: detail.value,
                    ),
                  ),
                )
                ,
          ],
          if (footer != null) ...[
            SizedBox(height: AppSpacingSemantics.gapStack),
            footer!,
          ],
        ],
      ),
    );
  }
}

class _TripTrackingRow extends StatelessWidget {
  const _TripTrackingRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 120,
          child: Text(label, style: textTheme.bodySmall),
        ),
        Expanded(
          child: Text(value, style: textTheme.bodyMedium),
        ),
      ],
    );
  }
}
