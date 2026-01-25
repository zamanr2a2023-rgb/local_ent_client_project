import '../entities/client_trip_overview.dart';
import '../entities/client_trip_status.dart';
import '../entities/trip.dart';
import 'build_client_trip_summary.dart';

class BuildClientTripOverview {
  const BuildClientTripOverview(this._buildSummary);

  final BuildClientTripSummary _buildSummary;

  List<ClientTripSection> call(List<Trip> trips) {
    final items = trips
        .map(_buildSummary.call)
        .whereType<ClientTripListItem>()
        .toList()
      ..sort((a, b) => _sortByDate(a.date, b.date));
    final sections = <ClientTripSection>[];
    for (final status in ClientTripStatus.values) {
      final filtered = items.where((item) => item.status == status).toList();
      if (filtered.isNotEmpty) {
        sections.add(ClientTripSection(status: status, trips: filtered));
      }
    }
    return sections;
  }

  int _sortByDate(DateTime? a, DateTime? b) {
    if (a == null && b == null) {
      return 0;
    }
    if (a == null) {
      return 1;
    }
    if (b == null) {
      return -1;
    }
    return b.compareTo(a);
  }
}
