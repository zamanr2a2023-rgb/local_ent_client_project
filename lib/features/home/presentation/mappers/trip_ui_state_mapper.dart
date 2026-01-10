import 'dart:developer';

import '../../../trips/domain/entities/trip_status.dart';
import '../../../../app/home/controller/trip_ui_state.dart';

class TripUiStateMapper {
  const TripUiStateMapper();

  TripUiState fromStatus(TripStatus? status) {
    if (status == null) {
      log(
        'TripUiStateMapper: status=<null> -> ${const NoActiveTrip().name}.',
        name: 'TripUiStateMapper',
      );
      return const NoActiveTrip();
    }

    final nextState = switch (status) {
      TripStatus.requested => const MatchingSearchingState(),
      TripStatus.assigned => const AssignedPendingState(),
      TripStatus.accepted || TripStatus.enRoute =>
        const DriverEnRouteState(),
      TripStatus.arrived => const ArrivedAtPickupState(),
      TripStatus.inTrip => const InTripState(),
      TripStatus.atDestination => const ArrivedDestinationState(),
      TripStatus.extensionWindow => const FinalizationWindowState(),
      TripStatus.finalized || TripStatus.charged =>
        const CompletedReceiptState(),
      TripStatus.declined => const MatchFailedState(),
      TripStatus.cancelledByClient => const CanceledState(),
      TripStatus.cancelledByDriver => const DriverCanceledState(),
      TripStatus.noShow => const RecoveryRequiredState(),
    };

    log(
      'TripUiStateMapper: status=${status.name} -> ${nextState.name}.',
      name: 'TripUiStateMapper',
    );
    return nextState;
  }
}
