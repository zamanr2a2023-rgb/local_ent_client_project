import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/trip_event.dart';
import '../../domain/entities/trip_event_type.dart';
import '../../domain/entities/trip_state.dart';

class TripEventFirestoreMapper {
  const TripEventFirestoreMapper();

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
    };
  }

  TripState _mapState(Object? value) {
    final raw = value?.toString();
    switch (raw?.toString().toLowerCase()) {
      case 'requested':
        return TripState.requested;
      case 'driver_assigned_waiting_acceptance':
      case 'driver_assigned':
      case 'accepted':
        return TripState.driverAssignedWaitingAcceptance;
      case 'driver_accepted':
        return TripState.driverAccepted;
      case 'driver_en_route':
        return TripState.driverEnRoute;
      case 'driver_declined':
        return TripState.driverDeclined;
      case 'no_drivers_available':
      case 'unfulfilled':
        return TripState.noDriversAvailable;
      case 'driver_arrived':
        return TripState.driverArrived;
      case 'arrived':
      case 'inprogress':
      case 'in_progress':
      case 'in_trip':
        return TripState.inTrip;
      case 'arrived_destination':
        return TripState.arrivedDestination;
      case 'extension_window':
        return TripState.extensionWindow;
      case 'completed':
        return TripState.completed;
      case 'charged':
      case 'charge_applied':
        return TripState.chargeApplied;
      case 'cancelled_by_client':
        return TripState.cancelledByClient;
      case 'cancelled_by_driver':
        return TripState.cancelledByDriver;
      case 'no_show':
        return TripState.noShow;
      case 'cancelled':
        return TripState.cancelledByClient;
      default:
        return TripState.requested;
    }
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
      default:
        return TripEventType.stateTransition;
    }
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
