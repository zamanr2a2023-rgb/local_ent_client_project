import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/trip.dart';
import '../../domain/entities/trip_extension_request.dart';
import '../../domain/entities/trip_extension_status.dart';
import '../../domain/entities/trip_location.dart';
import '../../domain/entities/trip_metering_snapshot.dart';
import '../../domain/entities/trip_participants.dart';
import '../../domain/entities/trip_pricing_snapshot.dart';
import '../../domain/entities/trip_state.dart';
import '../../domain/entities/trip_timestamps.dart';
import '../../domain/entities/trip_transport_type.dart';
import '../../domain/entities/trip_cancellation_info.dart';
import '../../domain/entities/trip_cancellation_actor.dart';
import '../../domain/entities/trip_cancellation_type.dart';
import '../../domain/entities/trip_receipt.dart';
import '../../domain/entities/trip_discount_breakdown.dart';
import '../../domain/entities/trip_surcharge_request.dart';
import '../../domain/entities/trip_surcharge_status.dart';

class TripFirestoreMapper {
  const TripFirestoreMapper();

  Trip fromJson(Map<String, dynamic> json, {required String id}) {
    final cancellationInfo = _mapCancellationInfo(json);
    final state = _mapState(
      json['status'] ?? json['state'],
      cancellationInfo: cancellationInfo,
    );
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
      extensionRequest: _mapExtensionRequest(json),
      cancellationInfo: cancellationInfo,
      surchargeRequest: _mapSurchargeRequest(json['manualSurcharge']),
      receipt: _mapReceipt(json['receipt']),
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
      if (trip.participants.vehicleId != null)
        'vehicleId': trip.participants.vehicleId,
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
        lateCancellationFeeCents:
            value['lateCancellationFeeCents'] as int? ?? 0,
        noShowFeeCents: value['noShowFeeCents'] as int? ?? 0,
        appliedMultiplierId: value['appliedMultiplierId'] as String?,
        appliedMultiplier:
            (value['appliedMultiplier'] as num?)?.toDouble() ?? 1,
        pricingScheduleId: value['pricingScheduleId'] as String?,
        specialDayId: value['specialDayId'] as String?,
        multipliers: _mapMultipliers(value['multipliers']),
        estimatedTotalCents: value['estimatedTotalCents'] as int?,
      );
    }
    return const TripPricingSnapshot(
      baseCents: 0,
      perKmCents: 0,
      perMinCents: 0,
      perWaitMinCents: 0,
      lateCancellationFeeCents: 0,
      noShowFeeCents: 0,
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
        createdAt: _mapDate(value['createdAt'] ?? json['createdAt']),
        requestedAt: _mapDate(value['requestedAt'] ?? json['requestedAt']),
        acceptedAt: _mapDate(value['acceptedAt'] ?? json['acceptedAt']),
        arrivedAt: _mapDate(value['arrivedAt'] ?? json['arrivedAt']),
        startedAt: _mapDate(value['startedAt'] ?? json['startedAt']),
        arrivedDestinationAt: _mapDate(
          value['arrivedDestinationAt'] ?? json['arrivedDestinationAt'],
        ),
        extensionWindowAt: _mapDate(
          value['extensionWindowAt'] ?? json['extensionWindowAt'],
        ),
        completedAt: _mapDate(value['completedAt'] ?? json['completedAt']),
        cancelledAt: _mapDate(value['cancelledAt'] ?? json['cancelledAt']),
        updatedAt: _mapDate(value['updatedAt'] ?? json['updatedAt']),
      );
    }
    return TripTimestamps(
      createdAt: _mapDate(json['createdAt']),
      arrivedDestinationAt: _mapDate(json['arrivedDestinationAt']),
      extensionWindowAt: _mapDate(json['extensionWindowAt']),
      updatedAt: _mapDate(json['updatedAt']),
    );
  }

  TripExtensionRequest _mapExtensionRequest(Map<String, dynamic> json) {
    return TripExtensionRequest(
      status: _mapExtensionStatus(json['extensionRequestStatus']),
      requestedAt: _mapDate(json['extensionRequestedAt']),
      respondedAt: _mapDate(json['extensionRespondedAt']),
    );
  }

  TripCancellationInfo? _mapCancellationInfo(Map<String, dynamic> json) {
    final raw = json['cancellation'];
    if (raw is Map) {
      return TripCancellationInfo(
        actor: _mapCancellationActor(raw['actor']),
        type: _mapCancellationType(raw['type']),
        feeCents: raw['feeCents'] as int? ?? 0,
        reason: raw['reason'] as String?,
      );
    }
    if (json['cancellationReason'] != null) {
      return TripCancellationInfo(
        actor: TripCancellationActor.client,
        type: TripCancellationType.postArrival,
        feeCents: json['cancellationFeeCents'] as int? ?? 0,
        reason: json['cancellationReason'] as String?,
      );
    }
    return null;
  }

  Map<String, dynamic> _pricingSnapshotToJson(TripPricingSnapshot snapshot) {
    return {
      'baseCents': snapshot.baseCents,
      'perKmCents': snapshot.perKmCents,
      'perMinCents': snapshot.perMinCents,
      'perWaitMinCents': snapshot.perWaitMinCents,
      'lateCancellationFeeCents': snapshot.lateCancellationFeeCents,
      'noShowFeeCents': snapshot.noShowFeeCents,
      if (snapshot.appliedMultiplierId != null)
        'appliedMultiplierId': snapshot.appliedMultiplierId,
      'appliedMultiplier': snapshot.appliedMultiplier,
      if (snapshot.pricingScheduleId != null)
        'pricingScheduleId': snapshot.pricingScheduleId,
      if (snapshot.specialDayId != null)
        'specialDayId': snapshot.specialDayId,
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

  TripReceipt? _mapReceipt(Object? value) {
    if (value is! Map) {
      return null;
    }
    final baseCents = value['baseCents'] as int? ?? 0;
    final distanceCents = value['distanceCents'] as int? ?? 0;
    final timeCents = value['timeCents'] as int? ?? 0;
    final waitCents = value['waitCents'] as int? ?? 0;
    final penaltiesCents = value['penaltiesCents'] as int? ?? 0;
    final surchargeCents = value['surchargeCents'] as int? ?? 0;
    final subtotalCents = value['subtotalCents'] as int? ?? 0;
    final discountCents = value['discountCents'] as int? ?? 0;
    final multiplierValue = (value['multiplierValue'] as num?)?.toDouble() ?? 1;
    final multiplierChargeCents = value['multiplierChargeCents'] as int? ?? 0;
    final totalCents = value['totalCents'] as int? ?? 0;
    final totalDistanceKm = (value['totalDistanceKm'] as num?)?.toDouble() ?? 0;
    final totalMinutes = value['totalMinutes'] as int? ?? 0;
    final totalWaitMinutes = value['totalWaitMinutes'] as int? ?? 0;
    final hasMeteringData = value['hasMeteringData'] as bool? ?? false;
    final discountBreakdown = _mapDiscountBreakdown(value['discountBreakdown']);
    return TripReceipt(
      baseCents: baseCents,
      distanceChargeCents: distanceCents,
      timeChargeCents: timeCents,
      waitChargeCents: waitCents,
      penaltiesCents: penaltiesCents,
      surchargeCents: surchargeCents,
      subtotalCents: subtotalCents,
      discountCents: discountCents,
      multiplier: multiplierValue,
      multiplierChargeCents: multiplierChargeCents,
      totalCents: totalCents,
      totalDistanceKm: totalDistanceKm,
      totalMinutes: totalMinutes,
      totalWaitMinutes: totalWaitMinutes,
      hasMeteringData: hasMeteringData,
      discountBreakdown: discountBreakdown,
    );
  }

  TripSurchargeRequest _mapSurchargeRequest(Object? value) {
    if (value is! Map) {
      return const TripSurchargeRequest.none();
    }
    return TripSurchargeRequest(
      status: _mapSurchargeStatus(value['status']),
      amountCents: value['amountCents'] as int? ?? 0,
      reason: value['reason'] as String?,
      requestedAt: _mapDate(value['requestedAt']),
      respondedAt: _mapDate(value['respondedAt']),
      requestedBy: value['requestedBy'] as String?,
      respondedBy: value['respondedBy'] as String?,
    );
  }

  TripSurchargeStatus _mapSurchargeStatus(Object? value) {
    final raw = value?.toString().toLowerCase();
    switch (raw) {
      case 'requested':
        return TripSurchargeStatus.requested;
      case 'approved':
        return TripSurchargeStatus.approved;
      case 'rejected':
        return TripSurchargeStatus.rejected;
      default:
        return TripSurchargeStatus.none;
    }
  }

  TripDiscountBreakdown? _mapDiscountBreakdown(Object? value) {
    if (value is! Map) {
      return null;
    }
    return TripDiscountBreakdown(
      discountPercentGlobal:
          (value['discountPercentGlobal'] as num?)?.toDouble(),
      discountPercentByTime:
          (value['discountPercentByTime'] as num?)?.toDouble(),
      discountPercentByDistance:
          (value['discountPercentByDistance'] as num?)?.toDouble(),
      discountFixedCents: value['discountFixedCents'] as int?,
      discountGlobalCents: value['discountGlobalCents'] as int? ?? 0,
      discountTimeCents: value['discountTimeCents'] as int? ?? 0,
      discountDistanceCents: value['discountDistanceCents'] as int? ?? 0,
      discountFixedCentsApplied:
          value['discountFixedCentsApplied'] as int? ?? 0,
      discountTotalCents: value['discountTotalCents'] as int? ?? 0,
    );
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

  TripState _mapState(
    Object? value, {
    TripCancellationInfo? cancellationInfo,
  }) {
    final raw = value?.toString();
    switch (raw?.toLowerCase()) {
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
      case 'cancelled_by_client':
        return TripState.cancelledByClient;
      case 'cancelled_by_driver':
        return TripState.cancelledByDriver;
      case 'no_show':
        return TripState.noShow;
      case 'cancelled':
        if (cancellationInfo?.type == TripCancellationType.noShow) {
          return TripState.noShow;
        }
        if (cancellationInfo?.actor == TripCancellationActor.driver) {
          return TripState.cancelledByDriver;
        }
        return TripState.cancelledByClient;
      default:
        return TripState.requested;
    }
  }

  TripExtensionStatus _mapExtensionStatus(Object? value) {
    final raw = value?.toString().toLowerCase();
    switch (raw) {
      case 'requested':
        return TripExtensionStatus.requested;
      case 'accepted':
        return TripExtensionStatus.accepted;
      case 'declined':
        return TripExtensionStatus.declined;
      default:
        return TripExtensionStatus.none;
    }
  }

  TripCancellationActor _mapCancellationActor(Object? value) {
    final raw = value?.toString().toLowerCase();
    switch (raw) {
      case 'driver':
        return TripCancellationActor.driver;
      case 'system':
        return TripCancellationActor.system;
      case 'client':
      default:
        return TripCancellationActor.client;
    }
  }

  TripCancellationType _mapCancellationType(Object? value) {
    final raw = value?.toString().toLowerCase();
    switch (raw) {
      case 'post_arrival':
      case 'postarrival':
        return TripCancellationType.postArrival;
      case 'no_show':
      case 'noshow':
        return TripCancellationType.noShow;
      case 'driver':
        return TripCancellationType.driver;
      case 'pre_arrival':
      case 'prearrival':
      default:
        return TripCancellationType.preArrival;
    }
  }

  String cancellationActorToValue(TripCancellationActor actor) {
    switch (actor) {
      case TripCancellationActor.client:
        return 'CLIENT';
      case TripCancellationActor.driver:
        return 'DRIVER';
      case TripCancellationActor.system:
        return 'SYSTEM';
    }
  }

  String cancellationTypeToValue(TripCancellationType type) {
    switch (type) {
      case TripCancellationType.preArrival:
        return 'PRE_ARRIVAL';
      case TripCancellationType.postArrival:
        return 'POST_ARRIVAL';
      case TripCancellationType.noShow:
        return 'NO_SHOW';
      case TripCancellationType.driver:
        return 'DRIVER';
    }
  }

  String extensionStatusToValue(TripExtensionStatus status) {
    switch (status) {
      case TripExtensionStatus.none:
        return 'NONE';
      case TripExtensionStatus.requested:
        return 'REQUESTED';
      case TripExtensionStatus.accepted:
        return 'ACCEPTED';
      case TripExtensionStatus.declined:
        return 'DECLINED';
    }
  }

  String stateToValue(TripState state) {
    switch (state) {
      case TripState.requested:
        return 'REQUESTED';
      case TripState.driverAssignedWaitingAcceptance:
        return 'DRIVER_ASSIGNED_WAITING_ACCEPTANCE';
      case TripState.driverAccepted:
        return 'DRIVER_ACCEPTED';
      case TripState.driverDeclined:
        return 'DRIVER_DECLINED';
      case TripState.noDriversAvailable:
        return 'NO_DRIVERS_AVAILABLE';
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
      case TripState.cancelledByClient:
        return 'CANCELLED_BY_CLIENT';
      case TripState.cancelledByDriver:
        return 'CANCELLED_BY_DRIVER';
      case TripState.noShow:
        return 'NO_SHOW';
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
