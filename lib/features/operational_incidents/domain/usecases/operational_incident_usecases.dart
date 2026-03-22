import '../entities/operational_approval_draft.dart';
import '../entities/operational_incident.dart';
import '../entities/operational_incident_event.dart';
import '../entities/operational_incident_review_request.dart';
import '../entities/operational_movement_approval.dart';
import '../entities/operational_reposition_candidate.dart';
import '../repositories/operational_incident_repository.dart';

class WatchOperationalIncidents {
  const WatchOperationalIncidents(this._repository);

  final OperationalIncidentRepository _repository;

  Stream<List<OperationalIncident>> call() => _repository.watchIncidents();
}

class WatchOperationalIncident {
  const WatchOperationalIncident(this._repository);

  final OperationalIncidentRepository _repository;

  Stream<OperationalIncident?> call(String incidentId) =>
      _repository.watchIncident(incidentId);
}

class WatchOperationalIncidentEvents {
  const WatchOperationalIncidentEvents(this._repository);

  final OperationalIncidentRepository _repository;

  Stream<List<OperationalIncidentEvent>> call(String incidentId) =>
      _repository.watchIncidentEvents(incidentId);
}

class WatchOperationalIncidentApproval {
  const WatchOperationalIncidentApproval(this._repository);

  final OperationalIncidentRepository _repository;

  Stream<OperationalMovementApproval?> call(String incidentId) =>
      _repository.watchIncidentApproval(incidentId);
}

class WatchEligibleOperationalCandidates {
  const WatchEligibleOperationalCandidates(this._repository);

  final OperationalIncidentRepository _repository;

  Stream<List<OperationalRepositionCandidate>> call() =>
      _repository.watchEligibleCandidates();
}

class ReviewOperationalIncident {
  const ReviewOperationalIncident(this._repository);

  final OperationalIncidentRepository _repository;

  Future<void> call(OperationalIncidentReviewRequest request) =>
      _repository.reviewIncident(request);
}

class ApproveOperationalReposition {
  const ApproveOperationalReposition(this._repository);

  final OperationalIncidentRepository _repository;

  Future<void> call(OperationalApprovalDraft draft) =>
      _repository.approveReposition(draft);
}
