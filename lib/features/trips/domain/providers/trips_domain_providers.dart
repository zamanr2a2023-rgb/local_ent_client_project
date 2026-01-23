import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../repositories/trip_route_repository.dart';
import '../repositories/trip_event_repository.dart';
import '../repositories/trip_repository.dart';
import '../repositories/trip_assignment_repository.dart';
import '../repositories/trips_repository.dart';
import '../services/trip_id_generator.dart';
import '../services/trip_metering_tracker.dart';
import '../services/trip_state_machine.dart';
import '../usecases/accept_assigned_trip.dart';
import '../usecases/cancel_trip.dart';
import '../usecases/can_cancel_trip.dart';
import '../usecases/decline_assigned_trip.dart';
import '../usecases/get_trip_route.dart';
import '../usecases/get_trips_status.dart';
import '../usecases/mark_driver_arrived.dart';
import '../usecases/request_trip.dart';
import '../usecases/start_trip.dart';
import '../usecases/transition_trip_state.dart';
import '../usecases/watch_active_trip_for_driver.dart';
import '../usecases/watch_incoming_trip_for_driver.dart';

final tripsRepositoryProvider = Provider<TripsRepository>((ref) {
  throw UnimplementedError('TripsRepository deve ser fornecido.');
});

final tripRepositoryProvider = Provider<TripRepository>((ref) {
  throw UnimplementedError('TripRepository deve ser fornecido.');
});

final tripAssignmentRepositoryProvider = Provider<TripAssignmentRepository>((
  ref,
) {
  throw UnimplementedError('TripAssignmentRepository deve ser fornecido.');
});

final tripEventRepositoryProvider = Provider<TripEventRepository>((ref) {
  throw UnimplementedError('TripEventRepository deve ser fornecido.');
});

final tripIdGeneratorProvider = Provider<TripIdGenerator>((ref) {
  throw UnimplementedError('TripIdGenerator deve ser fornecido.');
});

final tripRouteRepositoryProvider = Provider<TripRouteRepository>((ref) {
  throw UnimplementedError('TripRouteRepository deve ser fornecido.');
});

final getTripsStatusProvider = Provider<GetTripsStatus>((ref) {
  return GetTripsStatus(ref.watch(tripsRepositoryProvider));
});

final getTripRouteProvider = Provider<GetTripRoute>((ref) {
  return GetTripRoute(ref.watch(tripRouteRepositoryProvider));
});

final canCancelTripProvider = Provider<CanCancelTrip>((ref) {
  return const CanCancelTrip();
});

final cancelTripProvider = Provider<CancelTrip>((ref) {
  return CancelTrip(ref.watch(tripRepositoryProvider));
});

final watchIncomingTripForDriverProvider =
    Provider<WatchIncomingTripForDriver>((ref) {
  return WatchIncomingTripForDriver(ref.watch(tripRepositoryProvider));
});

final watchActiveTripForDriverProvider =
    Provider<WatchActiveTripForDriver>((ref) {
  return WatchActiveTripForDriver(ref.watch(tripRepositoryProvider));
});

final acceptAssignedTripProvider = Provider<AcceptAssignedTrip>((ref) {
  return AcceptAssignedTrip(ref.watch(transitionTripStateProvider));
});

final declineAssignedTripProvider = Provider<DeclineAssignedTrip>((ref) {
  return DeclineAssignedTrip(
    ref.watch(transitionTripStateProvider),
    ref.watch(tripAssignmentRepositoryProvider),
  );
});

final markDriverArrivedProvider = Provider<MarkDriverArrived>((ref) {
  return MarkDriverArrived(ref.watch(transitionTripStateProvider));
});

final startTripProvider = Provider<StartTrip>((ref) {
  return StartTrip(ref.watch(transitionTripStateProvider));
});

final requestTripProvider = Provider<RequestTrip>((ref) {
  return RequestTrip(
    ref.watch(tripRepositoryProvider),
    ref.watch(tripEventRepositoryProvider),
    ref.watch(tripIdGeneratorProvider),
  );
});

final transitionTripStateProvider = Provider<TransitionTripState>((ref) {
  return TransitionTripState(
    ref.watch(tripRepositoryProvider),
    ref.watch(tripEventRepositoryProvider),
    ref.watch(tripIdGeneratorProvider),
    const TripStateMachine(),
  );
});

final tripMeteringTrackerProvider =
    Provider.autoDispose<TripMeteringTracker>((ref) {
  final tracker = TripMeteringTracker(
    ref.watch(tripRepositoryProvider),
    ref.watch(transitionTripStateProvider),
  );
  ref.onDispose(tracker.dispose);
  return tracker;
});
