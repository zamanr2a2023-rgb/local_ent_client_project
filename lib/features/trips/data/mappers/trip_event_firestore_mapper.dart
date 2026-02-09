import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/trip_event.dart';
import '../../domain/entities/trip_event_type.dart';
import '../../domain/entities/trip_state.dart';

class TripEventFirestoreMapper {
  const TripEventFirestoreMapper();

  static const int _tripEventTtlDays = 90;

  TripEvent fromJson(
    Map<String, dynamic> json, {
    required String id,
    required String tripId,
  }) {
    return TripEvent(
      id: id,
      tripId: tripId,
      fromState: _mapState(json['fromState']),
      toState: _mapState(json['toState']),
      actorId: json['actorId'] as String? ?? '',
      createdAt: _mapDate(json['createdAt']),
      type: _mapEventType(json['eventType']),
      metadata: _mapMetadata(json['metadata']),
    );
  }

  Map<String, dynamic> toCreateJson(TripEvent event) {
    return {
      'fromState': _stateToValue(event.fromState),
      'toState': _stateToValue(event.toState),
      'actorId': event.actorId,
      'eventType': _eventTypeToValue(event.type),
      if (event.metadata.isNotEmpty) 'metadata': event.metadata,
      'createdAt': FieldValue.serverTimestamp(),
      'tripEventExpiresAt': Timestamp.fromDate(
        DateTime.now().add(const Duration(days: _tripEventTtlDays)),
      ),
    };
  }

  TripState _mapState(Object? value) {
    final raw = value?.toString().toUpperCase();
    switch (raw) {
      case 'REQUESTED':
        return TripState.requested;
      case 'DRIVER_ASSIGNED_WAITING_ACCEPTANCE':
        return TripState.driverAssignedWaitingAcceptance;
      case 'DRIVER_ACCEPTED':
        return TripState.driverAccepted;
      case 'DRIVER_EN_ROUTE':
        return TripState.driverEnRoute;
      case 'DRIVER_DECLINED':
        return TripState.driverDeclined;
      case 'NO_DRIVERS_AVAILABLE':
        return TripState.noDriversAvailable;
      case 'DRIVER_ARRIVED':
        return TripState.driverArrived;
      case 'IN_TRIP':
        return TripState.inTrip;
      case 'ARRIVED_DESTINATION':
        return TripState.arrivedDestination;
      case 'EXTENSION_WINDOW':
        return TripState.extensionWindow;
      case 'COMPLETED':
        return TripState.completed;
      case 'CHARGE_APPLIED':
        return TripState.chargeApplied;
      case 'CANCELLED_BY_CLIENT':
        return TripState.cancelledByClient;
      case 'CANCELLED_BY_DRIVER':
        return TripState.cancelledByDriver;
      case 'NO_SHOW':
        return TripState.noShow;
    }
    throw StateError('Estado de viagem inválido: $value');
  }

  String _stateToValue(TripState state) {
    switch (state) {
      case TripState.requested:
        return 'requested';
      case TripState.driverAssignedWaitingAcceptance:
        return 'driver_assigned_waiting_acceptance';
      case TripState.driverAccepted:
        return 'driver_accepted';
      case TripState.driverEnRoute:
        return 'driver_en_route';
      case TripState.driverDeclined:
        return 'driver_declined';
      case TripState.noDriversAvailable:
        return 'no_drivers_available';
      case TripState.driverArrived:
        return 'driver_arrived';
      case TripState.inTrip:
        return 'in_trip';
      case TripState.arrivedDestination:
        return 'arrived_destination';
      case TripState.extensionWindow:
        return 'extension_window';
      case TripState.completed:
        return 'completed';
      case TripState.chargeApplied:
        return 'charge_applied';
      case TripState.cancelledByClient:
        return 'cancelled_by_client';
      case TripState.cancelledByDriver:
        return 'cancelled_by_driver';
      case TripState.noShow:
        return 'no_show';
    }
  }

  TripEventType _mapEventType(Object? value) {
    final raw = value?.toString().toLowerCase();
    switch (raw) {
      case 'surcharge_proposed':
        return TripEventType.surchargeProposed;
      case 'surcharge_approved':
        return TripEventType.surchargeApproved;
      case 'surcharge_rejected':
        return TripEventType.surchargeRejected;
      case 'state_transition':
        return TripEventType.stateTransition;
    }
    throw StateError('eventType inválido: $value');
  }

  String _eventTypeToValue(TripEventType type) {
    switch (type) {
      case TripEventType.stateTransition:
        return 'state_transition';
      case TripEventType.surchargeProposed:
        return 'surcharge_proposed';
      case TripEventType.surchargeApproved:
        return 'surcharge_approved';
      case TripEventType.surchargeRejected:
        return 'surcharge_rejected';
    }
  }

  Map<String, dynamic> _mapMetadata(Object? value) {
    if (value is Map) {
      return Map<String, dynamic>.from(value);
    }
    return const {};
  }

  DateTime? _mapDate(Object? value) {
    if (value is Timestamp) {
      return value.toDate();
    }
    if (value is DateTime) {
      return value;
    }
    if (value is String) {
      return DateTime.tryParse(value);
    }
    return null;
  }
}
