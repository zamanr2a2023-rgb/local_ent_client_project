import 'dart:developer';

import 'package:flutter/material.dart';

import '../../../features/tariffs/domain/repositories/tariff_repository.dart';
import '../../../features/trips/domain/entities/trip_status.dart';
import '../../l10n/app_localizations_ext.dart';
import 'package:intl/intl.dart';
import '../../theme/semantic/app_spacing_semantics.dart';
import '../../widgets/app_bottom_sheet.dart';
import '../../widgets/app_button.dart';
import '../../../features/home/domain/entities/trip_preview.dart';
import '../../di/injection.dart' as di;

class CancelConfirmSheet extends StatelessWidget {
  const CancelConfirmSheet({
    super.key,
    required this.policy,
    required this.tripStatus,
  });

  final HomeTripCancellationPolicy? policy;
  final TripStatus? tripStatus;

  static Future<bool?> show({
    required BuildContext context,
    required HomeTripCancellationPolicy? policy,
    TripStatus? tripStatus,
  }) {
    log(
      'CancelConfirmSheet: presenting cancellation confirmation (status: ${tripStatus?.name ?? "none"}).',
      name: 'CancelConfirmSheet',
    );

    final isActiveTrip =
        tripStatus != null && tripStatus != TripStatus.requested;

    return AppBottomSheet.show<bool>(
      context: context,
      title: isActiveTrip
          ? context.l10n.cancelTripTitle
          : context.l10n.cancelRequestConfirmTitle,
      subtitle: isActiveTrip
          ? context.l10n.cancelTripMessage
          : context.l10n.cancelRequestConfirmMessage,
      child: CancelConfirmSheet(policy: policy, tripStatus: tripStatus),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final l10n = context.l10n;
    final isActiveTrip =
        tripStatus != null && tripStatus != TripStatus.requested;

    return FutureBuilder<String?>(
      future: _buildFeeMessage(context),
      builder: (context, snapshot) {
        final policyMessage = _policyMessage(context);
        final feeMessage = snapshot.hasData ? snapshot.data : null;
        final isCalculating =
            snapshot.connectionState == ConnectionState.waiting &&
            tripStatus != null;

        return Padding(
          padding: EdgeInsets.all(AppSpacingSemantics.gapSection),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (policyMessage != null)
                Text(policyMessage, style: textTheme.bodySmall),
              if (policyMessage != null &&
                  (feeMessage != null || isCalculating))
                SizedBox(height: AppSpacingSemantics.gapInline),
              if (isCalculating)
                Text(
                  l10n.estimatingMessage,
                  style: textTheme.bodySmall?.copyWith(
                    fontStyle: FontStyle.italic,
                  ),
                )
              else if (feeMessage != null)
                Text(
                  feeMessage,
                  style: textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              if (policyMessage != null || feeMessage != null || isCalculating)
                SizedBox(height: AppSpacingSemantics.gapSection),
              Row(
                children: [
                  Expanded(
                    child: AppButton(
                      label: isActiveTrip
                          ? l10n.cancelTripKeepCta
                          : l10n.cancelRequestKeepCta,
                      variant: AppButtonVariant.secondary,
                      isFullWidth: true,
                      onPressed: () => Navigator.of(context).pop(false),
                    ),
                  ),
                  SizedBox(width: AppSpacingSemantics.gapInline),
                  Expanded(
                    child: AppButton(
                      label: isActiveTrip
                          ? l10n.cancelTripConfirmCta
                          : l10n.cancelRequestConfirmCta,
                      variant: AppButtonVariant.danger,
                      isFullWidth: true,
                      onPressed: isCalculating
                          ? null
                          : () => Navigator.of(context).pop(true),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Future<String?> _buildFeeMessage(BuildContext context) async {
    if (tripStatus == null || tripStatus == TripStatus.requested) {
      return null;
    }

    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toString();

    try {
      final tariffRepository = di.serviceLocator.get<TariffRepository>();
      final tariffConfig = await tariffRepository.fetchTariffConfig();

      final feeCents = _cancellationFeeForStatus(tripStatus!, tariffConfig);

      if (feeCents == 0) {
        return l10n.cancelTripNoFeeMessage;
      }

      final feeAmount = _formatCurrency(locale, feeCents / 100.0);

      if (tripStatus == TripStatus.arrived) {
        return l10n.cancelTripAfterArrivalFeeMessage(feeAmount);
      } else {
        return l10n.cancelTripBeforeArrivalFeeMessage(feeAmount);
      }
    } catch (error, stackTrace) {
      log(
        'CancelConfirmSheet: failed to fetch cancellation fee.',
        name: 'CancelConfirmSheet',
        error: error,
        stackTrace: stackTrace,
      );
      return l10n.cancelTripFeeUnavailableMessage;
    }
  }

  int _cancellationFeeForStatus(TripStatus status, dynamic tariffConfig) {
    if (status == TripStatus.arrived) {
      return tariffConfig.cancellationFeeAfterArrivalCents as int;
    }
    return tariffConfig.cancellationFeeBeforeArrivalCents as int;
  }

  String? _policyMessage(BuildContext context) {
    if (policy == null) {
      return context.l10n.cancelRequestPolicyUnavailableMessage;
    }
    final minutes = policy!.freeCancellationWindow.inMinutes;
    final durationLabel = context.l10n.durationMinutesValue(minutes);
    return context.l10n.cancelRequestPolicyWindowMessage(durationLabel);
  }

  String _formatCurrency(String locale, double value) {
    final formatter = NumberFormat.currency(
      locale: locale,
      symbol: '€',
      decimalDigits: 2,
    );
    return formatter.format(value);
  }
}
