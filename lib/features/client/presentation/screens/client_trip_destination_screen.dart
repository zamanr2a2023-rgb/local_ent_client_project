import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/place_details.dart';
import '../mappers/place_step_failure_presenter.dart';
import '../providers/destination_step_provider.dart';
import '../providers/trip_draft_provider.dart';
import '../widgets/place_selection_view.dart';
import '../../../../app/presentation/navigation/app_routes.dart';

class ClientTripDestinationScreen extends ConsumerStatefulWidget {
  const ClientTripDestinationScreen({super.key});

  @override
  ConsumerState<ClientTripDestinationScreen> createState() {
    return _ClientTripDestinationScreenState();
  }
}

class _ClientTripDestinationScreenState
    extends ConsumerState<ClientTripDestinationScreen> {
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
      ref.read(destinationStepProvider.notifier).warmupLocationBias();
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
    final state = ref.watch(destinationStepProvider);
    if (state.selectedPlace != null && _controller.text.isEmpty) {
      _controller.text = state.selectedPlace!.formattedAddress;
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.clientTripDestinationTitle),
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
              searchQuery: state.query,
              searchLabel: l10n.clientTripDestinationSearchLabel,
              searchHint: l10n.clientTripLocationSearchHint,
              emptyMessage: l10n.clientTripDestinationEmptyMessage,
              isLoadingSuggestions: state.isLoadingSuggestions,
              isLoadingDetails: state.isLoadingDetails,
              suggestions: state.suggestions,
              showRecentDestinations: state.shouldShowRecentDestinations,
              recentDestinations: state.recentDestinations,
              isLoadingRecentDestinations: state.isLoadingRecentDestinations,
              recentDestinationsLabel: l10n.clientTripRecentDestinationsTitle,
              removableRecentDestinationKeys:
                  state.removableRecentDestinationKeys,
              favoriteDestinationKeys: state.favoriteDestinationKeys,
              onQueryChanged: (value) {
                ref.read(destinationStepProvider.notifier).updateQuery(value);
              },
              onSuggestionSelected: (suggestion) {
                ref
                    .read(destinationStepProvider.notifier)
                    .selectSuggestion(suggestion);
              },
              onRecentDestinationSelected: (destination) {
                ref
                    .read(destinationStepProvider.notifier)
                    .selectRecentDestination(destination);
              },
              onRecentDestinationRemoved: (destination) {
                ref
                    .read(destinationStepProvider.notifier)
                    .removeRecentDestination(destination);
              },
              onFavoriteDestinationToggled: (destination) {
                ref
                    .read(destinationStepProvider.notifier)
                    .toggleFavoriteDestination(destination);
              },
              errorMessage: _failurePresenter.destinationErrorMessage(
                l10n,
                state.failure,
              ),
            )
          : PlaceMapPanel(
              placeDetails: state.selectedPlace!,
              mapTarget: _mapTarget,
              onMapCreated: (controller) => _mapController = controller,
              onCameraMove: _handleCameraMove,
              onCameraIdle: () => _handleCameraIdle(state),
              onConfirm: () => _handleConfirm(state.selectedPlace!),
              confirmLabel: l10n.clientTripDestinationConfirmLabel,
              isFavorite: state.favoriteDestinationKeys.contains(
                _destinationKey(state.selectedPlace!),
              ),
              onToggleFavorite: () {
                ref
                    .read(destinationStepProvider.notifier)
                    .toggleFavoriteDestination(state.selectedPlace!);
              },
            ),
    );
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

  Future<void> _handleConfirm(PlaceDetails placeDetails) async {
    final target =
        _mapTarget ?? LatLng(placeDetails.latitude, placeDetails.longitude);
    final confirmedDestination = PlaceDetails(
      latitude: target.latitude,
      longitude: target.longitude,
      formattedAddress: placeDetails.formattedAddress,
    );
    await ref
        .read(destinationStepProvider.notifier)
        .saveConfirmedDestination(confirmedDestination);
    if (!mounted) {
      return;
    }
    ref
        .read(tripDraftProvider.notifier)
        .updateDestination(
          latitude: target.latitude,
          longitude: target.longitude,
          address: placeDetails.formattedAddress,
        );
    developer.log(
      'Destino confirmado (${target.latitude}, ${target.longitude}).',
      name: 'ClientTripDestinationScreen',
    );
    await Navigator.of(context).pushNamed(AppRoutes.clientTripPickup);
  }

  String _destinationKey(PlaceDetails destination) {
    return '${destination.latitude.toStringAsFixed(5)}|'
        '${destination.longitude.toStringAsFixed(5)}|'
        '${destination.formattedAddress.trim().toLowerCase().replaceAll(
          RegExp(r'\s+'),
          ' ',
        )}';
  }
}
