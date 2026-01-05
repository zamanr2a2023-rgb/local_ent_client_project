import 'dart:async';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../../app/di/injection.dart';
import '../../../../app/l10n/app_localizations_ext.dart';
import '../../../../app/l10n/number_formatters.dart';
import '../../../../app/theme/spacing.dart';
import '../../../../app/widgets/app_button.dart';
import '../../../../app/widgets/app_state_view.dart';
import '../../../auth/presentation/bloc/session_bloc.dart';
import '../../../auth/presentation/bloc/session_state.dart';
import '../../../trips/domain/entities/driver_response.dart';
import '../../../trips/domain/entities/geo_point.dart';
import '../../../trips/domain/entities/trip.dart';
import '../../../trips/domain/use_cases/driver_respond_to_trip.dart';
import '../../../trips/domain/use_cases/watch_driver_inbox.dart';
import '../widgets/map_surface.dart';

class DriverTripScreen extends StatelessWidget {
  const DriverTripScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => DriverTripCubit(
        watchDriverInboxUseCase: serviceLocator<WatchDriverInboxUseCase>(),
        driverRespondToTripUseCase: serviceLocator<DriverRespondToTripUseCase>(),
      ),
      child: const _DriverTripView(),
    );
  }
}

class _DriverTripView extends StatefulWidget {
  const _DriverTripView();

  @override
  State<_DriverTripView> createState() => _DriverTripViewState();
}

class _DriverTripViewState extends State<_DriverTripView> {
  static const CameraPosition _defaultCamera = CameraPosition(
    target: LatLng(38.7223, -9.1393),
    zoom: 12,
  );

  @override
  void initState() {
    super.initState();
    final sessionState = context.read<SessionBloc>().state;
    if (sessionState is SessionAuthenticated) {
      context
          .read<DriverTripCubit>()
          .start(driverId: sessionState.profile.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DriverTripCubit, DriverTripState>(
      builder: (context, state) {
        final routePreview = _buildRoutePreview(context, state.trips);
        return MapSurface(
          cameraPosition: _defaultCamera,
          routePreview: routePreview,
          overlayTitle: _overlayTitle(context, state),
          overlayCollapsedMessage: _overlayMessage(context, state),
          overlayExpandedContent: _overlayContent(context, state),
        );
      },
    );
  }

  String _overlayTitle(BuildContext context, DriverTripState state) {
    final l10n = context.l10n;
    switch (state.status) {
      case DriverTripStatus.loading:
        return l10n.loadingTripsTitle;
      case DriverTripStatus.error:
        return l10n.errorTripsTitle;
      case DriverTripStatus.empty:
        return l10n.emptyIncomingTripsTitle;
      case DriverTripStatus.ready:
        return l10n.driverIncomingTripsTitle;
    }
  }

  String _overlayMessage(BuildContext context, DriverTripState state) {
    final l10n = context.l10n;
    switch (state.status) {
      case DriverTripStatus.loading:
        return l10n.loadingTripsMessage;
      case DriverTripStatus.error:
        return l10n.errorTripsMessage;
      case DriverTripStatus.empty:
        return l10n.emptyIncomingTripsMessage;
      case DriverTripStatus.ready:
        return l10n.driverIncomingTripsCount(state.trips.length);
    }
  }

  Widget _overlayContent(BuildContext context, DriverTripState state) {
    final l10n = context.l10n;
    switch (state.status) {
      case DriverTripStatus.loading:
        return AppStateView(
          variant: AppStateViewVariant.loading,
          title: l10n.loadingTripsTitle,
          message: l10n.loadingTripsMessage,
        );
      case DriverTripStatus.error:
        return AppStateView(
          variant: AppStateViewVariant.error,
          title: l10n.errorTripsTitle,
          message: l10n.errorTripsMessage,
          action: AppButton(
            label: l10n.retryAction,
            onPressed: state.driverId == null
                ? null
                : () => context
                    .read<DriverTripCubit>()
                    .start(driverId: state.driverId!),
            variant: AppButtonVariant.secondary,
          ),
        );
      case DriverTripStatus.empty:
        return AppStateView(
          variant: AppStateViewVariant.empty,
          title: l10n.emptyIncomingTripsTitle,
          message: l10n.emptyIncomingTripsMessage,
        );
      case DriverTripStatus.ready:
        return Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.driverIncomingTripsTitle,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: AppSpacing.md),
              ...state.trips.map(
                (trip) => Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.md),
                  child: _TripRequestCard(trip: trip),
                ),
              ),
            ],
          ),
        );
    }
  }

  MapSurfaceRoutePreview _buildRoutePreview(
    BuildContext context,
    List<Trip> trips,
  ) {
    final l10n = context.l10n;
    final trip = trips.isNotEmpty ? trips.first : null;
    final pickup =
        trip?.pickup ?? const GeoPoint(latitude: 38.7223, longitude: -9.1393);
    final destination =
        trip?.dropoff ?? const GeoPoint(latitude: 38.7369, longitude: -9.1427);
    return MapSurfaceRoutePreview(
      pickupTitle: l10n.pickupLabel,
      pickupValue: _coordinateLabel(context, pickup),
      destinationTitle: l10n.destinationLabel,
      destinationValue: _coordinateLabel(context, destination),
      etaTitle: l10n.tripEtaLabel,
      etaValue: l10n.durationMinutesValue(10),
      pathPoints: const [
        Offset(0.15, 0.2),
        Offset(0.4, 0.35),
        Offset(0.65, 0.6),
        Offset(0.85, 0.78),
      ],
    );
  }

  String _coordinateLabel(BuildContext context, GeoPoint point) {
    final latitude = formatDecimal(context, point.latitude, 4);
    final longitude = formatDecimal(context, point.longitude, 4);
    return '$latitude, $longitude';
  }
}

class _TripRequestCard extends StatelessWidget {
  const _TripRequestCard({required this.trip});

  final Trip trip;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final pickupLatitude = formatDecimal(context, trip.pickup.latitude, 4);
    final pickupLongitude = formatDecimal(context, trip.pickup.longitude, 4);
    final dropoffLatitude = formatDecimal(context, trip.dropoff.latitude, 4);
    final dropoffLongitude = formatDecimal(context, trip.dropoff.longitude, 4);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.driverTripRequestTitle,
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            l10n.driverTripRequestRoute(
              pickupLatitude,
              pickupLongitude,
              dropoffLatitude,
              dropoffLongitude,
            ),
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  label: l10n.ctaAcceptTrip,
                  onPressed: () => context
                      .read<DriverTripCubit>()
                      .respondToTrip(trip.id, DriverResponse.accept),
                  isFullWidth: true,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: AppButton(
                  label: l10n.ctaDeclineTrip,
                  onPressed: () => context
                      .read<DriverTripCubit>()
                      .respondToTrip(trip.id, DriverResponse.decline),
                  isFullWidth: true,
                  variant: AppButtonVariant.secondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

enum DriverTripStatus { loading, empty, ready, error }

class DriverTripState {
  const DriverTripState({
    required this.status,
    this.trips = const [],
    this.driverId,
  });

  final DriverTripStatus status;
  final List<Trip> trips;
  final String? driverId;

  DriverTripState copyWith({
    DriverTripStatus? status,
    List<Trip>? trips,
    String? driverId,
  }) {
    return DriverTripState(
      status: status ?? this.status,
      trips: trips ?? this.trips,
      driverId: driverId ?? this.driverId,
    );
  }
}

class DriverTripCubit extends Cubit<DriverTripState> {
  DriverTripCubit({
    required WatchDriverInboxUseCase watchDriverInboxUseCase,
    required DriverRespondToTripUseCase driverRespondToTripUseCase,
  })  : _watchDriverInboxUseCase = watchDriverInboxUseCase,
        _driverRespondToTripUseCase = driverRespondToTripUseCase,
        super(const DriverTripState(status: DriverTripStatus.loading));

  final WatchDriverInboxUseCase _watchDriverInboxUseCase;
  final DriverRespondToTripUseCase _driverRespondToTripUseCase;
  StreamSubscription<List<Trip>>? _subscription;

  Future<void> start({required String driverId}) async {
    log('DriverTripCubit: starting inbox for driverId=$driverId.',
        name: 'DriverTripCubit');
    emit(DriverTripState(status: DriverTripStatus.loading, driverId: driverId));
    await _subscription?.cancel();
    _subscription = _watchDriverInboxUseCase.execute(driverId).listen(
      (trips) {
        if (trips.isEmpty) {
          emit(
            DriverTripState(
              status: DriverTripStatus.empty,
              driverId: driverId,
            ),
          );
          return;
        }
        emit(
          DriverTripState(
            status: DriverTripStatus.ready,
            trips: trips,
            driverId: driverId,
          ),
        );
      },
      onError: (error, stackTrace) {
        log(
          'DriverTripCubit: inbox failed.',
          name: 'DriverTripCubit',
          error: error,
          stackTrace: stackTrace,
        );
        emit(
          DriverTripState(
            status: DriverTripStatus.error,
            driverId: driverId,
          ),
        );
      },
    );
  }

  Future<void> respondToTrip(String tripId, DriverResponse response) async {
    log(
      'DriverTripCubit: responding to tripId=$tripId response=${response.name}.',
      name: 'DriverTripCubit',
    );
    try {
      await _driverRespondToTripUseCase.execute(
        DriverRespondToTripRequest(tripId: tripId, response: response),
      );
    } catch (error, stackTrace) {
      log(
        'DriverTripCubit: failed to respond.',
        name: 'DriverTripCubit',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
