import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../domain/entities/place_details.dart';
import '../providers/destination_step_provider.dart';
import '../providers/reservation_draft_provider.dart';
import '../widgets/place_selection_view.dart';

class ClientReservationDestinationScreen extends ConsumerStatefulWidget {
  const ClientReservationDestinationScreen({super.key});

  @override
  ConsumerState<ClientReservationDestinationScreen> createState() {
    return _ClientReservationDestinationScreenState();
  }
}

class _ClientReservationDestinationScreenState
    extends ConsumerState<ClientReservationDestinationScreen> {
  late final TextEditingController _controller;
  late final FocusNode _focusNode;
  GoogleMapController? _mapController;
  LatLng? _mapTarget;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
    _focusNode = FocusNode();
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
    final state = ref.watch(destinationStepProvider);
    if (state.selectedPlace != null && _controller.text.isEmpty) {
      _controller.text = state.selectedPlace!.formattedAddress;
    }
    return Scaffold(
      appBar: AppBar(
        title: const Text('Destino'),
        actions: <Widget>[
          if (state.selectedPlace != null)
            IconButton(
              icon: const Icon(Icons.edit_location_alt),
              onPressed: () {
                ref.read(destinationStepProvider.notifier).resetSelection();
                _controller.clear();
                _mapTarget = null;
                _focusNode.requestFocus();
              },
            ),
        ],
      ),
      body: state.selectedPlace == null
          ? PlaceSearchPanel(
              controller: _controller,
              focusNode: _focusNode,
              searchLabel: 'Para onde vamos?',
              searchHint: 'Escreve a morada ou local',
              emptyMessage: 'Introduz um destino para começar.',
              isLoadingSuggestions: state.isLoadingSuggestions,
              isLoadingDetails: state.isLoadingDetails,
              suggestions: state.suggestions,
              onQueryChanged: (value) {
                ref.read(destinationStepProvider.notifier).updateQuery(value);
              },
              onSuggestionSelected: (suggestion) {
                ref
                    .read(destinationStepProvider.notifier)
                    .selectSuggestion(suggestion);
              },
              errorMessage: state.errorMessage,
            )
          : PlaceMapPanel(
              placeDetails: state.selectedPlace!,
              mapTarget: _mapTarget,
              onMapCreated: _handleMapCreated,
              onCameraMove: _handleCameraMove,
              onCameraIdle: () => _handleCameraIdle(state),
              onConfirm: () => _handleConfirm(state.selectedPlace!),
              confirmLabel: 'Confirmar destino',
            ),
    );
  }

  void _handleMapCreated(GoogleMapController controller) {
    _mapController = controller;
  }

  void _handleCameraMove(CameraPosition position) {
    _mapTarget = position.target;
  }

  void _handleCameraIdle(DestinationStepState state) {
    final target = _mapTarget;
    if (target == null) {
      return;
    }
    ref
        .read(destinationStepProvider.notifier)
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
    ref.read(reservationDraftProvider.notifier).updateDestination(updatedPlace);
    developer.log(
      'Destino confirmado (${target.latitude}, ${target.longitude}).',
      name: 'ClientReservationDestinationScreen',
    );
    Navigator.of(context).pop();
  }
}
