import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../../app/l10n/app_localizations_ext.dart';
import '../../../../app/l10n/number_formatters.dart';
import '../../../../app/theme/spacing.dart';
import '../../../../app/widgets/app_button.dart';
import '../../../../app/widgets/app_state_view.dart';
import '../../domain/entities/map_availability_reason.dart';
import '../../domain/entities/driver_location.dart';
import '../../domain/use_cases/get_map_availability.dart';
import '../../domain/use_cases/load_available_drivers.dart';
import '../../../../app/di/injection.dart';
import '../widgets/map_surface.dart';

class ClientRequestRideScreen extends StatelessWidget {
  const ClientRequestRideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ClientRequestRideCubit(
        getMapAvailabilityUseCase: serviceLocator<GetMapAvailabilityUseCase>(),
        loadAvailableDriversUseCase:
            serviceLocator<LoadAvailableDriversUseCase>(),
      )..load(),
      child: const _ClientRequestRideView(),
    );
  }
}

class _ClientRequestRideView extends StatelessWidget {
  const _ClientRequestRideView();

  static const CameraPosition _defaultCamera = CameraPosition(
    target: LatLng(38.7223, -9.1393),
    zoom: 12,
  );

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ClientRequestRideCubit, ClientRequestRideState>(
      builder: (context, state) {
        final markers = state.drivers
            .map(
              (driver) => Marker(
                markerId: MarkerId(driver.id),
                position: LatLng(driver.latitude, driver.longitude),
                infoWindow: InfoWindow(title: driver.name),
              ),
            )
            .toSet();
        final routePreview = _buildRoutePreview(context);

        return MapSurface(
          cameraPosition: _defaultCamera,
          markers: markers,
          mapAvailable: state.failureReason == null,
          routePreview: routePreview,
          overlayTitle: _overlayTitle(context, state),
          overlayCollapsedMessage: _overlayMessage(context, state),
          overlayExpandedContent: _overlayContent(context, state),
        );
      },
    );
  }

  String _overlayTitle(
    BuildContext context,
    ClientRequestRideState state,
  ) {
    final l10n = context.l10n;
    switch (state.status) {
      case ClientRequestRideStatus.loading:
        return l10n.loadingMapTitle;
      case ClientRequestRideStatus.error:
        return l10n.errorMapTitle;
      case ClientRequestRideStatus.empty:
        return l10n.emptyDriversTitle;
      case ClientRequestRideStatus.ready:
        return l10n.clientRideReadyTitle;
    }
  }

  String _overlayMessage(
    BuildContext context,
    ClientRequestRideState state,
  ) {
    final l10n = context.l10n;
    switch (state.status) {
      case ClientRequestRideStatus.loading:
        return l10n.loadingMapMessage;
      case ClientRequestRideStatus.error:
        return _mapErrorMessage(context, state.failureReason);
      case ClientRequestRideStatus.empty:
        return l10n.emptyDriversMessage;
      case ClientRequestRideStatus.ready:
        return l10n.clientDriversAvailableCount(state.drivers.length);
    }
  }

  Widget _overlayContent(
    BuildContext context,
    ClientRequestRideState state,
  ) {
    final l10n = context.l10n;
    switch (state.status) {
      case ClientRequestRideStatus.loading:
        return AppStateView(
          variant: AppStateViewVariant.loading,
          title: l10n.loadingMapTitle,
          message: l10n.loadingMapMessage,
        );
      case ClientRequestRideStatus.error:
        return AppStateView(
          variant: AppStateViewVariant.error,
          title: l10n.errorMapTitle,
          message: _mapErrorMessage(context, state.failureReason),
          action: AppButton(
            label: l10n.retryAction,
            onPressed: () => context.read<ClientRequestRideCubit>().load(),
            variant: AppButtonVariant.secondary,
          ),
        );
      case ClientRequestRideStatus.empty:
        return AppStateView(
          variant: AppStateViewVariant.empty,
          title: l10n.emptyDriversTitle,
          message: l10n.emptyDriversMessage,
          action: AppButton(
            label: l10n.retryAction,
            onPressed: () => context.read<ClientRequestRideCubit>().load(),
            variant: AppButtonVariant.secondary,
          ),
        );
      case ClientRequestRideStatus.ready:
        return Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.clientRideReadyTitle,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                l10n.clientRideReadyMessage,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.md),
              AppButton(
                label: l10n.ctaRequestRide,
                onPressed: null,
                isFullWidth: true,
              ),
            ],
          ),
        );
    }
  }

  MapSurfaceRoutePreview _buildRoutePreview(BuildContext context) {
    final l10n = context.l10n;
    const pickup = LatLng(38.7223, -9.1393);
    const destination = LatLng(38.7369, -9.1427);
    return MapSurfaceRoutePreview(
      pickupTitle: l10n.pickupLabel,
      pickupValue: _coordinateLabel(context, pickup),
      destinationTitle: l10n.destinationLabel,
      destinationValue: _coordinateLabel(context, destination),
      etaTitle: l10n.tripEtaLabel,
      etaValue: l10n.durationMinutesValue(12),
      pathPoints: const [
        Offset(0.1, 0.2),
        Offset(0.35, 0.35),
        Offset(0.6, 0.5),
        Offset(0.85, 0.75),
      ],
    );
  }

  String _coordinateLabel(BuildContext context, LatLng point) {
    final latitude = formatDecimal(context, point.latitude, 4);
    final longitude = formatDecimal(context, point.longitude, 4);
    return '$latitude, $longitude';
  }

  String _mapErrorMessage(
    BuildContext context,
    MapAvailabilityReason? reason,
  ) {
    final l10n = context.l10n;
    switch (reason) {
      case MapAvailabilityReason.mapsDisabled:
        return l10n.mapDisabledMessage;
      case MapAvailabilityReason.mapsUnavailableWeb:
        return l10n.mapUnavailableWebMessage;
      case MapAvailabilityReason.missingApiKey:
        return l10n.mapMissingApiKeyMessage;
      case MapAvailabilityReason.platformUnavailable:
        return l10n.mapPlatformUnavailableMessage;
      case MapAvailabilityReason.platformError:
        return l10n.mapPlatformErrorMessage;
      case MapAvailabilityReason.unknown:
      case null:
        return l10n.mapUnavailableMessage;
    }
  }
}

enum ClientRequestRideStatus { loading, error, empty, ready }

class ClientRequestRideState {
  const ClientRequestRideState({
    required this.status,
    this.failureReason,
    this.drivers = const [],
  });

  final ClientRequestRideStatus status;
  final MapAvailabilityReason? failureReason;
  final List<DriverLocation> drivers;

  ClientRequestRideState copyWith({
    ClientRequestRideStatus? status,
    MapAvailabilityReason? failureReason,
    List<DriverLocation>? drivers,
  }) {
    return ClientRequestRideState(
      status: status ?? this.status,
      failureReason: failureReason ?? this.failureReason,
      drivers: drivers ?? this.drivers,
    );
  }
}

class ClientRequestRideCubit extends Cubit<ClientRequestRideState> {
  ClientRequestRideCubit({
    required GetMapAvailabilityUseCase getMapAvailabilityUseCase,
    required LoadAvailableDriversUseCase loadAvailableDriversUseCase,
  })  : _getMapAvailabilityUseCase = getMapAvailabilityUseCase,
        _loadAvailableDriversUseCase = loadAvailableDriversUseCase,
        super(const ClientRequestRideState(status: ClientRequestRideStatus.loading));

  final GetMapAvailabilityUseCase _getMapAvailabilityUseCase;
  final LoadAvailableDriversUseCase _loadAvailableDriversUseCase;

  Future<void> load() async {
    log('ClientRequestRideCubit: loading map state.',
        name: 'ClientRequestRideCubit');
    emit(const ClientRequestRideState(status: ClientRequestRideStatus.loading));
    try {
      final availability = await _getMapAvailabilityUseCase.call();
      if (!availability.isAvailable) {
        log('ClientRequestRideCubit: map unavailable.',
            name: 'ClientRequestRideCubit');
        emit(
          ClientRequestRideState(
            status: ClientRequestRideStatus.error,
            failureReason: availability.reason,
          ),
        );
        return;
      }
      final drivers = await _loadAvailableDriversUseCase.call();
      if (drivers.isEmpty) {
        log('ClientRequestRideCubit: no drivers available.',
            name: 'ClientRequestRideCubit');
        emit(
          const ClientRequestRideState(status: ClientRequestRideStatus.empty),
        );
        return;
      }
      emit(
        ClientRequestRideState(
          status: ClientRequestRideStatus.ready,
          drivers: drivers,
        ),
      );
    } catch (error, stackTrace) {
      log(
        'ClientRequestRideCubit: failed to load.',
        name: 'ClientRequestRideCubit',
        error: error,
        stackTrace: stackTrace,
      );
      emit(
        const ClientRequestRideState(status: ClientRequestRideStatus.error),
      );
    }
  }
}
