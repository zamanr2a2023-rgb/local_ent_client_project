import 'audit_log_action_filter.dart';
import 'audit_log_period.dart';

class AuditLogFilter {
  const AuditLogFilter({
    required this.actionFilter,
    required this.period,
  });

  final AuditLogActionFilter actionFilter;
  final AuditLogPeriod period;

  AuditLogFilter copyWith({
    AuditLogActionFilter? actionFilter,
    AuditLogPeriod? period,
  }) {
    return AuditLogFilter(
      actionFilter: actionFilter ?? this.actionFilter,
      period: period ?? this.period,
    );
  }
}
