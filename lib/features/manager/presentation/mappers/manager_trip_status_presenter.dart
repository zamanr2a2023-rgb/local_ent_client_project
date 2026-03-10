import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../trips/domain/entities/trip_state.dart';

enum ManagerTripStatusTone {
  info,
  success,
  warning,
  error,
}

class ManagerTripStatusPresentation {
  const ManagerTripStatusPresentation({
    required this.label,
    required this.icon,
    required this.foregroundColor,
    required this.backgroundColor,
    required this.tone,
  });

  final String label;
  final IconData icon;
  final Color foregroundColor;
  final Color backgroundColor;
  final ManagerTripStatusTone tone;
}

class ManagerTripStatusPresenter {
  const ManagerTripStatusPresenter();

  ManagerTripStatusPresentation present({
    required AppLocalizations l10n,
    required TripState state,
  }) {
    final label = _labelForState(l10n, state);
    final tone = _toneForState(state);
    final colors = _colorsForTone(tone);
    return ManagerTripStatusPresentation(
      label: label,
      tone: tone,
      icon: _iconForTone(tone),
      foregroundColor: colors.foregroundColor,
      backgroundColor: colors.backgroundColor,
    );
  }

  String _labelForState(AppLocalizations l10n, TripState state) {
    switch (state) {
      case TripState.requested:
        return l10n.driverTripsStatusRequested;
      case TripState.driverAssignedWaitingAcceptance:
        return l10n.driverTripsStatusAssigned;
      case TripState.driverAccepted:
        return l10n.driverTripsStatusAccepted;
      case TripState.driverDeclined:
        return l10n.driverTripsStatusDeclined;
      case TripState.noDriversAvailable:
        return l10n.clientDashboardCurrentTripStatusNoDriversAvailable;
      case TripState.driverEnRoute:
        return l10n.driverTripsStatusEnRoute;
      case TripState.driverArrived:
        return l10n.driverTripsStatusArrived;
      case TripState.inTrip:
        return l10n.driverTripsStatusInTrip;
      case TripState.arrivedDestination:
        return l10n.driverTripsStatusArrivedDestination;
      case TripState.extensionWindow:
        return l10n.driverTripsStatusExtensionWindow;
      case TripState.completed:
        return l10n.driverTripsStatusCompleted;
      case TripState.chargeApplied:
        return l10n.driverTripsStatusChargeApplied;
      case TripState.cancelledByClient:
        return l10n.driverTripsStatusCancelledByClient;
      case TripState.cancelledByDriver:
        return l10n.driverTripsStatusCancelledByDriver;
      case TripState.noShow:
        return l10n.driverTripsStatusNoShow;
    }
  }

  ManagerTripStatusTone _toneForState(TripState state) {
    switch (state) {
      case TripState.completed:
      case TripState.chargeApplied:
        return ManagerTripStatusTone.success;
      case TripState.noDriversAvailable:
        return ManagerTripStatusTone.warning;
      case TripState.cancelledByClient:
      case TripState.cancelledByDriver:
      case TripState.noShow:
        return ManagerTripStatusTone.error;
      case TripState.requested:
      case TripState.driverAssignedWaitingAcceptance:
      case TripState.driverAccepted:
      case TripState.driverDeclined:
      case TripState.driverEnRoute:
      case TripState.driverArrived:
      case TripState.inTrip:
      case TripState.arrivedDestination:
      case TripState.extensionWindow:
        return ManagerTripStatusTone.info;
    }
  }

  IconData _iconForTone(ManagerTripStatusTone tone) {
    switch (tone) {
      case ManagerTripStatusTone.success:
        return Icons.check_circle;
      case ManagerTripStatusTone.warning:
        return Icons.warning_amber_rounded;
      case ManagerTripStatusTone.error:
        return Icons.cancel;
      case ManagerTripStatusTone.info:
        return Icons.info_outline;
    }
  }

  _TripStatusPalette _colorsForTone(ManagerTripStatusTone tone) {
    switch (tone) {
      case ManagerTripStatusTone.success:
        return _TripStatusPalette(
          foregroundColor: AppColors.success,
          backgroundColor: AppColors.success.withAlpha(24),
        );
      case ManagerTripStatusTone.warning:
        return _TripStatusPalette(
          foregroundColor: AppColors.warning,
          backgroundColor: AppColors.warning.withAlpha(24),
        );
      case ManagerTripStatusTone.error:
        return _TripStatusPalette(
          foregroundColor: AppColors.error,
          backgroundColor: AppColors.error.withAlpha(24),
        );
      case ManagerTripStatusTone.info:
        return const _TripStatusPalette(
          foregroundColor: AppColors.onBrandContainer,
          backgroundColor: AppColors.brandContainer,
        );
    }
  }
}

class _TripStatusPalette {
  const _TripStatusPalette({
    required this.foregroundColor,
    required this.backgroundColor,
  });

  final Color foregroundColor;
  final Color backgroundColor;
}
