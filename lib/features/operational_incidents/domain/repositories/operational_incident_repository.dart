import '../entities/operational_approval_draft.dart';
import '../entities/operational_incident.dart';
import '../entities/operational_incident_event.dart';
import '../entities/operational_incident_review_request.dart';
import '../entities/operational_movement_approval.dart';
import '../entities/operational_reposition_candidate.dart';

abstract class OperationalIncidentRepository {
  Stream<List<OperationalIncident>> watchIncidents();

  Stream<OperationalIncident?> watchIncident(String incidentId);

  Stream<List<OperationalIncidentEvent>> watchIncidentEvents(String incidentId);

  Stream<OperationalMovementApproval?> watchIncidentApproval(String incidentId);

  Stream<List<OperationalRepositionCandidate>> watchEligibleCandidates();

  Future<void> reviewIncident(OperationalIncidentReviewRequest request);

  Future<void> approveReposition(OperationalApprovalDraft draft);
}
