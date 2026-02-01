import 'report_date_range.dart';

enum ReportTripDateField {
  startedAt,
  completedAt,
}

class ReportTripCursor {
  const ReportTripCursor({
    required this.timestamp,
    required this.documentId,
  });

  final DateTime timestamp;
  final String documentId;
}

class ReportTripQuery {
  const ReportTripQuery._({
    required this.dateRange,
    required this.dateField,
    required this.cursor,
    required this.pageSize,
    required this.maxRecords,
  });

  factory ReportTripQuery({
    required ReportDateRange dateRange,
    ReportTripDateField dateField = ReportTripDateField.startedAt,
    ReportTripCursor? cursor,
    int pageSize = defaultPageSize,
    int maxRecords = defaultMaxRecords,
  }) {
    final boundedPageSize = pageSize.clamp(minPageSize, maxPageSize);
    final normalizedMax = maxRecords <= 0
        ? boundedPageSize
        : maxRecords < boundedPageSize
            ? boundedPageSize
            : maxRecords;
    return ReportTripQuery._(
      dateRange: dateRange,
      dateField: dateField,
      cursor: cursor,
      pageSize: boundedPageSize,
      maxRecords: normalizedMax,
    );
  }

  static const int minPageSize = 1;
  static const int maxPageSize = 500;
  static const int defaultPageSize = 200;
  static const int defaultMaxRecords = 2000;

  final ReportDateRange dateRange;
  final ReportTripDateField dateField;
  final ReportTripCursor? cursor;
  final int pageSize;
  final int maxRecords;

  ReportTripQuery withCursor(ReportTripCursor? cursor, {int? pageSize}) {
    return ReportTripQuery(
      dateRange: dateRange,
      dateField: dateField,
      cursor: cursor,
      pageSize: pageSize ?? this.pageSize,
      maxRecords: maxRecords,
    );
  }
}
