import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/trip_event.dart';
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
    );
  }

  Map<String, dynamic> toCreateJson(TripEvent event) {
    return {
      'fromState': _stateToValue(event.fromState),
      'toState': _stateToValue(event.toState),
      'actorId': event.actorId,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }

  TripState _mapState(Object? value) {
    final raw = value?.toString();
    switch (raw) {
      case 'requested':
        return TripState.requested;
      case 'accepted':
        return TripState.accepted;
      case 'arrived':
        return TripState.arrived;
      case 'inProgress':
        return TripState.inProgress;
      case 'completed':
        return TripState.completed;
      case 'cancelled':
        return TripState.cancelled;
      default:
        return TripState.requested;
    }
  }

  String _stateToValue(TripState state) {
    switch (state) {
      case TripState.requested:
        return 'requested';
      case TripState.accepted:
        return 'accepted';
      case TripState.arrived:
        return 'arrived';
      case TripState.inProgress:
        return 'inProgress';
      case TripState.completed:
        return 'completed';
      case TripState.cancelled:
        return 'cancelled';
    }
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
