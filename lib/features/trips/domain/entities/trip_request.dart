import 'trip_location.dart';
import 'trip_pricing_snapshot.dart';
import 'trip_transport_type.dart';

class TripRequest {
  final String clientId;
  final TripLocation pickup;
  final TripLocation destination;
  final TripTransportType transportType;
  final TripPricingSnapshot pricingSnapshot;

  const TripRequest({
    required this.clientId,
    required this.pickup,
    required this.destination,
    required this.transportType,
    required this.pricingSnapshot,
  });
}
