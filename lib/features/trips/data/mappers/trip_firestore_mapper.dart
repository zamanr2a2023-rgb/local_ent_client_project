import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/trip.dart';
import '../../domain/entities/trip_location.dart';
import '../../domain/entities/trip_metering_snapshot.dart';
import '../../domain/entities/trip_participants.dart';
import '../../domain/entities/trip_pricing_snapshot.dart';
import '../../domain/entities/trip_state.dart';
import '../../domain/entities/trip_timestamps.dart';
import '../../domain/entities/trip_transport_type.dart';

class TripFirestoreMapper {
  const TripFirestoreMapper();

  Trip fromJson(Map<String, dynamic> json, {required String id}) {
    final state = _mapState(json['status'] ?? json['state']);
    return Trip(
      id: id,
      state: state,
      participants: _mapParticipants(json),
      pickup: _mapLocation(json['pickup']),
      destination: _mapLocation(json['destination']),
      transportType: _mapTransportType(json['transportType']),
      pricingSnapshot: _mapPricingSnapshot(json['pricingSnapshot']),
      meteringSnapshot: _mapMeteringSnapshot(json['meteringSnapshot']),
      timestamps: _mapTimestamps(json),
    );
  }

  Map<String, dynamic> toCreateJson(Trip trip) {
    return {
      'clientId': trip.participants.clientId,
      'pickup': _locationToJson(trip.pickup),
      'destination': _locationToJson(trip.destination),
      'transportType': _transportTypeToJson(trip.transportType),
      'status': stateToValue(trip.state),
      'pricingSnapshot': _pricingSnapshotToJson(trip.pricingSnapshot),
      if (trip.meteringSnapshot != null)
        'meteringSnapshot': toMeteringSnapshotJson(trip.meteringSnapshot!),
      'assignedDriverId': trip.participants.driverId,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }

  TripParticipants _mapParticipants(Map<String, dynamic> json) {
    final rawPhone = json['driverPhone'] ?? json['driverPhoneNumber'];
    return TripParticipants(
      clientId: json['clientId'] as String? ?? '',
      driverId: json['assignedDriverId'] as String?,
      vehicleId: json['vehicleId'] as String?,
      driverPhone: rawPhone?.toString(),
    );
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

  TripMeteringSnapshot? _mapMeteringSnapshot(Object? value) {
    if (value is Map) {
      return TripMeteringSnapshot(
        totalMinutes: value['totalMinutes'] as int? ?? 0,
        totalWaitMinutes: value['totalWaitMinutes'] as int? ?? 0,
        totalDistanceKm: (value['totalDistanceKm'] as num?)?.toDouble() ?? 0,
        estimatedCostCents: value['estimatedCostCents'] as int? ?? 0,
        activeMultiplierId: value['activeMultiplierId'] as String?,
        lastUpdatedAt: _mapDate(value['lastUpdatedAt']),
      );
    }
    return null;
  }

  TripTimestamps _mapTimestamps(Map<String, dynamic> json) {
    final value = json['timestamps'];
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
    return TripTimestamps(
      createdAt: _mapDate(json['createdAt']),
      updatedAt: _mapDate(json['updatedAt']),
    );
  }

  Map<String, dynamic> _pricingSnapshotToJson(TripPricingSnapshot snapshot) {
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

  Map<String, dynamic> toMeteringSnapshotJson(
    TripMeteringSnapshot snapshot,
  ) {
    return {
      'totalMinutes': snapshot.totalMinutes,
      'totalWaitMinutes': snapshot.totalWaitMinutes,
      'totalDistanceKm': snapshot.totalDistanceKm,
      'estimatedCostCents': snapshot.estimatedCostCents,
      if (snapshot.activeMultiplierId != null)
        'activeMultiplierId': snapshot.activeMultiplierId,
      if (snapshot.lastUpdatedAt != null)
        'lastUpdatedAt': Timestamp.fromDate(snapshot.lastUpdatedAt!),
    };
  }

  TripLocation _mapLocation(Object? value) {
    if (value is Map) {
      return TripLocation(
        latitude: (value['latitude'] as num?)?.toDouble() ?? 0,
        longitude: (value['longitude'] as num?)?.toDouble() ?? 0,
        address: value['address'] as String? ?? '',
      );
    }
    return const TripLocation(latitude: 0, longitude: 0, address: '');
  }

  Map<String, dynamic> _locationToJson(TripLocation location) {
    return {
      'latitude': location.latitude,
      'longitude': location.longitude,
      'address': location.address,
    };
  }

  TripTransportType _mapTransportType(Object? value) {
    if (value is Map) {
      return TripTransportType(
        id: value['id'] as String? ?? '',
        name: value['name'] as String? ?? '',
      );
    }
    return const TripTransportType(id: '', name: '');
  }

  Map<String, dynamic> _transportTypeToJson(TripTransportType transportType) {
    return {'id': transportType.id, 'name': transportType.name};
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
    switch (raw?.toLowerCase()) {
      case 'requested':
        return TripState.requested;
      case 'driver_assigned':
      case 'accepted':
        return TripState.driverAssigned;
      case 'driver_accepted':
        return TripState.driverAccepted;
      case 'driver_en_route':
        return TripState.driverEnRoute;
      case 'driver_declined':
        return TripState.driverDeclined;
      case 'driver_arrived':
        return TripState.driverArrived;
      case 'arrived':
      case 'inprogress':
      case 'in_progress':
        return TripState.inTrip;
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
      case 'cancelled':
      case 'unfulfilled':
        return TripState.completed;
      default:
        return TripState.requested;
    }
  }

  String stateToValue(TripState state) {
    switch (state) {
      case TripState.requested:
        return 'REQUESTED';
      case TripState.driverAssigned:
        return 'DRIVER_ASSIGNED';
      case TripState.driverAccepted:
        return 'DRIVER_ACCEPTED';
      case TripState.driverDeclined:
        return 'DRIVER_DECLINED';
      case TripState.driverEnRoute:
        return 'DRIVER_EN_ROUTE';
      case TripState.driverArrived:
        return 'DRIVER_ARRIVED';
      case TripState.inTrip:
        return 'IN_TRIP';
      case TripState.arrivedDestination:
        return 'ARRIVED_DESTINATION';
      case TripState.extensionWindow:
        return 'EXTENSION_WINDOW';
      case TripState.completed:
        return 'COMPLETED';
      case TripState.chargeApplied:
        return 'CHARGE_APPLIED';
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
