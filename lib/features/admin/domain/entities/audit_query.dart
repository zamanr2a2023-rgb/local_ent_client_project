import '../../../../core/domain/entities/sort_order.dart';
import 'audit_action_type.dart';
import 'audit_date_range.dart';

class AuditQuery {
  const AuditQuery({
    required this.dateRange,
    this.actionType,
    this.adminUserId,
    this.sortOrder = SortOrder.descending,
  });

  final AuditDateRange dateRange;
  final AuditActionType? actionType;
  final String? adminUserId;
  final SortOrder sortOrder;
}
