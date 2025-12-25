import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../../app/di/injection.dart';
import '../../../../app/l10n/app_localizations_ext.dart';
import '../../../../app/l10n/map_availability_messages.dart';
import '../../../../app/l10n/number_formatters.dart';
import '../../../../app/router/app_role.dart';
import '../../../../app/router/routes.dart';
import '../../../../app/theme/radius.dart';
import '../../../../app/theme/sheet_sizes.dart';
import '../../../../app/theme/spacing.dart';
import '../../../../app/widgets/app_banner.dart';
import '../../../../app/widgets/app_account_sheet.dart';
import '../../../../app/widgets/app_button.dart';
import '../../../../app/widgets/app_card.dart';
import '../../../../app/widgets/app_list_tile.dart';
import '../../../../app/widgets/app_loading_indicator.dart';
import '../../../../app/widgets/app_text_field.dart';
import '../../../auth/domain/use_cases/get_current_user.dart';
import '../../../auth/domain/use_cases/sign_out.dart';
import '../../domain/entities/driver.dart';
import '../../../location/presentation/cubit/location_permission_cubit.dart';
import '../../../location/presentation/cubit/location_permission_failure_reason.dart';
import '../../../location/presentation/cubit/location_permission_state.dart';
import '../../../map/domain/use_cases/get_map_availability.dart';
import '../../../map/presentation/bloc/map_availability_cubit.dart';
import '../../../map/presentation/bloc/map_availability_state.dart';
import '../../../map/presentation/styles/map_style.dart';
import '../../../map/presentation/styles/map_visual_style.dart';
import '../../../map/presentation/widgets/map_view.dart';
import '../../../trips/domain/entities/destination_suggestion.dart';
import '../../../trips/domain/entities/ride_option.dart';
import '../../../trips/presentation/cubit/destination_suggestions_cubit.dart';
import '../../../trips/presentation/cubit/destination_suggestions_state.dart';
import '../../../trips/presentation/cubit/ride_options_cubit.dart';
import '../../../trips/presentation/cubit/ride_options_state.dart';
import '../../../trips/presentation/pages/trip_request_page.dart';
import '../bloc/drivers_bloc.dart';
import '../bloc/drivers_event.dart';
import '../bloc/drivers_failure_reason.dart';
import '../bloc/drivers_state.dart';

class ClientHomePage extends StatefulWidget {
  const ClientHomePage({super.key});

  @override
  State<ClientHomePage> createState() => _ClientHomePageState();
}

class _ClientHomePageState extends State<ClientHomePage> {
  late final String _clientId;
  String? _clientName;
  bool _didSetDefaultName = false;

  @override
  void initState() {
    super.initState();
    final account = serviceLocator<GetCurrentUserUseCase>().execute();
    _clientId = account?.id ??
        'client-session-${DateTime.now().millisecondsSinceEpoch}';
    _clientName = account?.name;
    if (account == null) {
      debugPrint(
        'ClientHomePage: no authenticated user, using session id $_clientId.',
      );
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_clientName == null && !_didSetDefaultName) {
      _clientName = context.l10n.defaultClientName;
      _didSetDefaultName = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => serviceLocator<DriversBloc>()
            ..add(const DriversStarted()),
        ),
        BlocProvider(
          create: (_) => MapAvailabilityCubit(
            useCase: serviceLocator<GetMapAvailabilityUseCase>(),
          )..loadAvailability(),
        ),
        BlocProvider(
          create: (_) => serviceLocator<LocationPermissionCubit>()
            ..initialize(),
        ),
        BlocProvider(
          create: (_) => serviceLocator<DestinationSuggestionsCubit>()..load(),
        ),
        BlocProvider(
          create: (_) => serviceLocator<RideOptionsCubit>()..load(),
        ),
      ],
      child: _ClientHomeView(
        clientId: _clientId,
        clientName: _clientName ?? context.l10n.defaultClientName,
      ),
    );
  }
}

class _ClientHomeView extends StatelessWidget {
  const _ClientHomeView({
    required this.clientId,
    required this.clientName,
  });

  final String clientId;
  final String clientName;

  static const CameraPosition _initialCameraPosition = CameraPosition(
    target: LatLng(37.7749, -122.4194),
    zoom: 12.5,
  );

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        BlocBuilder<LocationPermissionCubit, LocationPermissionState>(
          builder: (context, permissionState) {
            return BlocBuilder<MapAvailabilityCubit, MapAvailabilityState>(
              builder: (context, availabilityState) {
                if (availabilityState.status ==
                    MapAvailabilityStatus.loading) {
                  return const Center(child: AppLoadingIndicator());
                }

                if (availabilityState.status ==
                    MapAvailabilityStatus.unavailable) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: AppBanner(
                        title: context.l10n.mapUnavailableTitle,
                        message: mapAvailabilityMessage(
                          context,
                          availabilityState.reason,
                        ),
                        variant: AppBannerVariant.warning,
                      ),
                    ),
                  );
                }

                return BlocBuilder<DriversBloc, DriversState>(
                  builder: (context, driversState) {
                    final markers = _buildMarkers(
                      context,
                      driversState,
                    );
                    final myLocationEnabled =
                        permissionState.status ==
                            LocationPermissionStatusType.granted;

                    return MapView(
                      markers: markers,
                      cameraPosition: _initialCameraPosition,
                      myLocationEnabled: myLocationEnabled,
                      onCameraMove: (_) {},
                      mapStyle: MapStyle.premium,
                    );
                  },
                );
              },
            );
          },
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: BlocBuilder<LocationPermissionCubit,
                LocationPermissionState>(
              builder: (context, permissionState) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _ClientHeaderCard(
                      clientName: clientName,
                      onProfileTap: () => _openAccountSheet(
                        context,
                        clientName,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    if (_buildPermissionBanner(context, permissionState)
                        case final banner?)
                      banner,
                  ],
                );
              },
            ),
          ),
        ),
        Align(
          alignment: Alignment.bottomCenter,
          child: _TripRequestBottomSheet(
            clientId: clientId,
            clientName: clientName,
          ),
        ),
      ],
    );
  }

  Set<Marker> _buildMarkers(BuildContext context, DriversState state) {
    final selectedDriverId = state.selectedDriverId;
    return state.drivers
        .map(
          (driver) {
            final location = state.liveLocations[driver.id];
            if (location == null) {
              return null;
            }
            final isSelected = driver.id == selectedDriverId;
            return MapVisualStyle.driverMarker(
              id: driver.id,
              position: LatLng(location.latitude, location.longitude),
              label: driver.name,
              snippet: '${driver.vehicleModel} • ${driver.vehiclePlate}',
              isHighlighted: isSelected,
              onTap: () {
                _selectDriver(context, driver.id);
              },
            );
          },
        )
        .whereType<Marker>()
        .toSet();
  }

  Widget? _buildPermissionBanner(
    BuildContext context,
    LocationPermissionState state,
  ) {
    switch (state.status) {
      case LocationPermissionStatusType.denied:
        return AppBanner(
          title: context.l10n.locationAccessNeededTitle,
          message: context.l10n.locationAccessNeededMessage,
          variant: AppBannerVariant.warning,
          action: AppButton(
            label: context.l10n.allowAction,
            variant: AppButtonVariant.secondary,
            onPressed: () =>
                context.read<LocationPermissionCubit>().requestPermission(),
          ),
        );
      case LocationPermissionStatusType.permanentlyDenied:
        return AppBanner(
          title: context.l10n.locationBlockedTitle,
          message: context.l10n.locationBlockedMessage,
          variant: AppBannerVariant.error,
          action: AppButton(
            label: context.l10n.openSettingsAction,
            variant: AppButtonVariant.secondary,
            onPressed: () =>
                context.read<LocationPermissionCubit>().openSettings(),
          ),
        );
      case LocationPermissionStatusType.failure:
        return AppBanner(
          title: context.l10n.locationUnavailableTitle,
          message: _locationFailureMessage(context, state.failureReason),
          variant: AppBannerVariant.error,
        );
      case LocationPermissionStatusType.requesting:
      case LocationPermissionStatusType.granted:
      case LocationPermissionStatusType.initial:
        return null;
    }
  }
}

class _ClientHeaderCard extends StatelessWidget {
  const _ClientHeaderCard({
    required this.clientName,
    required this.onProfileTap,
  });

  final String clientName;
  final VoidCallback onProfileTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      margin: EdgeInsets.zero,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.clientHomeGreeting(clientName),
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  context.l10n.clientHomeSubtitle,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    Icon(
                      Icons.place_outlined,
                      size: 18,
                      color: colorScheme.primary,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Text(
                      context.l10n.clientHomeServiceArea,
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onProfileTap,
            icon: const Icon(Icons.person_outline),
            tooltip: context.l10n.accountAction,
          ),
        ],
      ),
    );
  }
}

class _TripRequestBottomSheet extends StatefulWidget {
  const _TripRequestBottomSheet({
    required this.clientId,
    required this.clientName,
  });

  final String clientId;
  final String clientName;

  @override
  State<_TripRequestBottomSheet> createState() =>
      _TripRequestBottomSheetState();
}

class _TripRequestBottomSheetState extends State<_TripRequestBottomSheet> {
  final TextEditingController _pickupController = TextEditingController();
  final TextEditingController _destinationController =
      TextEditingController();
  final DraggableScrollableController _sheetController =
      DraggableScrollableController();
  bool _isSearchExpanded = false;
  RideOptionType? _selectedRideOption;

  @override
  void dispose() {
    _pickupController.dispose();
    _destinationController.dispose();
    _sheetController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<RideOptionsCubit, RideOptionsState>(
      listener: (context, state) {
        if (state.status == RideOptionsStatus.success &&
            state.options.isNotEmpty &&
            _selectedRideOption == null) {
          setState(() {
            _selectedRideOption = state.options.first.type;
          });
          debugPrint(
            'ClientHomePage: default ride option set to '
            '${state.options.first.type}.',
          );
        }
      },
      child: DraggableScrollableSheet(
        controller: _sheetController,
        initialChildSize: AppSheetSizes.peek,
        minChildSize: AppSheetSizes.peek,
        maxChildSize: AppSheetSizes.full,
        builder: (context, controller) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: AppCard(
              padding: EdgeInsets.zero,
              child: CustomScrollView(
                controller: controller,
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Center(
                            child: Container(
                              width: 48,
                              height: 4,
                              decoration: BoxDecoration(
                                color: Theme.of(context)
                                    .colorScheme
                                    .outlineVariant,
                                borderRadius: BorderRadius.circular(999),
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Text(
                            context.l10n.clientHomeRequestSheetTitle,
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          AnimatedCrossFade(
                            duration: const Duration(milliseconds: 200),
                            crossFadeState: _isSearchExpanded
                                ? CrossFadeState.showSecond
                                : CrossFadeState.showFirst,
                            firstChild: _CompactSearchCard(
                              pickupLabel: _pickupController.text.isEmpty
                                  ? context.l10n.pickupInputHint
                                  : _pickupController.text,
                              destinationLabel:
                                  _destinationController.text.isEmpty
                                      ? context
                                          .l10n
                                          .clientHomeCompactSearchPlaceholder
                                      : _destinationController.text,
                              onTap: _expandSearch,
                            ),
                            secondChild: _ExpandedSearchFields(
                              pickupController: _pickupController,
                              destinationController: _destinationController,
                              onDestinationChanged: (value) {
                                setState(() {});
                                if (value.isNotEmpty) {
                                  debugPrint(
                                    'ClientHomePage: destination input updated.',
                                  );
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.lg,
                      ),
                      child: _DestinationSuggestionsSection(
                        onSuggestionSelected: _applySuggestion,
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: _RideOptionsSection(
                        selectedRideOption: _selectedRideOption,
                        onOptionSelected: (option) {
                          setState(() {
                            _selectedRideOption = option.type;
                          });
                          debugPrint(
                            'ClientHomePage: ride option selected '
                            '${option.type}.',
                          );
                        },
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: BlocBuilder<DriversBloc, DriversState>(
                        builder: (context, state) {
                          if (state.status == DriversStatus.loading ||
                              state.status == DriversStatus.initial) {
                            return const Center(
                              child: AppLoadingIndicator(),
                            );
                          }

                          if (state.status == DriversStatus.failure) {
                            return AppBanner(
                              title: context.l10n.driversUnavailableTitle,
                              message: _driversFailureMessage(
                                context,
                                state.failureReason,
                              ),
                              variant: AppBannerVariant.error,
                            );
                          }

                          final selectedDriver =
                              _resolveSelectedDriver(state);
                          final selectedLocation = selectedDriver == null
                              ? null
                              : state.liveLocations[selectedDriver.id];
                          final canRequest =
                              selectedDriver != null &&
                              _destinationLabel != null &&
                              _selectedRideOption != null;

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              if (selectedDriver == null)
                                Padding(
                                  padding: const EdgeInsets.only(
                                    bottom: AppSpacing.sm,
                                  ),
                                  child: Text(
                                    context.l10n.noDriversAvailable,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall
                                        ?.copyWith(
                                          color: Theme.of(context)
                                              .colorScheme
                                              .onSurfaceVariant,
                                        ),
                                  ),
                                )
                              else if (state.selectedDriverId != null)
                                Padding(
                                  padding: const EdgeInsets.only(
                                    bottom: AppSpacing.sm,
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.check_circle,
                                        color: Theme.of(context)
                                            .colorScheme
                                            .primary,
                                      ),
                                      const SizedBox(width: AppSpacing.sm),
                                      Text(
                                        context.l10n.driverSelectedLabel,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall
                                            ?.copyWith(
                                              color: Theme.of(context)
                                                  .colorScheme
                                                  .onSurfaceVariant,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                              AppButton(
                                label: context.l10n.requestTripCta,
                                size: AppButtonSize.lg,
                                isFullWidth: true,
                                onPressed: canRequest
                                    ? () {
                                        debugPrint(
                                          'ClientHomePage: requesting trip '
                                          'driverId=${selectedDriver.id}, '
                                          'rideOption=$_selectedRideOption.',
                                        );
                                        Navigator.of(context).push(
                                          MaterialPageRoute(
                                            builder: (_) => TripRequestPage(
                                              clientId: widget.clientId,
                                              clientName: widget.clientName,
                                              driver: selectedDriver,
                                              driverLocation:
                                                  selectedLocation,
                                              destinationLabel:
                                                  _destinationLabel,
                                            ),
                                          ),
                                        );
                                      }
                                    : null,
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _expandSearch() {
    if (_isSearchExpanded) {
      return;
    }
    setState(() {
      _isSearchExpanded = true;
    });
    _sheetController.animateTo(
      AppSheetSizes.half,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
    );
  }

  void _applySuggestion(DestinationSuggestion suggestion) {
    final label = _suggestionLabel(context, suggestion.type);
    setState(() {
      _destinationController.text = label;
    });
    debugPrint('ClientHomePage: suggestion selected ${suggestion.id}.');
  }

  String? get _destinationLabel {
    final trimmed = _destinationController.text.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  Driver? _resolveSelectedDriver(DriversState state) {
    if (state.drivers.isEmpty) {
      return null;
    }
    final selectedDriverId = state.selectedDriverId;
    if (selectedDriverId != null) {
      return state.drivers.firstWhere(
        (driver) => driver.id == selectedDriverId,
        orElse: () => state.drivers.first,
      );
    }
    debugPrint('ClientHomePage: using first available driver.');
    return state.drivers.first;
  }
}

class _CompactSearchCard extends StatelessWidget {
  const _CompactSearchCard({
    required this.pickupLabel,
    required this.destinationLabel,
    required this.onTap,
  });

  final String pickupLabel;
  final String destinationLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return AppCard(
      margin: EdgeInsets.zero,
      onTap: onTap,
      child: Column(
        children: [
          Row(
            children: [
              Icon(
                Icons.my_location_outlined,
                color: colorScheme.primary,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  pickupLabel,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
              Icon(
                Icons.keyboard_arrow_up,
                color: colorScheme.outline,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Icon(
                Icons.search,
                color: colorScheme.primary,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  destinationLabel,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ExpandedSearchFields extends StatelessWidget {
  const _ExpandedSearchFields({
    required this.pickupController,
    required this.destinationController,
    required this.onDestinationChanged,
  });

  final TextEditingController pickupController;
  final TextEditingController destinationController;
  final ValueChanged<String> onDestinationChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        AppTextField(
          controller: pickupController,
          labelText: context.l10n.pickupLabel,
          hintText: context.l10n.pickupInputHint,
          prefixIcon: const Icon(Icons.my_location_outlined),
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(height: AppSpacing.sm),
        AppTextField(
          controller: destinationController,
          labelText: context.l10n.destinationInputLabel,
          hintText: context.l10n.destinationInputHint,
          prefixIcon: const Icon(Icons.search),
          textInputAction: TextInputAction.search,
          onChanged: onDestinationChanged,
        ),
      ],
    );
  }
}

class _DestinationSuggestionsSection extends StatelessWidget {
  const _DestinationSuggestionsSection({
    required this.onSuggestionSelected,
  });

  final ValueChanged<DestinationSuggestion> onSuggestionSelected;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DestinationSuggestionsCubit,
        DestinationSuggestionsState>(
      builder: (context, state) {
        if (state.status == DestinationSuggestionsStatus.loading ||
            state.status == DestinationSuggestionsStatus.initial) {
          return const Center(child: AppLoadingIndicator());
        }

        if (state.status == DestinationSuggestionsStatus.failure) {
          return AppBanner(
            title: context.l10n.clientHomeSuggestedDestinationsTitle,
            message: context.l10n.destinationSuggestionsLoadFailedMessage,
            variant: AppBannerVariant.error,
          );
        }

        final recent = state.suggestions
            .where(
              (suggestion) =>
                  suggestion.category == DestinationSuggestionCategory.recent,
            )
            .toList(growable: false);
        final suggested = state.suggestions
            .where(
              (suggestion) =>
                  suggestion.category ==
                  DestinationSuggestionCategory.suggested,
            )
            .toList(growable: false);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (recent.isNotEmpty)
              _DestinationSuggestionGroup(
                title: context.l10n.clientHomeRecentDestinationsTitle,
                suggestions: recent,
                onSuggestionSelected: onSuggestionSelected,
              ),
            if (recent.isNotEmpty && suggested.isNotEmpty)
              const SizedBox(height: AppSpacing.md),
            if (suggested.isNotEmpty)
              _DestinationSuggestionGroup(
                title: context.l10n.clientHomeSuggestedDestinationsTitle,
                suggestions: suggested,
                onSuggestionSelected: onSuggestionSelected,
              ),
          ],
        );
      },
    );
  }
}

class _DestinationSuggestionGroup extends StatelessWidget {
  const _DestinationSuggestionGroup({
    required this.title,
    required this.suggestions,
    required this.onSuggestionSelected,
  });

  final String title;
  final List<DestinationSuggestion> suggestions;
  final ValueChanged<DestinationSuggestion> onSuggestionSelected;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleSmall,
        ),
        const SizedBox(height: AppSpacing.sm),
        AppCard(
          margin: EdgeInsets.zero,
          padding: EdgeInsets.zero,
          child: Column(
            children: List.generate(suggestions.length, (index) {
              final suggestion = suggestions[index];
              final isLast = index == suggestions.length - 1;
              return Column(
                children: [
                  AppListTile(
                    title: _suggestionLabel(context, suggestion.type),
                    subtitle: _suggestionSubtitle(context, suggestion.type),
                    size: AppListTileSize.compact,
                    leading: Icon(
                      _suggestionIcon(suggestion.type),
                      color: colorScheme.primary,
                    ),
                    trailing: Icon(
                      Icons.arrow_forward_ios,
                      size: 14,
                      color: colorScheme.outline,
                    ),
                    onTap: () => onSuggestionSelected(suggestion),
                  ),
                  if (!isLast) const Divider(height: 1),
                ],
              );
            }),
          ),
        ),
      ],
    );
  }
}

class _RideOptionsSection extends StatelessWidget {
  const _RideOptionsSection({
    required this.selectedRideOption,
    required this.onOptionSelected,
  });

  final RideOptionType? selectedRideOption;
  final ValueChanged<RideOption> onOptionSelected;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RideOptionsCubit, RideOptionsState>(
      builder: (context, state) {
        if (state.status == RideOptionsStatus.loading ||
            state.status == RideOptionsStatus.initial) {
          return const Center(child: AppLoadingIndicator());
        }

        if (state.status == RideOptionsStatus.failure) {
          return AppBanner(
            title: context.l10n.clientHomeRideOptionsTitle,
            message: context.l10n.rideOptionsLoadFailedMessage,
            variant: AppBannerVariant.error,
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.l10n.clientHomeRideOptionsTitle,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: AppSpacing.sm),
            SizedBox(
              height: 140,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: state.options.length,
                separatorBuilder: (context, index) =>
                    const SizedBox(width: AppSpacing.sm),
                itemBuilder: (context, index) {
                  final option = state.options[index];
                  final isSelected = option.type == selectedRideOption;
                  return _RideOptionCard(
                    option: option,
                    isSelected: isSelected,
                    onTap: () => onOptionSelected(option),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}

class _RideOptionCard extends StatelessWidget {
  const _RideOptionCard({
    required this.option,
    required this.isSelected,
    required this.onTap,
  });

  final RideOption option;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final etaLabel = context.l10n.durationMinutesValue(option.eta.inMinutes);
    return ConstrainedBox(
      constraints: const BoxConstraints.tightFor(width: 200),
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border.all(
            color: isSelected
                ? colorScheme.primary
                : colorScheme.outlineVariant,
          ),
          borderRadius: AppRadius.card,
        ),
        child: AppCard(
          margin: EdgeInsets.zero,
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _rideOptionLabel(context, option.type),
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: isSelected
                          ? colorScheme.primary
                          : colorScheme.onSurface,
                    ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                _rideOptionDescription(context, option.type),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
              ),
              const Spacer(),
              Text(
                formatCurrency(context, option.price),
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                context.l10n.rideOptionEtaLabel(etaLabel),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String _suggestionLabel(
  BuildContext context,
  DestinationSuggestionType type,
) {
  switch (type) {
    case DestinationSuggestionType.home:
      return context.l10n.destinationSuggestionHomeLabel;
    case DestinationSuggestionType.work:
      return context.l10n.destinationSuggestionWorkLabel;
    case DestinationSuggestionType.airport:
      return context.l10n.destinationSuggestionAirportLabel;
    case DestinationSuggestionType.cityCenter:
      return context.l10n.destinationSuggestionCityCenterLabel;
    case DestinationSuggestionType.trainStation:
      return context.l10n.destinationSuggestionTrainStationLabel;
  }
}

String _suggestionSubtitle(
  BuildContext context,
  DestinationSuggestionType type,
) {
  switch (type) {
    case DestinationSuggestionType.home:
      return context.l10n.destinationSuggestionHomeSubtitle;
    case DestinationSuggestionType.work:
      return context.l10n.destinationSuggestionWorkSubtitle;
    case DestinationSuggestionType.airport:
      return context.l10n.destinationSuggestionAirportSubtitle;
    case DestinationSuggestionType.cityCenter:
      return context.l10n.destinationSuggestionCityCenterSubtitle;
    case DestinationSuggestionType.trainStation:
      return context.l10n.destinationSuggestionTrainStationSubtitle;
  }
}

IconData _suggestionIcon(DestinationSuggestionType type) {
  switch (type) {
    case DestinationSuggestionType.home:
      return Icons.home_outlined;
    case DestinationSuggestionType.work:
      return Icons.work_outline;
    case DestinationSuggestionType.airport:
      return Icons.flight_takeoff_outlined;
    case DestinationSuggestionType.cityCenter:
      return Icons.location_city_outlined;
    case DestinationSuggestionType.trainStation:
      return Icons.train_outlined;
  }
}

String _rideOptionLabel(
  BuildContext context,
  RideOptionType type,
) {
  switch (type) {
    case RideOptionType.basic:
      return context.l10n.rideOptionBasicLabel;
    case RideOptionType.premium:
      return context.l10n.rideOptionPremiumLabel;
    case RideOptionType.shared:
      return context.l10n.rideOptionSharedLabel;
  }
}

String _rideOptionDescription(
  BuildContext context,
  RideOptionType type,
) {
  switch (type) {
    case RideOptionType.basic:
      return context.l10n.rideOptionBasicDescription;
    case RideOptionType.premium:
      return context.l10n.rideOptionPremiumDescription;
    case RideOptionType.shared:
      return context.l10n.rideOptionSharedDescription;
  }
}

String _driversFailureMessage(
  BuildContext context,
  DriversFailureReason? reason,
) {
  final l10n = context.l10n;
  switch (reason ?? DriversFailureReason.loadFailed) {
    case DriversFailureReason.loadFailed:
      return l10n.driversLoadFailedMessage;
  }
}

String _locationFailureMessage(
  BuildContext context,
  LocationPermissionFailureReason? reason,
) {
  final l10n = context.l10n;
  switch (reason ?? LocationPermissionFailureReason.checkFailed) {
    case LocationPermissionFailureReason.checkFailed:
      return l10n.locationPermissionCheckFailed;
    case LocationPermissionFailureReason.requestFailed:
      return l10n.locationPermissionRequestFailed;
    case LocationPermissionFailureReason.openSettingsFailed:
      return l10n.locationPermissionOpenSettingsFailed;
  }
}

void _selectDriver(BuildContext context, String driverId) {
  debugPrint('ClientHomePage: selecting driverId=$driverId.');
  HapticFeedback.selectionClick();
  context.read<DriversBloc>().add(DriverSelected(driverId));
}

Future<void> _openAccountSheet(
  BuildContext context,
  String clientName,
) async {
  await AppAccountSheet.show(
    context: context,
    userName: clientName,
    onSignOut: () => _confirmSignOut(context),
  );
}

Future<void> _confirmSignOut(BuildContext context) async {
  final l10n = context.l10n;
  final shouldSignOut = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(l10n.logoutConfirmTitle),
      content: Text(l10n.logoutConfirmMessage),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n.cancelAction),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(l10n.logoutAction),
        ),
      ],
    ),
  );

  if (shouldSignOut != true) {
    return;
  }

  debugPrint('ClientHomePage: signing out.');
  try {
    await serviceLocator<SignOutUseCase>().execute();
    if (!context.mounted) {
      return;
    }
    Navigator.of(context).pushNamedAndRemoveUntil(
      AppRoutes.login,
      (route) => false,
      arguments: AppRole.guest,
    );
  } catch (error) {
    debugPrint('ClientHomePage: sign-out failed: $error');
    if (!context.mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.logoutFailedMessage)),
    );
  }
}
