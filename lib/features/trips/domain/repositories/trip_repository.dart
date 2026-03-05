import '../entities/client_trip_filter.dart';
import '../entities/driver_trip_filter.dart';
import '../entities/operational_trip_filter.dart';
import '../entities/trip.dart';
import '../entities/trip_date_range.dart';
import '../entities/trip_list_page.dart';
import '../entities/trip_metering_snapshot.dart';
import '../entities/trip_state.dart';
import '../entities/post_charge_extension_action_result.dart';
import '../entities/trip_cancellation_actor.dart';
import '../entities/trip_cancellation_type.dart';
import '../../../../core/domain/value_objects/money.dart';

abstract class TripRepository {
  Future<Trip?> fetchTrip(String tripId);

  Future<void> createTrip(Trip trip);

  Stream<Trip?> watchTripById(String tripId);

  Stream<Trip?> watchAssignedTripForDriver(String driverId);

  Stream<Trip?> watchActiveTripForDriver(String driverId);

  Stream<Trip?> watchActiveTripForClient(String clientId);

  Stream<Trip?> watchActivePostChargeExtensionForClient(String clientId);

  Stream<Trip?> watchActivePostChargeExtensionForDriver(String driverId);

  Future<void> updateTripStatus({
    required String tripId,
    required TripState state,
    String? actorId,
    String? reason,
    String? assignedDriverId,
    int? assignmentAttempt,
  });

  Future<void> cancelTrip({
    required String tripId,
    required TripCancellationActor actor,
    required TripCancellationType type,
    required Money fee,
    String? reason,
  });

  Future<void> updateTripMeteringSnapshot({
    required String tripId,
    required TripMeteringSnapshot snapshot,
  });

  Future<PostChargeExtensionActionResult> requestTripExtension({
    required String tripId,
    int? durationMinutes,
  });

  Future<PostChargeExtensionActionResult> respondTripExtension({
    required String tripId,
    required bool isAccepted,
  });

  Future<PostChargeExtensionActionResult> closeTripExtensionFlow({
    required String tripId,
  });

  Future<PostChargeExtensionActionResult> endTripExtensionEarly({
    required String tripId,
  });

  Future<void> proposeTripSurcharge({
    required Trip trip,
    required String driverId,
    required Money amount,
    required String reason,
  });

  Future<void> respondTripSurcharge({
    required Trip trip,
    required String clientId,
    required bool isApproved,
  });

  Future<void> requestTripPaymentRetry({
    required String tripId,
    required String actorId,
  });

  Future<List<Trip>> fetchTripsForClient({
    required String clientId,
    ClientTripFilter? filter,
  });

  Future<TripListPage> fetchTripsForClientPage({
    required String clientId,
    ClientTripFilter? filter,
    String? cursorTripId,
    int pageSize = 20,
  });

  Future<List<Trip>> fetchTripsForDriver({
    required String driverId,
    TripDateRange? dateRange,
    DriverTripFilter? filter,
  });

  Future<TripListPage> fetchTripsForDriverPage({
    required String driverId,
    TripDateRange? dateRange,
    DriverTripFilter? filter,
    String? cursorTripId,
    int pageSize = 20,
  });

  Future<List<Trip>> fetchOperationalTrips({
    TripDateRange? dateRange,
    OperationalTripFilter? filter,
  });

  Future<TripListPage> fetchOperationalTripsPage({
    TripDateRange? dateRange,
    OperationalTripFilter? filter,
    String? cursorTripId,
    int pageSize = 20,
  });

  Future<void> updateTripSupport({
    required String tripId,
    String? supportNote,
    String? supportStatus,
    required String supportUpdatedBy,
  });

  Future<void> cancelTripByManagerSupport({
    required String tripId,
    required String reason,
  });

  Future<void> submitTripRating({
    required String tripId,
    required int stars,
    String? feedback,
    required String clientId,
  });
}
