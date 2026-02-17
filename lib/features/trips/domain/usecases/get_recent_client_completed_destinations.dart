import 'dart:developer' as developer;

import '../entities/client_trip_filter.dart';
import '../entities/client_trip_status.dart';
import '../entities/trip_location.dart';
import '../entities/trip_state.dart';
import 'get_client_trips_page.dart';

class GetRecentClientCompletedDestinations {
  const GetRecentClientCompletedDestinations(this._getClientTripsPage);

  final GetClientTripsPage _getClientTripsPage;
  static const int _defaultLimit = 3;
  static const int _pageSize = 20;

  Future<List<TripLocation>> call({
    required String clientId,
    int limit = _defaultLimit,
  }) async {
    final sanitizedLimit = limit < 1 ? 1 : limit;
    developer.log(
      'A obter até $sanitizedLimit destinos recentes do cliente $clientId.',
      name: 'GetRecentClientCompletedDestinations',
    );
    final destinations = <TripLocation>[];
    final normalizedAddresses = <String>{};
    String? cursorTripId;
    var hasMore = true;

    while (hasMore && destinations.length < sanitizedLimit) {
      final page = await _getClientTripsPage(
        clientId: clientId,
        filter: const ClientTripFilter(status: ClientTripStatus.completed),
        cursorTripId: cursorTripId,
        pageSize: _pageSize,
      );
      for (final trip in page.trips) {
        if (trip.state != TripState.completed) {
          continue;
        }
        final normalizedAddress = _normalizeAddress(trip.destination.address);
        if (normalizedAddress.isEmpty ||
            normalizedAddresses.contains(normalizedAddress)) {
          continue;
        }
        normalizedAddresses.add(normalizedAddress);
        destinations.add(trip.destination);
        if (destinations.length >= sanitizedLimit) {
          break;
        }
      }
      hasMore = page.hasMore && page.nextCursorTripId != null;
      cursorTripId = page.nextCursorTripId;
    }

    developer.log(
      'Destinos recentes obtidos: ${destinations.length}.',
      name: 'GetRecentClientCompletedDestinations',
    );
    return destinations;
  }

  String _normalizeAddress(String value) {
    return value.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
  }
}
