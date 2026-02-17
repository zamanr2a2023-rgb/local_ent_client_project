import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../../app/ui/components/contextual_state_view.dart';
import '../../domain/entities/place_details.dart';
import '../providers/pickup_step_provider.dart';
import '../providers/reservation_draft_provider.dart';
import '../widgets/place_selection_view.dart';

class ClientReservationPickupScreen extends ConsumerStatefulWidget {
  const ClientReservationPickupScreen({super.key});

  @override
  ConsumerState<ClientReservationPickupScreen> createState() {
    return _ClientReservationPickupScreenState();
  }
}

class _ClientReservationPickupScreenState
    extends ConsumerState<ClientReservationPickupScreen> {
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
    final state = ref.watch(pickupStepProvider);
    if (state.selectedPlace != null &&
        _controller.text.isEmpty &&
        !state.isManualEntry) {
      _controller.text = state.selectedPlace!.formattedAddress;
    }
    return Scaffold(
      appBar: AppBar(
        title: const Text('Local de recolha'),
        actions: <Widget>[
          if (state.isManualEntry && state.selectedPlace != null)
            IconButton(
              icon: const Icon(Icons.map_outlined),
              onPressed: _handleReturnToMap,
            ),
          if (!state.isManualEntry && state.selectedPlace != null)
            IconButton(
              icon: const Icon(Icons.edit_location_alt),
              onPressed: () {
                ref.read(pickupStepProvider.notifier).enableManualEntry();
                _controller.clear();
                _mapTarget = null;
                _focusNode.requestFocus();
              },
            ),
        ],
      ),
      body: _buildBody(state),
    );
  }

  Widget _buildBody(PickupStepState state) {
    if (state.isLoadingCurrentLocation && state.selectedPlace == null) {
      return ContextualStateView(
        title: 'A preparar a recolha',
        message: 'A obter a sua localização atual para sugerir um ponto.',
        showLoader: true,
        primaryActionLabel: 'Tentar novamente',
        onPrimaryAction: _retryCurrentLocation,
      );
    }
    if (state.selectedPlace == null || state.isManualEntry) {
      return PlaceSearchPanel(
        controller: _controller,
        focusNode: _focusNode,
        searchLabel: 'Onde é a recolha?',
        searchHint: 'Escreve a morada ou local',
        emptyMessage: 'Introduz a recolha para começar.',
        isLoadingSuggestions: state.isLoadingSuggestions,
        isLoadingDetails: state.isLoadingDetails,
        suggestions: state.suggestions,
        onQueryChanged: (value) {
          ref.read(pickupStepProvider.notifier).updateQuery(value);
        },
        onSuggestionSelected: (suggestion) {
          ref.read(pickupStepProvider.notifier).selectSuggestion(suggestion);
        },
        errorMessage: state.isPermissionDenied ? null : state.errorMessage,
        permissionMessage: state.isPermissionDenied
            ? state.errorMessage ?? 'Permissão de localização negada.'
            : null,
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
      confirmLabel: 'Confirmar recolha',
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
      name: 'ClientReservationPickupScreen',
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
    final updatedPlace = PlaceDetails(
      formattedAddress: placeDetails.formattedAddress,
      latitude: target.latitude,
      longitude: target.longitude,
    );
    ref.read(reservationDraftProvider.notifier).updatePickup(updatedPlace);
    developer.log(
      'Recolha confirmada (${target.latitude}, ${target.longitude}).',
      name: 'ClientReservationPickupScreen',
    );
    Navigator.of(context).pop();
  }

  void _retryCurrentLocation() {
    ref.read(pickupStepProvider.notifier).loadCurrentLocation();
  }

  void _openSettings() {
    Navigator.of(context).pushNamed('/settings');
  }
}
