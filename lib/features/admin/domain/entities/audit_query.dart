import 'audit_action_type.dart';
import 'audit_date_range.dart';

class AuditQuery {
  const AuditQuery({
    required this.dateRange,
    this.actionType,
    this.adminUserId,
  });

  final AuditDateRange dateRange;
  final AuditActionType? actionType;
  final String? adminUserId;
}
