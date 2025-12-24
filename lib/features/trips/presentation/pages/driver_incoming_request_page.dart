import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../../app/di/injection.dart';
import '../../../../app/l10n/app_localizations_ext.dart';
import '../../../../app/l10n/map_availability_messages.dart';
import '../../../../app/l10n/number_formatters.dart';
import '../../../../app/theme/spacing.dart';
import '../../../../app/theme/typography.dart';
import '../../../../app/widgets/app_banner.dart';
import '../../../../app/widgets/app_button.dart';
import '../../../../app/widgets/app_card.dart';
import '../../../../app/widgets/app_list_tile.dart';
import '../../../../app/widgets/app_loading_indicator.dart';
import '../../../auth/domain/use_cases/get_current_user.dart';
import '../../../map/domain/use_cases/get_map_availability.dart';
import '../../../map/presentation/bloc/map_availability_cubit.dart';
import '../../../map/presentation/bloc/map_availability_state.dart';
import '../../../map/presentation/widgets/map_view.dart';
import '../../domain/entities/lat_lng.dart';
import '../../domain/entities/trip.dart';
import '../../domain/usecases/update_trip_status.dart';
import '../../domain/usecases/watch_driver_requests.dart';
import '../bloc/driver_requests_cubit.dart';
import '../bloc/driver_requests_failure_reason.dart';
import '../bloc/driver_requests_state.dart';

class DriverIncomingRequestPage extends StatefulWidget {
  const DriverIncomingRequestPage({super.key});

  @override
  State<DriverIncomingRequestPage> createState() =>
      _DriverIncomingRequestPageState();
}

class _DriverIncomingRequestPageState extends State<DriverIncomingRequestPage> {
  late final String _driverId;
  String? _driverName;
  bool _didSetDefaultName = false;

  @override
  void initState() {
    super.initState();
    final account = serviceLocator<GetCurrentUserUseCase>().execute();
    _driverId =
        account?.id ??
        'driver-session-${DateTime.now().millisecondsSinceEpoch}';
    _driverName = account?.name;
    if (account == null) {
      debugPrint(
        'DriverIncomingRequestPage: no authenticated user, '
        'using session id $_driverId.',
      );
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_driverName == null && !_didSetDefaultName) {
      _driverName = context.l10n.defaultDriverName;
      _didSetDefaultName = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => MapAvailabilityCubit(
            useCase: serviceLocator<GetMapAvailabilityUseCase>(),
          )..loadAvailability(),
        ),
        BlocProvider(
          create: (_) => DriverRequestsCubit(
            watchDriverRequestsUseCase:
                serviceLocator<WatchDriverRequestsUseCase>(),
            updateTripStatusUseCase: serviceLocator<UpdateTripStatusUseCase>(),
          )..initialize(_driverId),
        ),
      ],
      child: _DriverIncomingRequestView(
        driverName: _driverName ?? context.l10n.defaultDriverName,
      ),
    );
  }
}

class _DriverIncomingRequestView extends StatelessWidget {
  const _DriverIncomingRequestView({required this.driverName});

  final String driverName;

  @override
  Widget build(BuildContext context) {
    return BlocListener<DriverRequestsCubit, DriverRequestsState>(
      listener: (context, state) {
        if (state.failureReason != null &&
            state.status == DriverRequestsStatus.failure) {
          log(
            'DriverIncomingRequestPage: ${state.failureReason}.',
            name: 'DriverIncomingRequestPage',
          );
        }
      },
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.l10n.incomingRequestsTitle,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              context.l10n.incomingRequestsSubtitle(driverName),
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: AppSpacing.lg),
            Expanded(
              child: Row(
                children: [
                  Expanded(flex: 2, child: _RequestsListCard()),
                  const SizedBox(width: AppSpacing.lg),
                  Expanded(flex: 3, child: _RequestDetailCard()),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RequestsListCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  context.l10n.requestsTitle,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
            ),
          const Divider(height: 1),
          Expanded(
            child: BlocBuilder<DriverRequestsCubit, DriverRequestsState>(
              builder: (context, state) {
                if (state.status == DriverRequestsStatus.loading ||
                    state.status == DriverRequestsStatus.initial) {
                  return const Center(child: AppLoadingIndicator());
                }

                if (state.status == DriverRequestsStatus.failure &&
                    state.requests.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                    child: AppBanner(
                      title: context.l10n.requestsUnavailableTitle,
                      message: _requestsFailureMessage(
                        context,
                        state.failureReason,
                      ),
                      variant: AppBannerVariant.error,
                    ),
                  ),
                );
              }

              if (state.requests.isEmpty) {
                return Center(
                  child: Text(context.l10n.noIncomingRequestsMessage),
                );
              }

                return ListView.separated(
                  itemCount: state.requests.length,
                  separatorBuilder: (_, index) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final trip = state.requests[index];
                    final isSelected = trip.id == state.selectedTripId;
                    return AppListTile(
                      title: context.l10n.tripIdLabel(trip.id),
                      subtitle:
                          context.l10n.tripRouteSummary(
                            _formatLatLng(trip.pickup),
                            _formatLatLng(trip.destination),
                          ),
                      trailing: Icon(
                        isSelected
                            ? Icons.check_circle
                            : Icons.radio_button_unchecked,
                        color: isSelected
                            ? Theme.of(context).colorScheme.primary
                            : Theme.of(context).colorScheme.outlineVariant,
                      ),
                      onTap: () => context
                          .read<DriverRequestsCubit>()
                          .selectTrip(trip.id),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  String _formatLatLng(LatLngEntity location) {
    return '${location.latitude.toStringAsFixed(3)}, '
        '${location.longitude.toStringAsFixed(3)}';
  }
}

class _RequestDetailCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DriverRequestsCubit, DriverRequestsState>(
      builder: (context, state) {
        Trip? trip;
        for (final request in state.requests) {
          if (request.id == state.selectedTripId) {
            trip = request;
            break;
          }
        }

        final selectedTrip = trip;
        if (selectedTrip == null) {
          return AppCard(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Text(context.l10n.selectRequestMessage),
            ),
          );
        }

        final textTheme = Theme.of(context).textTheme;

        return AppCard(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.l10n.tripPreviewTitle,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: AppSpacing.md),
              Expanded(child: _TripMapPreview(trip: selectedTrip)),
              const SizedBox(height: AppSpacing.md),
              Text(
                context.l10n.estimatedFareValue(
                  formatCurrency(context, selectedTrip.estimatedPrice),
                ),
                style: textTheme.priceLarge,
              ),
              if (state.status == DriverRequestsStatus.failure)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.sm),
                  child: Text(
                    _requestsFailureMessage(context, state.failureReason),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: AppButton(
                      label: context.l10n.rejectTripCta,
                      variant: AppButtonVariant.secondary,
                      isLoading: state.isUpdating,
                      onPressed: state.isUpdating
                          ? null
                          : () => context
                                .read<DriverRequestsCubit>()
                                .rejectTrip(selectedTrip.id),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: AppButton(
                      label: context.l10n.acceptTripCta,
                      isLoading: state.isUpdating,
                      onPressed: state.isUpdating
                          ? null
                          : () => context
                                .read<DriverRequestsCubit>()
                                .acceptTrip(selectedTrip.id),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _TripMapPreview extends StatelessWidget {
  const _TripMapPreview({required this.trip});

  final Trip trip;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MapAvailabilityCubit, MapAvailabilityState>(
      builder: (context, availabilityState) {
        if (availabilityState.status == MapAvailabilityStatus.loading) {
          return const Center(child: AppLoadingIndicator());
        }

        if (availabilityState.status == MapAvailabilityStatus.unavailable) {
          return Center(
            child: AppBanner(
              title: context.l10n.mapUnavailableTitle,
              message: mapAvailabilityMessage(
                context,
                availabilityState.reason,
              ),
              variant: AppBannerVariant.warning,
            ),
          );
        }

        final pickup = LatLng(trip.pickup.latitude, trip.pickup.longitude);
        final destination = LatLng(
          trip.destination.latitude,
          trip.destination.longitude,
        );
        final cameraPosition = CameraPosition(
          target: _midpoint(trip.pickup, trip.destination),
          zoom: 12.5,
        );

        return MapView(
          markers: {
            Marker(
              markerId: const MarkerId('pickup'),
              position: pickup,
              infoWindow: InfoWindow(title: context.l10n.pickupLabel),
              icon: BitmapDescriptor.defaultMarkerWithHue(
                BitmapDescriptor.hueRed,
              ),
            ),
            Marker(
              markerId: const MarkerId('destination'),
              position: destination,
              infoWindow: InfoWindow(title: context.l10n.destinationLabel),
              icon: BitmapDescriptor.defaultMarkerWithHue(
                BitmapDescriptor.hueAzure,
              ),
            ),
          },
          cameraPosition: cameraPosition,
          onCameraMove: (_) {},
        );
      },
    );
  }

  LatLng _midpoint(LatLngEntity start, LatLngEntity end) {
    return LatLng(
      (start.latitude + end.latitude) / 2,
      (start.longitude + end.longitude) / 2,
    );
  }
}

String _requestsFailureMessage(
  BuildContext context,
  DriverRequestsFailureReason? reason,
) {
  final l10n = context.l10n;
  switch (reason ?? DriverRequestsFailureReason.watchFailed) {
    case DriverRequestsFailureReason.watchFailed:
      return l10n.requestsLoadFailedMessage;
    case DriverRequestsFailureReason.updateFailed:
      return l10n.requestUpdateFailedMessage;
  }
}
