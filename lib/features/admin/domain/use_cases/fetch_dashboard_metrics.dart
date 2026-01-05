import 'dart:developer';

import '../entities/dashboard_metrics.dart';
import '../entities/report_period.dart';
import '../entities/trips_report_query.dart';
import '../repositories/admin_repository.dart';
import '../../../auth/domain/entities/user_account.dart';
import '../../../profiles/domain/repositories/user_repository.dart';

class FetchDashboardMetricsUseCase {
  FetchDashboardMetricsUseCase({
    required AdminRepository adminRepository,
    required UserRepository userRepository,
  })  : _adminRepository = adminRepository,
        _userRepository = userRepository;

  final AdminRepository _adminRepository;
  final UserRepository _userRepository;

  Future<DashboardMetrics> execute() async {
    log('Fetching dashboard metrics.', name: 'FetchDashboardMetricsUseCase');
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));
    final trips = await _adminRepository.fetchTripsReport(
      query: TripsReportQuery(
        period: ReportPeriod(start: startOfDay, end: endOfDay),
      ),
    );
    final users = await _userRepository.fetchUserProfiles();
    final activeDrivers = users
        .where((profile) => profile.role == UserRole.driver)
        .length;
    final revenueCents = trips.fold<int>(
      0,
      (total, trip) =>
          total + (trip.actualFareCents ?? trip.estimatedFareCents ?? 0),
    );
    return DashboardMetrics(
      ridesToday: trips.length,
      activeDrivers: activeDrivers,
      revenueCents: revenueCents,
    );
  }
}
