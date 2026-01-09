import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../../app/di/injection.dart';
import '../../../../app/l10n/app_localizations_ext.dart';
import '../../../../app/theme/semantic/app_spacing_semantics.dart';
import '../../../../app/widgets/app_button.dart';
import '../../../../app/widgets/app_map_overlay.dart';
import '../../../../app/widgets/app_state_view.dart';
import '../../../auth/presentation/bloc/session_bloc.dart';
import '../../../auth/presentation/bloc/session_state.dart';
import '../../../profiles/domain/entities/driver_profile.dart';
import '../../../profiles/domain/use_cases/fetch_driver_profile.dart';
import '../../../profiles/domain/use_cases/update_driver_availability.dart';
import '../../domain/entities/map_availability_reason.dart';
import '../../domain/use_cases/get_map_availability.dart';
import '../widgets/map_view.dart';

class DriverAvailabilityScreen extends StatelessWidget {
  const DriverAvailabilityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => DriverAvailabilityCubit(
        getMapAvailabilityUseCase: serviceLocator<GetMapAvailabilityUseCase>(),
        fetchDriverProfileUseCase: serviceLocator<FetchDriverProfileUseCase>(),
        updateDriverAvailabilityUseCase:
            serviceLocator<UpdateDriverAvailabilityUseCase>(),
      ),
      child: const _DriverAvailabilityView(),
    );
  }
}

class _DriverAvailabilityView extends StatefulWidget {
  const _DriverAvailabilityView();

  @override
  State<_DriverAvailabilityView> createState() => _DriverAvailabilityViewState();
}

class _DriverAvailabilityViewState extends State<_DriverAvailabilityView> {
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
          .read<DriverAvailabilityCubit>()
          .load(driverId: sessionState.profile.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DriverAvailabilityCubit, DriverAvailabilityState>(
      builder: (context, state) {
        return Stack(
          children: [
            Positioned.fill(
              child: MapView(
                markers: const {},
                cameraPosition: _defaultCamera,
                myLocationEnabled: true,
              ),
            ),
            Positioned.fill(
              child: _overlayForState(context, state),
            ),
          ],
        );
      },
    );
  }

  Widget _overlayForState(
    BuildContext context,
    DriverAvailabilityState state,
  ) {
    final l10n = context.l10n;
    switch (state.status) {
      case DriverAvailabilityStatus.loading:
        return AppMapOverlay(
          child: AppStateView(
            variant: AppStateViewVariant.loading,
            title: l10n.loadingAvailabilityTitle,
            message: l10n.loadingAvailabilityMessage,
          ),
        );
      case DriverAvailabilityStatus.error:
            return AppMapOverlay(
              child: AppStateView(
                variant: AppStateViewVariant.error,
                title: l10n.errorAvailabilityTitle,
                message: _mapErrorMessage(context, state.failureReason),
                action: AppButton(
                  label: l10n.retryAction,
                  onPressed: state.driverId == null
                      ? null
                      : () => context
                          .read<DriverAvailabilityCubit>()
                          .load(driverId: state.driverId!),
                  variant: AppButtonVariant.secondary,
                ),
              ),
            );
      case DriverAvailabilityStatus.ready:
        final profile = state.profile;
        if (profile == null) {
          return AppMapOverlay(
            child: AppStateView(
              variant: AppStateViewVariant.empty,
              title: l10n.emptyDriverProfileTitle,
              message: l10n.emptyDriverProfileMessage,
            ),
          );
        }
        final isOnline = profile.availability == DriverAvailability.online;
        final ctaLabel = isOnline
            ? l10n.ctaGoOffline
            : l10n.ctaGoOnline;
        return AppMapOverlay(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacingSemantics.gap.section),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.driverAvailabilityTitle,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: AppSpacingSemantics.gap.inline),
                Text(
                  isOnline
                      ? l10n.driverAvailabilityOnlineMessage
                      : l10n.driverAvailabilityOfflineMessage,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: AppSpacingSemantics.gap.stack),
                AppButton(
                  label: ctaLabel,
                  onPressed: state.isUpdating
                      ? null
                      : () => context
                          .read<DriverAvailabilityCubit>()
                          .toggleAvailability(),
                  isFullWidth: true,
                  isLoading: state.isUpdating,
                ),
              ],
            ),
          ),
        );
    }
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

enum DriverAvailabilityStatus { loading, ready, error }

class DriverAvailabilityState {
  const DriverAvailabilityState({
    required this.status,
    this.profile,
    this.failureReason,
    this.driverId,
    this.isUpdating = false,
  });

  final DriverAvailabilityStatus status;
  final DriverProfile? profile;
  final MapAvailabilityReason? failureReason;
  final String? driverId;
  final bool isUpdating;

  DriverAvailabilityState copyWith({
    DriverAvailabilityStatus? status,
    DriverProfile? profile,
    MapAvailabilityReason? failureReason,
    String? driverId,
    bool? isUpdating,
  }) {
    return DriverAvailabilityState(
      status: status ?? this.status,
      profile: profile ?? this.profile,
      failureReason: failureReason ?? this.failureReason,
      driverId: driverId ?? this.driverId,
      isUpdating: isUpdating ?? this.isUpdating,
    );
  }
}

class DriverAvailabilityCubit extends Cubit<DriverAvailabilityState> {
  DriverAvailabilityCubit({
    required GetMapAvailabilityUseCase getMapAvailabilityUseCase,
    required FetchDriverProfileUseCase fetchDriverProfileUseCase,
    required UpdateDriverAvailabilityUseCase updateDriverAvailabilityUseCase,
  })  : _getMapAvailabilityUseCase = getMapAvailabilityUseCase,
        _fetchDriverProfileUseCase = fetchDriverProfileUseCase,
        _updateDriverAvailabilityUseCase = updateDriverAvailabilityUseCase,
        super(const DriverAvailabilityState(status: DriverAvailabilityStatus.loading));

  final GetMapAvailabilityUseCase _getMapAvailabilityUseCase;
  final FetchDriverProfileUseCase _fetchDriverProfileUseCase;
  final UpdateDriverAvailabilityUseCase _updateDriverAvailabilityUseCase;

  Future<void> load({required String driverId}) async {
    log('DriverAvailabilityCubit: loading availability.',
        name: 'DriverAvailabilityCubit');
    emit(
      DriverAvailabilityState(
        status: DriverAvailabilityStatus.loading,
        driverId: driverId,
      ),
    );
    try {
      final availability = await _getMapAvailabilityUseCase.call();
      if (!availability.isAvailable) {
        emit(
          DriverAvailabilityState(
            status: DriverAvailabilityStatus.error,
            failureReason: availability.reason,
            driverId: driverId,
          ),
        );
        return;
      }
      final profile = await _fetchDriverProfileUseCase.execute(driverId);
      emit(
        DriverAvailabilityState(
          status: DriverAvailabilityStatus.ready,
          profile: profile,
          driverId: driverId,
        ),
      );
    } catch (error, stackTrace) {
      log(
        'DriverAvailabilityCubit: failed to load.',
        name: 'DriverAvailabilityCubit',
        error: error,
        stackTrace: stackTrace,
      );
      emit(
        DriverAvailabilityState(
          status: DriverAvailabilityStatus.error,
          driverId: driverId,
        ),
      );
    }
  }

  Future<void> toggleAvailability() async {
    final profile = state.profile;
    final driverId = state.driverId;
    if (profile == null || driverId == null) {
      return;
    }
    final nextAvailability = profile.availability == DriverAvailability.online
        ? DriverAvailability.offline
        : DriverAvailability.online;
    emit(state.copyWith(isUpdating: true));
    try {
      final updated = await _updateDriverAvailabilityUseCase.execute(
        driverId: driverId,
        availability: nextAvailability,
      );
      emit(
        state.copyWith(
          profile: updated,
          isUpdating: false,
          status: DriverAvailabilityStatus.ready,
        ),
      );
    } catch (error, stackTrace) {
      log(
        'DriverAvailabilityCubit: failed to update availability.',
        name: 'DriverAvailabilityCubit',
        error: error,
        stackTrace: stackTrace,
      );
      emit(state.copyWith(isUpdating: false));
    }
  }
}
