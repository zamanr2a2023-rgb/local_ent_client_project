import 'operational_approval_draft.dart';
import 'operational_monitoring_enums.dart';

class OperationalIncidentReviewRequest {
  const OperationalIncidentReviewRequest({
    required this.incidentId,
    required this.action,
    this.note,
    this.approvalDraft,
  });

  final String incidentId;
  final OperationalIncidentReviewAction action;
  final String? note;
  final OperationalApprovalDraft? approvalDraft;
}
