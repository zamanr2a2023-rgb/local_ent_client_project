import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../app/ui/components/contextual_state_view.dart';
import '../../domain/entities/place_details.dart';
import '../mappers/place_step_failure_presenter.dart';
import '../providers/pickup_step_provider.dart';
import '../providers/trip_draft_provider.dart';
import '../widgets/place_selection_view.dart';
import '../../../../app/presentation/navigation/app_routes.dart';

class ClientTripPickupScreen extends ConsumerStatefulWidget {
  const ClientTripPickupScreen({super.key});

  @override
  ConsumerState<ClientTripPickupScreen> createState() {
    return _ClientTripPickupScreenState();
  }
}

class _ClientTripPickupScreenState
    extends ConsumerState<ClientTripPickupScreen> {
  static const PlaceStepFailurePresenter _failurePresenter =
      PlaceStepFailurePresenter();
  late final TextEditingController _controller;
  late final FocusNode _focusNode;
  GoogleMapController? _mapController;
  LatLng? _mapTarget;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
    _focusNode = FocusNode();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(pickupStepProvider.notifier).loadCurrentLocation();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    _mapController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    ref.listen<PickupStepState>(pickupStepProvider, (previous, next) {
      if (next.selectedPlace == null ||
          next.isManualEntry ||
          _controller.text.isNotEmpty) {
        return;
      }
      final address = next.selectedPlace!.formattedAddress;
      _controller.value = TextEditingValue(
        text: address,
        selection: TextSelection.collapsed(offset: address.length),
      );
    });
    final state = ref.watch(pickupStepProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.clientTripPickupTitle),
        actions: <Widget>[
          if (state.isManualEntry && state.selectedPlace != null)
            IconButton(
              tooltip: l10n.clientTripPickupBackToMapTooltip,
              icon: Icon(
                Icons.map_outlined,
                semanticLabel: l10n.clientTripPickupBackToMapTooltip,
              ),
              onPressed: _handleReturnToMap,
            ),
          if (!state.isManualEntry && state.selectedPlace != null)
            IconButton(
              tooltip: l10n.clientTripPickupEditManuallyTooltip,
              icon: Icon(
                Icons.edit_location_alt,
                semanticLabel: l10n.clientTripPickupEditManuallyTooltip,
              ),
              onPressed: () {
                ref.read(pickupStepProvider.notifier).enableManualEntry();
                _controller.clear();
                _mapTarget = null;
                _focusNode.requestFocus();
              },
            ),
        ],
      ),
      body: _buildBody(state, l10n),
    );
  }

  Widget _buildBody(PickupStepState state, AppLocalizations l10n) {
    if (state.isLoadingCurrentLocation && state.selectedPlace == null) {
      return ContextualStateView(
        title: l10n.clientTripPickupPreparingTitle,
        message: l10n.clientTripPickupPreparingMessage,
        showLoader: true,
        primaryActionLabel: l10n.clientTripPickupRetry,
        onPrimaryAction: _retryCurrentLocation,
      );
    }
    if (state.selectedPlace == null || state.isManualEntry) {
    return PlaceSearchPanel(
  controller: _controller,
  focusNode: _focusNode,
  searchQuery: state.query,
  searchLabel: l10n.clientTripPickupSearchLabel,
  searchHint: l10n.clientTripLocationSearchHint,
  emptyMessage: l10n.clientTripPickupEmptyMessage,
  isLoadingSuggestions: state.isLoadingSuggestions,
  isLoadingDetails: state.isLoadingDetails,
  suggestions: state.suggestions,

  onQueryChanged: (value) {
    developer.log(
      'Pickup search query: $value',
      name: 'ClientTripPickupScreen',
    );

    ref.read(pickupStepProvider.notifier).updateQuery(value);
  },

  onSuggestionSelected: (suggestion) {
    ref.read(pickupStepProvider.notifier).selectSuggestion(suggestion);
  },

  errorMessage: _failurePresenter.pickupErrorMessage(
    l10n,
    state.failure,
  ),
  permissionMessage: _failurePresenter.pickupPermissionMessage(
    l10n,
    state.failure,
  ),
  onRetry: _retryCurrentLocation,
  onOpenSettings: _openSettings,
);
    }
    return PlaceMapPanel(
      placeDetails: state.selectedPlace!,
      mapTarget: _mapTarget,
      onMapCreated: (controller) => _mapController = controller,
      onCameraMove: _handleCameraMove,
      onCameraIdle: () => _handleCameraIdle(state),
      onConfirm: () => _handleConfirm(state.selectedPlace!),
      confirmLabel: l10n.clientTripPickupConfirmLabel,
      currentClientLocation: state.currentClientLocation,
      currentClientLocationLabel: l10n.clientTripPickupCurrentLocationLabel,
    );
  }

  void _handleReturnToMap() {
    ref.read(pickupStepProvider.notifier).disableManualEntry();
    final selectedPlace = ref.read(pickupStepProvider).selectedPlace;
    if (selectedPlace != null) {
      _controller.text = selectedPlace.formattedAddress;
    }
    developer.log(
      'Retorno ao mapa da recolha.',
      name: 'ClientTripPickupScreen',
    );
  }

  void _handleCameraMove(CameraPosition position) {
    _mapTarget = position.target;
  }

  void _handleCameraIdle(PickupStepState state) {
    final target = _mapTarget;
    if (target == null) {
      return;
    }
    ref
        .read(pickupStepProvider.notifier)
        .updatePlaceFromPin(
          latitude: target.latitude,
          longitude: target.longitude,
        );
  }

  void _handleConfirm(PlaceDetails placeDetails) {
    final target =
        _mapTarget ?? LatLng(placeDetails.latitude, placeDetails.longitude);
    ref
        .read(tripDraftProvider.notifier)
        .updatePickup(
          latitude: target.latitude,
          longitude: target.longitude,
          address: placeDetails.formattedAddress,
        );
    developer.log(
      'Recolha confirmada (${target.latitude}, ${target.longitude}).',
      name: 'ClientTripPickupScreen',
    );
    Navigator.of(context).pushNamed(AppRoutes.clientTripTransport);
  }

  void _retryCurrentLocation() {
    ref.read(pickupStepProvider.notifier).loadCurrentLocation();
  }

  void _openSettings() {
    Navigator.of(context).pushNamed('/settings');
  }
}
