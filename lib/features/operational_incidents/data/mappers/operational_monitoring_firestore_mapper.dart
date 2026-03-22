import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/operational_allowed_area.dart';
import '../../domain/entities/operational_approval_draft.dart';
import '../../domain/entities/operational_coordinate.dart';
import '../../domain/entities/operational_distance_evidence.dart';
import '../../domain/entities/operational_incident.dart';
import '../../domain/entities/operational_incident_event.dart';
import '../../domain/entities/operational_incident_review_request.dart';
import '../../domain/entities/operational_location_sample.dart';
import '../../domain/entities/operational_monitoring_enums.dart';
import '../../domain/entities/operational_movement_approval.dart';
import '../../domain/entities/operational_reposition_candidate.dart';

class OperationalMonitoringFirestoreMapper {
  const OperationalMonitoringFirestoreMapper();

  OperationalIncident fromIncidentJson(Map<String, dynamic> json, String id) {
    return OperationalIncident(
      id: id,
      operationalWindowId: json['operationalWindowId'] as String,
      operationalWindowType: _windowTypeFromJson(json['operationalWindowType']),
      driverId: json['driverId'] as String,
      driverName: json['driverName'] as String?,
      vehicleId: json['vehicleId'] as String?,
      vehiclePlate: json['vehiclePlate'] as String?,
      tripId: json['tripId'] as String?,
      incidentType: _incidentTypeFromJson(json['incidentType']),
      subreason: json['subreason'] as String?,
      status: _incidentStatusFromJson(json['status']),
      startedAt: _readTimestamp(json['startedAt'])!,
      resolvedAt: _readTimestamp(json['resolvedAt']),
      resolutionSource: json['resolutionSource'] as String?,
      resolutionReason: json['resolutionReason'] as String?,
      currentState: _operationalStateFromJson(json['currentState']),
      originCoordinates: _locationSampleFromJson(json['originCoordinates'])!,
      latestCoordinates: _locationSampleFromJson(json['latestCoordinates'])!,
      expectedPolyline: json['expectedPolyline'] as String?,
      actualPathSamples: _samplesFromJson(json['actualPathSamples']),
      tripEvidence: _distanceEvidenceFromJson(
        expectedKm: json['expectedTripDistanceKm'],
        actualKm: json['actualTripDistanceKm'],
        varianceKm: json['tripDistanceVarianceKm'],
        variancePct: json['tripDistanceVariancePct'],
      ),
      postDropoffEvidence: _distanceEvidenceFromJson(
        expectedKm: json['expectedPostDropoffDistanceKm'],
        actualKm: json['actualPostDropoffDistanceKm'],
        varianceKm: json['postDropoffVarianceKm'],
        variancePct: json['postDropoffVariancePct'],
      ),
      noTripEvidence: _distanceEvidenceFromJson(
        expectedKm: json['expectedNoTripDistanceKm'],
        actualKm: json['actualNoTripDistanceKm'],
        varianceKm: json['noTripVarianceKm'],
        variancePct: json['noTripVariancePct'],
      ),
      totalEvidence: _distanceEvidenceFromJson(
        expectedKm: json['totalExpectedDistanceKm'],
        actualKm: json['totalActualDistanceKm'],
        varianceKm: json['totalVarianceKm'],
        variancePct: json['totalVariancePct'],
      ),
      tripStartedAt: _readTimestamp(json['tripStartedAt']),
      dropoffAt: _readTimestamp(json['dropoffAt']),
      postDropoffWindowStartedAt: _readTimestamp(
        json['postDropoffWindowStartedAt'],
      ),
      baseArrivedAt: _readTimestamp(json['baseArrivedAt']),
      nextAssignmentAt: _readTimestamp(json['nextAssignmentAt']),
      offDutyAt: _readTimestamp(json['offDutyAt']),
      reviewNote: json['reviewNote'] as String?,
      updatedAt: _readTimestamp(json['updatedAt']),
    );
  }

  OperationalIncidentEvent fromIncidentEventJson(
    Map<String, dynamic> json,
    String id,
  ) {
    return OperationalIncidentEvent(
      id: id,
      action: json['action'] as String,
      actorId: json['actorId'] as String,
      actorRole: json['actorRole'] as String,
      createdAt: _readTimestamp(json['createdAt'])!,
      note: json['note'] as String?,
      metadata: _mapFromJson(json['metadata']),
    );
  }

  OperationalMovementApproval fromApprovalJson(
    Map<String, dynamic> json,
    String id,
  ) {
    return OperationalMovementApproval(
      id: id,
      operationalWindowId: json['operationalWindowId'] as String,
      operationalWindowType: _windowTypeFromJson(json['operationalWindowType']),
      driverId: json['driverId'] as String,
      driverName: json['driverName'] as String?,
      vehicleId: json['vehicleId'] as String?,
      vehiclePlate: json['vehiclePlate'] as String?,
      tripId: json['tripId'] as String?,
      reason: json['reason'] as String,
      expiresAt: _readTimestamp(json['expiresAt'])!,
      destination: _coordinateFromJson(json['destination']),
      allowedArea: _allowedAreaFromJson(json['allowedArea']),
      approvedBy: json['approvedBy'] as String,
      approvedByRole: json['approvedByRole'] as String,
      status: _approvalStatusFromJson(json['status']),
      incidentId: json['incidentId'] as String?,
      createdAt: _readTimestamp(json['createdAt']),
    );
  }

  OperationalRepositionCandidate fromStateJson(
    Map<String, dynamic> json,
    String id,
  ) {
    return OperationalRepositionCandidate(
      driverId: id,
      driverName: json['driverName'] as String?,
      vehicleId: json['vehicleId'] as String?,
      vehiclePlate: json['vehiclePlate'] as String?,
      tripId: json['tripId'] as String?,
      linkedTripId: json['linkedTripId'] as String?,
      operationalWindowId: json['operationalWindowId'] as String,
      operationalWindowType: _windowTypeFromJson(json['operationalWindowType']),
      currentState: _operationalStateFromJson(json['currentState']),
      latestLocation: _locationSampleFromJson(json['latestLocation']),
      lastProcessedRtdbTimestamp: _readTimestamp(
        json['lastProcessedRtdbTimestamp'],
      ),
    );
  }

  Map<String, dynamic> toReviewPayload(
    OperationalIncidentReviewRequest request,
  ) {
    final payload = <String, dynamic>{
      'incidentId': request.incidentId,
      'action': _reviewActionToJson(request.action),
    };
    final note = request.note?.trim();
    if (note != null && note.isNotEmpty) {
      payload['note'] = note;
    }
    final approvalDraft = request.approvalDraft;
    if (approvalDraft != null) {
      payload.addAll(_approvalPayloadFromDraft(approvalDraft));
    }
    return payload;
  }

  Map<String, dynamic> toApprovalPayload(OperationalApprovalDraft draft) {
    return <String, dynamic>{
      'driverId': draft.driverId,
      ..._approvalPayloadFromDraft(draft),
    };
  }

  Map<String, dynamic> _approvalPayloadFromDraft(
    OperationalApprovalDraft draft,
  ) {
    final payload = <String, dynamic>{
      'reason': draft.reason.trim(),
      'expiresAt': draft.expiresAt.toUtc().toIso8601String(),
    };
    if (draft.allowedAreaCenter != null &&
        draft.allowedAreaRadiusMeters != null &&
        draft.allowedAreaRadiusMeters! > 0) {
      payload['allowedArea'] = <String, dynamic>{
        'label': 'Área aprovada',
        'center': <String, dynamic>{
          'latitude': draft.allowedAreaCenter!.latitude,
          'longitude': draft.allowedAreaCenter!.longitude,
        },
        'radiusMeters': draft.allowedAreaRadiusMeters,
      };
    }
    return payload;
  }

  OperationalDistanceEvidence _distanceEvidenceFromJson({
    required Object? expectedKm,
    required Object? actualKm,
    required Object? varianceKm,
    required Object? variancePct,
  }) {
    return OperationalDistanceEvidence(
      expectedKm: _readDouble(expectedKm),
      actualKm: _readDouble(actualKm),
      varianceKm: _readDouble(varianceKm),
      variancePct: _readDouble(variancePct),
    );
  }

  OperationalLocationSample? _locationSampleFromJson(Object? value) {
    final map = _mapFromJson(value);
    if (map == null) {
      return null;
    }
    final latitude = _readDouble(map['latitude']);
    final longitude = _readDouble(map['longitude']);
    final recordedAt = _readTimestamp(map['recordedAt']);
    if (latitude == null || longitude == null || recordedAt == null) {
      return null;
    }
    return OperationalLocationSample(
      latitude: latitude,
      longitude: longitude,
      recordedAt: recordedAt,
      heading: _readDouble(map['heading']),
      speed: _readDouble(map['speed']),
    );
  }

  OperationalCoordinate? _coordinateFromJson(Object? value) {
    final map = _mapFromJson(value);
    if (map == null) {
      return null;
    }
    final latitude = _readDouble(map['latitude']);
    final longitude = _readDouble(map['longitude']);
    if (latitude == null || longitude == null) {
      return null;
    }
    return OperationalCoordinate(latitude: latitude, longitude: longitude);
  }

  OperationalAllowedArea? _allowedAreaFromJson(Object? value) {
    final map = _mapFromJson(value);
    if (map == null) {
      return null;
    }
    final center = _coordinateFromJson(map['center']);
    final radiusMeters = _readDouble(map['radiusMeters']);
    if (center == null || radiusMeters == null) {
      return null;
    }
    return OperationalAllowedArea(
      label: map['label'] as String?,
      center: center,
      radiusMeters: radiusMeters,
    );
  }

  List<OperationalLocationSample> _samplesFromJson(Object? value) {
    if (value is! List) {
      return const <OperationalLocationSample>[];
    }
    return value
        .whereType<Map>()
        .map(
          (sample) => _locationSampleFromJson(
            Map<String, dynamic>.from(sample),
          ),
        )
        .whereType<OperationalLocationSample>()
        .toList(growable: false);
  }

  Map<String, dynamic>? _mapFromJson(Object? value) {
    if (value is Map) {
      return Map<String, dynamic>.from(value);
    }
    return null;
  }

  DateTime? _readTimestamp(Object? value) {
    if (value is Timestamp) {
      return value.toDate();
    }
    if (value is DateTime) {
      return value;
    }
    return null;
  }

  double? _readDouble(Object? value) {
    if (value is num) {
      return value.toDouble();
    }
    return null;
  }

  OperationalWindowType _windowTypeFromJson(Object? value) {
    switch (value) {
      case 'active_trip':
        return OperationalWindowType.activeTrip;
      case 'post_dropoff':
        return OperationalWindowType.postDropoff;
      case 'no_trip_operational':
        return OperationalWindowType.noTripOperational;
      default:
        throw StateError('operationalWindowType inválido: $value');
    }
  }

  OperationalState _operationalStateFromJson(Object? value) {
    switch (value) {
      case 'on_active_trip':
        return OperationalState.onActiveTrip;
      case 'post_dropoff_waiting':
        return OperationalState.postDropoffWaiting;
      case 'returning_to_base':
        return OperationalState.returningToBase;
      case 'at_base':
        return OperationalState.atBase;
      case 'approved_reposition':
        return OperationalState.approvedReposition;
      case 'operational_idle':
        return OperationalState.operationalIdle;
      case 'off_duty':
        return OperationalState.offDuty;
      default:
        throw StateError('currentState inválido: $value');
    }
  }

  OperationalIncidentType _incidentTypeFromJson(Object? value) {
    switch (value) {
      case 'active_trip_route_deviation':
        return OperationalIncidentType.activeTripRouteDeviation;
      case 'post_dropoff_unauthorized_movement':
        return OperationalIncidentType.postDropoffUnauthorizedMovement;
      default:
        throw StateError('incidentType inválido: $value');
    }
  }

  OperationalIncidentStatus _incidentStatusFromJson(Object? value) {
    switch (value) {
      case 'open':
        return OperationalIncidentStatus.open;
      case 'acknowledged':
        return OperationalIncidentStatus.acknowledged;
      case 'approved':
        return OperationalIncidentStatus.approved;
      case 'dismissed':
        return OperationalIncidentStatus.dismissed;
      case 'confirmed':
        return OperationalIncidentStatus.confirmed;
      default:
        throw StateError('status inválido: $value');
    }
  }

  OperationalApprovalStatus _approvalStatusFromJson(Object? value) {
    switch (value) {
      case 'active':
        return OperationalApprovalStatus.active;
      case 'expired':
        return OperationalApprovalStatus.expired;
      case 'completed':
        return OperationalApprovalStatus.completed;
      case 'revoked':
        return OperationalApprovalStatus.revoked;
      default:
        throw StateError('approval status inválido: $value');
    }
  }

  String _reviewActionToJson(OperationalIncidentReviewAction value) {
    switch (value) {
      case OperationalIncidentReviewAction.acknowledge:
        return 'acknowledge';
      case OperationalIncidentReviewAction.dismiss:
        return 'dismiss';
      case OperationalIncidentReviewAction.confirm:
        return 'confirm';
      case OperationalIncidentReviewAction.approveException:
        return 'approve_exception';
    }
  }
}
