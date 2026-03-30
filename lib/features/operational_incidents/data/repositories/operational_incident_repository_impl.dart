import 'dart:developer' as developer;

import '../../../../core/data/firebase/firestore_service.dart';
import '../../../../core/data/firebase/functions_service.dart';
import '../../domain/entities/operational_approval_draft.dart';
import '../../domain/entities/operational_incident.dart';
import '../../domain/entities/operational_incident_event.dart';
import '../../domain/entities/operational_incident_review_request.dart';
import '../../domain/entities/operational_monitoring_enums.dart';
import '../../domain/entities/operational_movement_approval.dart';
import '../../domain/entities/operational_reposition_candidate.dart';
import '../../domain/repositories/operational_incident_repository.dart';
import '../mappers/operational_monitoring_firestore_mapper.dart';

class OperationalIncidentRepositoryImpl
    implements OperationalIncidentRepository {
  OperationalIncidentRepositoryImpl(
    this._firestoreService,
    this._functionsService,
    this._mapper,
  );

  final FirestoreService _firestoreService;
  final FunctionsService _functionsService;
  final OperationalMonitoringFirestoreMapper _mapper;

  @override
  Stream<List<OperationalIncident>> watchIncidents() {
    developer.log(
      'A subscrever incidentes operacionais.',
      name: 'OperationalIncidentRepositoryImpl',
    );
    return _firestoreService.streamCollection(
      path: 'operationalIncidents',
      queryBuilder: (collection) =>
          collection.orderBy('startedAt', descending: true).limit(200),
      fromFirestore: _mapper.fromIncidentJson,
    );
  }

  @override
  Stream<OperationalIncident?> watchIncident(String incidentId) {
    developer.log(
      'A subscrever incidente operacional $incidentId.',
      name: 'OperationalIncidentRepositoryImpl',
    );
    return _firestoreService.streamDocument(
      path: 'operationalIncidents/$incidentId',
      fromFirestore: (json) => _mapper.fromIncidentJson(json, incidentId),
    );
  }

  @override
  Stream<List<OperationalIncidentEvent>> watchIncidentEvents(
    String incidentId,
  ) {
    developer.log(
      'A subscrever eventos do incidente operacional $incidentId.',
      name: 'OperationalIncidentRepositoryImpl',
    );
    return _firestoreService.streamCollection(
      path: 'operationalIncidents/$incidentId/events',
      queryBuilder: (collection) =>
          collection.orderBy('createdAt', descending: true).limit(100),
      fromFirestore: _mapper.fromIncidentEventJson,
    );
  }

  @override
  Stream<OperationalMovementApproval?> watchIncidentApproval(
    String incidentId,
  ) {
    developer.log(
      'A subscrever aprovação ligada ao incidente $incidentId.',
      name: 'OperationalIncidentRepositoryImpl',
    );
    return _firestoreService
        .streamCollection(
          path: 'operationalMovementApprovals',
          queryBuilder: (collection) =>
              collection.where('incidentId', isEqualTo: incidentId).limit(5),
          fromFirestore: _mapper.fromApprovalJson,
        )
        .map((approvals) {
          if (approvals.isEmpty) {
            return null;
          }
          approvals.sort((first, second) {
            final firstDate =
                first.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
            final secondDate =
                second.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
            return secondDate.compareTo(firstDate);
          });
          return approvals.first;
        });
  }

  @override
  Stream<List<OperationalRepositionCandidate>> watchEligibleCandidates() {
    developer.log(
      'A subscrever candidatos elegíveis para reposicionamento.',
      name: 'OperationalIncidentRepositoryImpl',
    );
    return _firestoreService
        .streamCollection(
          path: 'driverOperationalStates',
          queryBuilder: (collection) => collection.where(
            'operationalWindowType',
            whereIn: const <String>['post_dropoff', 'no_trip_operational'],
          ),
          fromFirestore: _mapper.fromStateJson,
        )
        .map((candidates) {
          final filtered = candidates
              .where(
                (candidate) =>
                    candidate.currentState != OperationalState.offDuty,
              )
              .toList();
          filtered.sort((first, second) {
            final firstDate =
                first.lastProcessedRtdbTimestamp ??
                DateTime.fromMillisecondsSinceEpoch(0);
            final secondDate =
                second.lastProcessedRtdbTimestamp ??
                DateTime.fromMillisecondsSinceEpoch(0);
            return secondDate.compareTo(firstDate);
          });
          return filtered;
        });
  }

  @override
  Future<void> reviewIncident(OperationalIncidentReviewRequest request) async {
    developer.log(
      'A enviar revisão do incidente ${request.incidentId}.',
      name: 'OperationalIncidentRepositoryImpl',
    );
    await _functionsService.call<void>(
      name: 'reviewOperationalIncident',
      parameters: _mapper.toReviewPayload(request),
    );
  }

  @override
  Future<void> approveReposition(OperationalApprovalDraft draft) async {
    developer.log(
      'A aprovar reposicionamento operacional para ${draft.driverId}.',
      name: 'OperationalIncidentRepositoryImpl',
    );
    await _functionsService.call<void>(
      name: 'approveOperationalReposition',
      parameters: _mapper.toApprovalPayload(draft),
    );
  }
}
