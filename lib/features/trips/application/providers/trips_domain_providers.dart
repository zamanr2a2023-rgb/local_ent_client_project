import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/repositories/trip_route_repository.dart';
import '../../domain/repositories/trip_event_repository.dart';
import '../../domain/repositories/trip_repository.dart';
import '../../domain/repositories/trip_assignment_repository.dart';
import '../../domain/repositories/trips_repository.dart';
import '../../domain/repositories/trip_cancellation_settings_repository.dart';
import '../../domain/repositories/trip_navigation_repository.dart';
import '../../domain/repositories/trip_path_repository.dart';
import '../../domain/repositories/trip_driver_contact_repository.dart';
import '../../domain/services/trip_id_generator.dart';
import '../../domain/services/trip_extension_window_policy.dart';
import '../../domain/services/trip_assignment_acceptance_policy.dart';
import '../../domain/services/trip_metering_tracker.dart';
import '../../domain/services/trip_path_recorder.dart';
import '../../domain/services/trip_state_machine.dart';
import '../../domain/services/trip_cancellation_policy.dart';
import '../../domain/usecases/accept_assigned_trip.dart';
import '../../domain/usecases/cancel_trip.dart';
import '../../domain/usecases/cancel_trip_by_manager_support.dart';
import '../../domain/usecases/close_trip_extension_flow.dart';
import '../../domain/usecases/can_cancel_trip.dart';
import '../../domain/usecases/can_driver_cancel_trip.dart';
import '../../domain/usecases/can_execute_critical_trip_action.dart';
import '../../domain/usecases/can_navigate_to_pickup.dart';
import '../../domain/usecases/can_open_external_navigation.dart';
import '../../domain/usecases/can_request_trip_extension.dart';
import '../../domain/usecases/calculate_points_bounds.dart';
import '../../domain/usecases/calculate_route_bounds.dart';
import '../../domain/usecases/check_driver_availability.dart';
import '../../domain/usecases/decline_assigned_trip.dart';
import '../../domain/usecases/build_client_trip_overview.dart';
import '../../domain/usecases/build_client_trip_summary.dart';
import '../../domain/usecases/build_driver_ratings_summary.dart';
import '../../domain/usecases/build_trip_timeline.dart';
import '../../domain/usecases/build_trip_tracking_segments.dart';
import '../../domain/usecases/format_extension_countdown.dart';
import '../../domain/usecases/get_client_trips.dart';
import '../../domain/usecases/get_client_trips_page.dart';
import '../../domain/usecases/get_recent_client_completed_destinations.dart';
import '../../domain/usecases/get_driver_trips.dart';
import '../../domain/usecases/get_driver_trips_page.dart';
import '../../domain/usecases/get_operational_trips.dart';
import '../../domain/usecases/get_operational_trips_page.dart';
import '../../domain/usecases/get_trip_by_id.dart';
import '../../domain/usecases/get_extension_window_remaining.dart';
import '../../domain/usecases/get_trip_cancellation_quote.dart';
import '../../domain/usecases/get_trip_driver_contact.dart';
import '../../domain/usecases/get_trip_route.dart';
import '../../domain/usecases/get_trip_status_timer.dart';
import '../../domain/usecases/get_trips_status.dart';
import '../../domain/usecases/get_trip_events.dart';
import '../../domain/usecases/get_trip_path_route.dart';
import '../../domain/usecases/build_trip_receipt.dart';
import '../../domain/usecases/derive_trip_phase.dart';
import '../../domain/usecases/end_trip_extension_early.dart';
import '../../domain/usecases/is_active_trip_state.dart';
import '../../domain/usecases/is_trip_awaiting_assignment.dart';
import '../../domain/usecases/is_trip_accepted_or_later.dart';
import '../../domain/usecases/is_assignment_window_open.dart';
import '../../domain/usecases/mark_arrived_destination.dart';
import '../../domain/usecases/mark_driver_arrived.dart';
import '../../domain/usecases/merge_geo_bounds.dart';
import '../../domain/usecases/propose_trip_surcharge.dart';
import '../../domain/usecases/open_trip_destination_navigation.dart';
import '../../domain/usecases/open_trip_pickup_navigation.dart';
import '../../domain/usecases/request_trip_extension.dart';
import '../../domain/usecases/request_post_charge_trip_extension.dart';
import '../../domain/usecases/request_trip_payment_retry.dart';
import '../../domain/usecases/request_trip.dart';
import '../../domain/usecases/respond_trip_extension.dart';
import '../../domain/usecases/respond_post_charge_trip_extension.dart';
import '../../domain/usecases/respond_trip_surcharge.dart';
import '../../domain/usecases/should_request_route_update.dart';
import '../../domain/usecases/start_trip.dart';
import '../../domain/usecases/submit_trip_rating.dart';
import '../../domain/usecases/transition_trip_state.dart';
import '../../domain/usecases/update_trip_support.dart';
import '../../domain/usecases/watch_active_trip_for_client.dart';
import '../../domain/usecases/watch_active_trip_for_driver.dart';
import '../../domain/usecases/watch_active_post_charge_extension_for_client.dart';
import '../../domain/usecases/watch_active_post_charge_extension_for_driver.dart';
import '../../domain/usecases/watch_incoming_trip_for_driver.dart';
import '../../domain/usecases/watch_trip_by_id.dart';
import '../../../../core/time/providers/clock_provider.dart';
import '../../../../core/services/providers/connectivity_service_provider.dart';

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

final tripCancellationSettingsRepositoryProvider =
    Provider<TripCancellationSettingsRepository>((ref) {
      throw UnimplementedError(
        'TripCancellationSettingsRepository deve ser fornecido.',
      );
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

final tripPathRepositoryProvider = Provider<TripPathRepository>((ref) {
  throw UnimplementedError('TripPathRepository deve ser fornecido.');
});

final tripDriverContactRepositoryProvider =
    Provider<TripDriverContactRepository>((ref) {
      throw UnimplementedError(
        'TripDriverContactRepository deve ser fornecido.',
      );
    });

final tripNavigationRepositoryProvider = Provider<TripNavigationRepository>((
  ref,
) {
  throw UnimplementedError('TripNavigationRepository deve ser fornecido.');
});

final tripExtensionWindowPolicyProvider = Provider<TripExtensionWindowPolicy>((
  ref,
) {
  return TripExtensionWindowPolicy();
});

final tripAssignmentAcceptancePolicyProvider =
    Provider<TripAssignmentAcceptancePolicy>((ref) {
      return TripAssignmentAcceptancePolicy();
    });

final tripCancellationPolicyProvider = Provider<TripCancellationPolicy>((ref) {
  return TripCancellationPolicy(ref.watch(clockProvider));
});

final getTripsStatusProvider = Provider<GetTripsStatus>((ref) {
  return GetTripsStatus(ref.watch(tripsRepositoryProvider));
});

final getClientTripsProvider = Provider<GetClientTrips>((ref) {
  return GetClientTrips(ref.watch(tripRepositoryProvider));
});

final getClientTripsPageProvider = Provider<GetClientTripsPage>((ref) {
  return GetClientTripsPage(ref.watch(tripRepositoryProvider));
});

final getRecentClientCompletedDestinationsProvider =
    Provider<GetRecentClientCompletedDestinations>((ref) {
      return GetRecentClientCompletedDestinations(
        ref.watch(getClientTripsPageProvider),
      );
    });

final getDriverTripsProvider = Provider<GetDriverTrips>((ref) {
  return GetDriverTrips(ref.watch(tripRepositoryProvider));
});

final getDriverTripsPageProvider = Provider<GetDriverTripsPage>((ref) {
  return GetDriverTripsPage(ref.watch(tripRepositoryProvider));
});

final getOperationalTripsProvider = Provider<GetOperationalTrips>((ref) {
  return GetOperationalTrips(ref.watch(tripRepositoryProvider));
});

final getOperationalTripsPageProvider = Provider<GetOperationalTripsPage>((
  ref,
) {
  return GetOperationalTripsPage(ref.watch(tripRepositoryProvider));
});

final getTripByIdProvider = Provider<GetTripById>((ref) {
  return GetTripById(ref.watch(tripRepositoryProvider));
});

final buildClientTripSummaryProvider = Provider<BuildClientTripSummary>((ref) {
  return const BuildClientTripSummary();
});

final buildDriverRatingsSummaryProvider = Provider<BuildDriverRatingsSummary>((
  ref,
) {
  return const BuildDriverRatingsSummary();
});

final buildClientTripOverviewProvider = Provider<BuildClientTripOverview>((
  ref,
) {
  return BuildClientTripOverview(ref.watch(buildClientTripSummaryProvider));
});

final getTripRouteProvider = Provider<GetTripRoute>((ref) {
  return GetTripRoute(ref.watch(tripRouteRepositoryProvider));
});

final getTripStatusTimerProvider = Provider<GetTripStatusTimer>((ref) {
  return const GetTripStatusTimer();
});

final getTripDriverContactProvider = Provider<GetTripDriverContact>((ref) {
  return GetTripDriverContact(ref.watch(tripDriverContactRepositoryProvider));
});

final openTripPickupNavigationProvider = Provider<OpenTripPickupNavigation>((
  ref,
) {
  return OpenTripPickupNavigation(ref.watch(tripNavigationRepositoryProvider));
});

final openTripDestinationNavigationProvider =
    Provider<OpenTripDestinationNavigation>((ref) {
      return OpenTripDestinationNavigation(
        ref.watch(tripNavigationRepositoryProvider),
      );
    });

final shouldRequestRouteUpdateProvider = Provider<ShouldRequestRouteUpdate>((
  ref,
) {
  return const ShouldRequestRouteUpdate();
});

final canNavigateToPickupProvider = Provider<CanNavigateToPickup>((ref) {
  return const CanNavigateToPickup();
});

final canOpenExternalNavigationProvider = Provider<CanOpenExternalNavigation>((
  ref,
) {
  return const CanOpenExternalNavigation();
});

final calculateRouteBoundsProvider = Provider<CalculateRouteBounds>((ref) {
  return const CalculateRouteBounds();
});

final calculatePointsBoundsProvider = Provider<CalculatePointsBounds>((ref) {
  return const CalculatePointsBounds();
});

final getTripPathRouteProvider = Provider<GetTripPathRoute>((ref) {
  return GetTripPathRoute(ref.watch(tripPathRepositoryProvider));
});

final getTripEventsProvider = Provider<GetTripEvents>((ref) {
  return GetTripEvents(ref.watch(tripEventRepositoryProvider));
});

final buildTripReceiptProvider = Provider<BuildTripReceipt>((ref) {
  return const BuildTripReceipt();
});

final buildTripTimelineProvider = Provider<BuildTripTimeline>((ref) {
  return BuildTripTimeline();
});

final buildTripTrackingSegmentsProvider = Provider<BuildTripTrackingSegments>((
  ref,
) {
  return const BuildTripTrackingSegments();
});

final mergeGeoBoundsProvider = Provider<MergeGeoBounds>((ref) {
  return const MergeGeoBounds();
});

final canCancelTripProvider = Provider<CanCancelTrip>((ref) {
  return const CanCancelTrip();
});

final canDriverCancelTripProvider = Provider<CanDriverCancelTrip>((ref) {
  return const CanDriverCancelTrip();
});

final canExecuteCriticalTripActionProvider =
    Provider<CanExecuteCriticalTripAction>((ref) {
      return CanExecuteCriticalTripAction(
        ref.watch(connectivityServiceProvider),
      );
    });

final checkDriverAvailabilityProvider = Provider<CheckDriverAvailability>((
  ref,
) {
  return CheckDriverAvailability(ref.watch(tripAssignmentRepositoryProvider));
});

final isActiveTripStateProvider = Provider<IsActiveTripState>((ref) {
  return IsActiveTripState(ref.watch(deriveTripPhaseProvider));
});

final deriveTripPhaseProvider = Provider<DeriveTripPhase>((ref) {
  return const DeriveTripPhase();
});

final isTripAwaitingAssignmentProvider = Provider<IsTripAwaitingAssignment>((
  ref,
) {
  return const IsTripAwaitingAssignment();
});

final isTripAcceptedOrLaterProvider = Provider<IsTripAcceptedOrLater>((ref) {
  return const IsTripAcceptedOrLater();
});

final getTripCancellationQuoteProvider = Provider<GetTripCancellationQuote>((
  ref,
) {
  return GetTripCancellationQuote(
    ref.watch(tripCancellationSettingsRepositoryProvider),
    ref.watch(tripCancellationPolicyProvider),
  );
});

final canRequestTripExtensionProvider = Provider<CanRequestTripExtension>((
  ref,
) {
  return CanRequestTripExtension(ref.watch(tripExtensionWindowPolicyProvider));
});

final requestTripPaymentRetryProvider = Provider<RequestTripPaymentRetry>((
  ref,
) {
  return RequestTripPaymentRetry(ref.watch(tripRepositoryProvider));
});

final getExtensionWindowRemainingProvider =
    Provider<GetExtensionWindowRemaining>((ref) {
      return GetExtensionWindowRemaining(
        ref.watch(tripExtensionWindowPolicyProvider),
      );
    });

final isAssignmentWindowOpenProvider = Provider<IsAssignmentWindowOpen>((ref) {
  return IsAssignmentWindowOpen(
    ref.watch(tripAssignmentAcceptancePolicyProvider),
  );
});

final formatExtensionCountdownProvider = Provider<FormatExtensionCountdown>((
  ref,
) {
  return const FormatExtensionCountdown();
});

final cancelTripProvider = Provider<CancelTrip>((ref) {
  return CancelTrip(ref.watch(tripRepositoryProvider));
});

final cancelTripByManagerSupportProvider = Provider<CancelTripByManagerSupport>(
  (ref) {
    return CancelTripByManagerSupport(ref.watch(tripRepositoryProvider));
  },
);

final updateTripSupportProvider = Provider<UpdateTripSupport>((ref) {
  return UpdateTripSupport(ref.watch(tripRepositoryProvider));
});

final watchIncomingTripForDriverProvider = Provider<WatchIncomingTripForDriver>(
  (ref) {
    return WatchIncomingTripForDriver(
      ref.watch(tripRepositoryProvider),
      ref.watch(isAssignmentWindowOpenProvider),
      ref.watch(clockProvider),
    );
  },
);

final watchActiveTripForDriverProvider = Provider<WatchActiveTripForDriver>((
  ref,
) {
  return WatchActiveTripForDriver(ref.watch(tripRepositoryProvider));
});

final watchActivePostChargeExtensionForDriverProvider =
    Provider<WatchActivePostChargeExtensionForDriver>((ref) {
      return WatchActivePostChargeExtensionForDriver(
        ref.watch(tripRepositoryProvider),
      );
    });

final watchActiveTripForClientProvider = Provider<WatchActiveTripForClient>((
  ref,
) {
  return WatchActiveTripForClient(ref.watch(tripRepositoryProvider));
});

final watchActivePostChargeExtensionForClientProvider =
    Provider<WatchActivePostChargeExtensionForClient>((ref) {
      return WatchActivePostChargeExtensionForClient(
        ref.watch(tripRepositoryProvider),
      );
    });

final watchTripByIdProvider = Provider<WatchTripById>((ref) {
  return WatchTripById(ref.watch(tripRepositoryProvider));
});

final acceptAssignedTripProvider = Provider<AcceptAssignedTrip>((ref) {
  return AcceptAssignedTrip(ref.watch(transitionTripStateProvider));
});

final declineAssignedTripProvider = Provider<DeclineAssignedTrip>((ref) {
  return DeclineAssignedTrip(ref.watch(transitionTripStateProvider));
});

final markDriverArrivedProvider = Provider<MarkDriverArrived>((ref) {
  return MarkDriverArrived(ref.watch(transitionTripStateProvider));
});

final markArrivedDestinationProvider = Provider<MarkArrivedDestination>((ref) {
  return MarkArrivedDestination(ref.watch(transitionTripStateProvider));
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

final requestTripExtensionProvider = Provider<RequestTripExtension>((ref) {
  return RequestTripExtension(
    ref.watch(tripRepositoryProvider),
    ref.watch(canRequestTripExtensionProvider),
  );
});

final requestPostChargeTripExtensionProvider =
    Provider<RequestPostChargeTripExtension>((ref) {
      return RequestPostChargeTripExtension(ref.watch(tripRepositoryProvider));
    });

final respondTripExtensionProvider = Provider<RespondTripExtension>((ref) {
  return RespondTripExtension(
    ref.watch(tripRepositoryProvider),
    ref.watch(transitionTripStateProvider),
  );
});

final respondPostChargeTripExtensionProvider =
    Provider<RespondPostChargeTripExtension>((ref) {
      return RespondPostChargeTripExtension(ref.watch(tripRepositoryProvider));
    });

final closeTripExtensionFlowProvider = Provider<CloseTripExtensionFlow>((ref) {
  return CloseTripExtensionFlow(ref.watch(tripRepositoryProvider));
});

final endTripExtensionEarlyProvider = Provider<EndTripExtensionEarly>((ref) {
  return EndTripExtensionEarly(ref.watch(tripRepositoryProvider));
});

final proposeTripSurchargeProvider = Provider<ProposeTripSurcharge>((ref) {
  return ProposeTripSurcharge(ref.watch(tripRepositoryProvider));
});

final respondTripSurchargeProvider = Provider<RespondTripSurcharge>((ref) {
  return RespondTripSurcharge(ref.watch(tripRepositoryProvider));
});

final submitTripRatingProvider = Provider<SubmitTripRating>((ref) {
  return SubmitTripRating(ref.watch(tripRepositoryProvider));
});

final transitionTripStateProvider = Provider<TransitionTripState>((ref) {
  return TransitionTripState(
    ref.watch(tripRepositoryProvider),
    const TripStateMachine(),
  );
});

final tripMeteringTrackerProvider = Provider.autoDispose<TripMeteringTracker>((
  ref,
) {
  final tracker = TripMeteringTracker(
    ref.watch(tripRepositoryProvider),
    ref.watch(transitionTripStateProvider),
  );
  ref.onDispose(tracker.dispose);
  return tracker;
});

final tripPathRecorderProvider = Provider.autoDispose<TripPathRecorder>((ref) {
  final recorder = TripPathRecorder(ref.watch(tripPathRepositoryProvider));
  ref.onDispose(recorder.dispose);
  return recorder;
});
