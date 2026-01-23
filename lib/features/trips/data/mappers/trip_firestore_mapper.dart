import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/trip.dart';
import '../../domain/entities/trip_participants.dart';
import '../../domain/entities/trip_pricing_snapshot.dart';
import '../../domain/entities/trip_state.dart';
import '../../domain/entities/trip_timestamps.dart';

class TripFirestoreMapper {
  const TripFirestoreMapper();

  Trip fromJson(Map<String, dynamic> json, {required String id}) {
    final state = _mapState(json['state']);
    return Trip(
      id: id,
      state: state,
      participants: _mapParticipants(json['participants']),
      pricingSnapshot: _mapPricingSnapshot(json['pricingSnapshot']),
      timestamps: _mapTimestamps(json['timestamps']),
    );
  }

  Map<String, dynamic> toCreateJson(Trip trip) {
    return {
      'state': _stateToValue(trip.state),
      'participants': _participantsToJson(trip.participants),
      'pricingSnapshot': _pricingSnapshotToJson(trip.pricingSnapshot),
      'timestamps': _timestampsToJson(trip.timestamps),
    };
  }

  TripParticipants _mapParticipants(Object? value) {
    if (value is Map) {
      return TripParticipants(
        clientId: value['clientId'] as String? ?? '',
        driverId: value['driverId'] as String?,
        vehicleId: value['vehicleId'] as String?,
      );
    }
    return const TripParticipants(clientId: '');
  }

  TripPricingSnapshot _mapPricingSnapshot(Object? value) {
    if (value is Map) {
      return TripPricingSnapshot(
        baseCents: value['baseCents'] as int? ?? 0,
        perKmCents: value['perKmCents'] as int? ?? 0,
        perMinCents: value['perMinCents'] as int? ?? 0,
        perWaitMinCents: value['perWaitMinCents'] as int? ?? 0,
        multipliers: _mapMultipliers(value['multipliers']),
        estimatedTotalCents: value['estimatedTotalCents'] as int?,
      );
    }
    return const TripPricingSnapshot(
      baseCents: 0,
      perKmCents: 0,
      perMinCents: 0,
      perWaitMinCents: 0,
    );
  }

  TripTimestamps _mapTimestamps(Object? value) {
    if (value is Map) {
      return TripTimestamps(
        createdAt: _mapDate(value['createdAt']),
        requestedAt: _mapDate(value['requestedAt']),
        acceptedAt: _mapDate(value['acceptedAt']),
        arrivedAt: _mapDate(value['arrivedAt']),
        startedAt: _mapDate(value['startedAt']),
        completedAt: _mapDate(value['completedAt']),
        cancelledAt: _mapDate(value['cancelledAt']),
        updatedAt: _mapDate(value['updatedAt']),
      );
    }
    return const TripTimestamps();
  }

  Map<String, dynamic> _participantsToJson(TripParticipants participants) {
    return {
      'clientId': participants.clientId,
      if (participants.driverId != null) 'driverId': participants.driverId,
      if (participants.vehicleId != null) 'vehicleId': participants.vehicleId,
    };
  }

  Map<String, dynamic> _pricingSnapshotToJson(
    TripPricingSnapshot snapshot,
  ) {
    return {
      'baseCents': snapshot.baseCents,
      'perKmCents': snapshot.perKmCents,
      'perMinCents': snapshot.perMinCents,
      'perWaitMinCents': snapshot.perWaitMinCents,
      'multipliers': snapshot.multipliers,
      if (snapshot.estimatedTotalCents != null)
        'estimatedTotalCents': snapshot.estimatedTotalCents,
    };
  }

  Map<String, dynamic> _timestampsToJson(TripTimestamps timestamps) {
    return {
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
      if (timestamps.requestedAt != null)
        'requestedAt': Timestamp.fromDate(timestamps.requestedAt!),
      if (timestamps.acceptedAt != null)
        'acceptedAt': Timestamp.fromDate(timestamps.acceptedAt!),
      if (timestamps.arrivedAt != null)
        'arrivedAt': Timestamp.fromDate(timestamps.arrivedAt!),
      if (timestamps.startedAt != null)
        'startedAt': Timestamp.fromDate(timestamps.startedAt!),
      if (timestamps.completedAt != null)
        'completedAt': Timestamp.fromDate(timestamps.completedAt!),
      if (timestamps.cancelledAt != null)
        'cancelledAt': Timestamp.fromDate(timestamps.cancelledAt!),
    };
  }

  Map<String, double> _mapMultipliers(Object? value) {
    if (value is Map) {
      return value.map((key, rawValue) {
        final parsed = rawValue is num ? rawValue.toDouble() : 1.0;
        return MapEntry(key.toString(), parsed);
      });
    }
    return {};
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
