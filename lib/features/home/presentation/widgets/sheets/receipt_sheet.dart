import 'package:flutter/material.dart';

import '../../../../../app/l10n/app_localizations_ext.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../../../app/l10n/number_formatters.dart';
import '../../../../../app/theme/semantic/app_spacing_semantics.dart';
import '../../../../../app/widgets/app_button.dart';
import '../../../../../app/widgets/app_state_view.dart';
import '../../../../../app/widgets/app_surface.dart';
import '../../../../trips/domain/entities/trip.dart';

class ReceiptSheet extends StatelessWidget {
  const ReceiptSheet({super.key, required this.data, required this.onDone});

  final TripTrackingSheetData data;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final trip = data.trip;
    final l10n = context.l10n;

    if (trip == null) {
      return AppStateView(
        variant: AppStateViewVariant.empty,
        title: l10n.tripReceiptTitle,
        message: l10n.tripDataUnavailableMessage,
      );
    }

    return Padding(
      padding: EdgeInsets.all(AppSpacingSemantics.gapSection),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.tripReceiptTitle,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            SizedBox(height: AppSpacingSemantics.gapInline),
            Text(
              l10n.tripIdTitle,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            Text(
              trip.id,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            SizedBox(height: AppSpacingSemantics.gapSection),
            _ReceiptSummaryCard(trip: trip),
            SizedBox(height: AppSpacingSemantics.gapSection),
            _ReceiptBreakdownCard(trip: trip),
            SizedBox(height: AppSpacingSemantics.gapSection),
            AppButton(
              label: l10n.doneCta,
              onPressed: onDone,
              isFullWidth: true,
              variant: AppButtonVariant.primary,
            ),
          ],
        ),
      ),
    );
  }
}

class _ReceiptSummaryCard extends StatelessWidget {
  const _ReceiptSummaryCard({required this.trip});

  final Trip trip;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final totalCents = trip.actualFareCents ?? trip.estimatedFareCents;
    return AppSurface(
      variant: AppSurfaceVariant.container,
      border: AppSurfaceBorder.subtle,
      elevation: AppSurfaceElevation.raised,
      child: Padding(
        padding: EdgeInsets.all(AppSpacingSemantics.gapSection),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.totalFareLabel,
              style: Theme.of(context).textTheme.labelMedium,
            ),
            SizedBox(height: AppSpacingSemantics.gapInline),
            Text(
              totalCents == null
                  ? l10n.unavailableMessage
                  : formatCurrency(context, totalCents / 100),
              style: Theme.of(context).textTheme.headlineSmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _ReceiptBreakdownCard extends StatelessWidget {
  const _ReceiptBreakdownCard({required this.trip});

  final Trip trip;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final durationMinutes = (trip.tripDurationSeconds / 60).floor();
    final distanceKm = trip.tripDistanceMeters / 1000;
    final formattedDistance = formatDecimal(context, distanceKm, 1);
    return AppSurface(
      variant: AppSurfaceVariant.containerLowest,
      border: AppSurfaceBorder.subtle,
      child: Padding(
        padding: EdgeInsets.all(AppSpacingSemantics.gapSection),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.tripReceiptBreakdownTitle,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            SizedBox(height: AppSpacingSemantics.gapInline),
            _ReceiptRow(
              label: l10n.tripDurationLabel,
              value: trip.tripDurationSeconds > 0
                  ? l10n.durationMinutesValue(durationMinutes)
                  : '—',
            ),
            SizedBox(height: AppSpacingSemantics.gapInline),
            _ReceiptRow(
              label: l10n.tripDistanceLabel,
              value: trip.tripDistanceMeters > 0
                  ? l10n.distanceValue(formattedDistance)
                  : '—',
            ),
            if (trip.waitingMinutes > 0) ...[
              SizedBox(height: AppSpacingSemantics.gapInline),
              _ReceiptRow(
                label: l10n.tripWaitingLabel,
                value: l10n.durationMinutesValue(trip.waitingMinutes),
              ),
            ],
            if (trip.fareMultiplier != null && trip.fareMultiplier! > 1.0) ...[
              SizedBox(height: AppSpacingSemantics.gapInline),
              _ReceiptRow(
                label: l10n.fareMultiplierLabel,
                value: '${trip.fareMultiplier!.toStringAsFixed(2)}x',
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ReceiptRow extends StatelessWidget {
  const _ReceiptRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: Theme.of(context).textTheme.bodyMedium),
        Text(value, style: Theme.of(context).textTheme.titleSmall),
      ],
    );
  }
}
