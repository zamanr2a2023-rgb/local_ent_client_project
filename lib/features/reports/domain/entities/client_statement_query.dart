import 'report_date_range.dart';

enum ClientStatementMovementFilter {
  all,
  credit,
  debit,
  tripCharge,
  extensionCharge,
  manualAdjustment,
}

class ClientStatementCursor {
  const ClientStatementCursor({
    required this.timestamp,
    required this.documentId,
  });

  final DateTime timestamp;
  final String documentId;
}

class ClientStatementQuery {
  factory ClientStatementQuery({
    String? clientId,
    required ReportDateRange dateRange,
    ClientStatementMovementFilter movementFilter =
        ClientStatementMovementFilter.all,
    ClientStatementCursor? cursor,
    int pageSize = defaultPageSize,
  }) {
    return ClientStatementQuery._(
      clientId: _normalizeClientId(clientId),
      dateRange: dateRange,
      movementFilter: movementFilter,
      cursor: cursor,
      pageSize: pageSize.clamp(minPageSize, maxPageSize),
    );
  }

  const ClientStatementQuery._({
    required this.clientId,
    required this.dateRange,
    required this.movementFilter,
    required this.cursor,
    required this.pageSize,
  });

  static const int minPageSize = 1;
  static const int maxPageSize = 100;
  static const int defaultPageSize = 20;

  final String? clientId;
  final ReportDateRange dateRange;
  final ClientStatementMovementFilter movementFilter;
  final ClientStatementCursor? cursor;
  final int pageSize;

  ClientStatementQuery withCursor(ClientStatementCursor? value) {
    return ClientStatementQuery(
      clientId: clientId,
      dateRange: dateRange,
      movementFilter: movementFilter,
      cursor: value,
      pageSize: pageSize,
    );
  }

  static String? _normalizeClientId(String? value) {
    final trimmed = value?.trim();
    if (trimmed == null || trimmed.isEmpty) {
      return null;
    }
    return trimmed;
  }
}
