import 'package:flutter/material.dart';

import '../../../../../app/l10n/app_localizations_ext.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../../../app/l10n/number_formatters.dart';
import '../../../../../app/theme/semantic/app_spacing_semantics.dart';
import '../../../../../app/widgets/app_button.dart';
import '../../../../../app/widgets/app_state_view.dart';
import '../../../../trips/domain/entities/trip.dart';
import '../../../../trips/presentation/widgets/trip_tracking_card.dart';
import 'trip_tracking_sheet.dart';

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
            TripTrackingCard(
              title: l10n.tripReceiptTitle,
              statusLabel: l10n.tripIdTitle,
              statusValue: trip.id,
              details: _buildReceiptDetails(context, trip, l10n),
            ),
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

  List<TripTrackingDetail> _buildReceiptDetails(
    BuildContext context,
    Trip trip,
    AppLocalizations l10n,
  ) {
    final details = <TripTrackingDetail>[];

    final durationMinutes = (trip.tripDurationSeconds / 60).floor();
    final distanceKm = trip.tripDistanceMeters / 1000;
    final formattedDistance = formatDecimal(context, distanceKm, 1);

    // Total fare (most prominent)
    final totalCents = trip.actualFareCents ?? trip.estimatedFareCents;
    if (totalCents != null) {
      details.add(
        TripTrackingDetail(
          label: l10n.totalFareLabel,
          value: formatCurrency(context, totalCents / 100),
        ),
      );
    }

    // Trip duration
    if (trip.tripDurationSeconds > 0) {
      details.add(
        TripTrackingDetail(
          label: l10n.tripDurationLabel,
          value: l10n.durationMinutesValue(durationMinutes),
        ),
      );
    }

    // Trip distance
    if (trip.tripDistanceMeters > 0) {
      details.add(
        TripTrackingDetail(
          label: l10n.tripDistanceLabel,
          value: l10n.distanceValue(formattedDistance),
        ),
      );
    }

    // Wait time
    if (trip.waitingMinutes > 0) {
      details.add(
        TripTrackingDetail(
          label: l10n.tripWaitingLabel,
          value: l10n.durationMinutesValue(trip.waitingMinutes),
        ),
      );
    }

    // Fare multiplier (if surge/time pricing applied)
    if (trip.fareMultiplier != null && trip.fareMultiplier! > 1.0) {
      details.add(
        TripTrackingDetail(
          label: l10n.fareMultiplierLabel,
          value: '${trip.fareMultiplier!.toStringAsFixed(2)}x',
        ),
      );
    }

    return details;
  }
}
