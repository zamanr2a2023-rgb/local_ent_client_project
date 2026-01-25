import 'client_trip_status.dart';
import 'trip.dart';

class ClientTripListItem {
  final Trip trip;
  final ClientTripStatus status;
  final DateTime? date;
  final int? finalCostCents;

  const ClientTripListItem({
    required this.trip,
    required this.status,
    required this.date,
    required this.finalCostCents,
  });
}

class ClientTripSection {
  final ClientTripStatus status;
  final List<ClientTripListItem> trips;

  const ClientTripSection({
    required this.status,
    required this.trips,
  });
}
