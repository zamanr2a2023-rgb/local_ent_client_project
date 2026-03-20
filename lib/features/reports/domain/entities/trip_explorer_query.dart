import '../../../trips/domain/entities/trip_state.dart';
import 'report_date_range.dart';
import 'report_debt_filter.dart';

class TripExplorerCursor {
  const TripExplorerCursor({
    required this.timestamp,
    required this.documentId,
  });

  final DateTime timestamp;
  final String documentId;
}

class TripExplorerQuery {
  factory TripExplorerQuery({
    required ReportDateRange dateRange,
    String? exactClientId,
    String? exactDriverId,
    String? exactVehicleId,
    String? clientFilterText,
    String? driverFilterText,
    String? vehicleFilterText,
    ReportDebtFilter debtFilter = ReportDebtFilter.all,
    TripState? tripStatus,
    TripExplorerCursor? cursor,
    int pageSize = defaultPageSize,
  }) {
    return TripExplorerQuery._(
      dateRange: dateRange,
      exactClientId: exactClientId?.trim(),
      exactDriverId: exactDriverId?.trim(),
      exactVehicleId: exactVehicleId?.trim(),
      clientFilterText: clientFilterText?.trim() ?? '',
      driverFilterText: driverFilterText?.trim() ?? '',
      vehicleFilterText: vehicleFilterText?.trim() ?? '',
      debtFilter: debtFilter,
      tripStatus: tripStatus,
      cursor: cursor,
      pageSize: pageSize.clamp(minPageSize, maxPageSize),
    );
  }

  const TripExplorerQuery._({
    required this.dateRange,
    required this.exactClientId,
    required this.exactDriverId,
    required this.exactVehicleId,
    required this.clientFilterText,
    required this.driverFilterText,
    required this.vehicleFilterText,
    required this.debtFilter,
    required this.tripStatus,
    required this.cursor,
    required this.pageSize,
  });

  static const int minPageSize = 1;
  static const int maxPageSize = 100;
  static const int defaultPageSize = 20;

  final ReportDateRange dateRange;
  final String? exactClientId;
  final String? exactDriverId;
  final String? exactVehicleId;
  final String clientFilterText;
  final String driverFilterText;
  final String vehicleFilterText;
  final ReportDebtFilter debtFilter;
  final TripState? tripStatus;
  final TripExplorerCursor? cursor;
  final int pageSize;

  TripExplorerQuery copyWith({
    ReportDateRange? dateRange,
    String? exactClientId,
    bool clearExactClientId = false,
    String? exactDriverId,
    bool clearExactDriverId = false,
    String? exactVehicleId,
    bool clearExactVehicleId = false,
    String? clientFilterText,
    String? driverFilterText,
    String? vehicleFilterText,
    ReportDebtFilter? debtFilter,
    TripState? tripStatus,
    bool clearTripStatus = false,
    TripExplorerCursor? cursor,
    bool clearCursor = false,
    int? pageSize,
  }) {
    return TripExplorerQuery(
      dateRange: dateRange ?? this.dateRange,
      exactClientId: clearExactClientId
          ? null
          : exactClientId ?? this.exactClientId,
      exactDriverId: clearExactDriverId
          ? null
          : exactDriverId ?? this.exactDriverId,
      exactVehicleId: clearExactVehicleId
          ? null
          : exactVehicleId ?? this.exactVehicleId,
      clientFilterText: clientFilterText ?? this.clientFilterText,
      driverFilterText: driverFilterText ?? this.driverFilterText,
      vehicleFilterText: vehicleFilterText ?? this.vehicleFilterText,
      debtFilter: debtFilter ?? this.debtFilter,
      tripStatus: clearTripStatus ? null : tripStatus ?? this.tripStatus,
      cursor: clearCursor ? null : cursor ?? this.cursor,
      pageSize: pageSize ?? this.pageSize,
    );
  }

  TripExplorerQuery withCursor(TripExplorerCursor? value) {
    return TripExplorerQuery(
      dateRange: dateRange,
      exactClientId: exactClientId,
      exactDriverId: exactDriverId,
      exactVehicleId: exactVehicleId,
      clientFilterText: clientFilterText,
      driverFilterText: driverFilterText,
      vehicleFilterText: vehicleFilterText,
      debtFilter: debtFilter,
      tripStatus: tripStatus,
      cursor: value,
      pageSize: pageSize,
    );
  }
}
