import 'report_period.dart';

class TripsReportQuery {
  const TripsReportQuery({
    this.clientId,
    this.driverId,
    this.vehicleId,
    this.period,
  });

  final String? clientId;
  final String? driverId;
  final String? vehicleId;
  final ReportPeriod? period;
}
