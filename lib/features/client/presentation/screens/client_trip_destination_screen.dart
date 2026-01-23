import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/ui/components/app_button.dart';
import '../../domain/entities/place_details.dart';
import '../providers/destination_step_provider.dart';
import '../providers/trip_draft_provider.dart';

class ClientTripDestinationScreen extends ConsumerStatefulWidget {
  const ClientTripDestinationScreen({super.key});

  @override
  ConsumerState<ClientTripDestinationScreen> createState() {
    return _ClientTripDestinationScreenState();
  }
}

class _ClientTripDestinationScreenState
    extends ConsumerState<ClientTripDestinationScreen> {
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
          ? _SearchStep(
              controller: _controller,
              focusNode: _focusNode,
            )
          : _MapStep(
              placeDetails: state.selectedPlace!,
              mapTarget: _mapTarget,
              onMapCreated: _handleMapCreated,
              onCameraMove: _handleCameraMove,
              onConfirm: () => _handleConfirm(state.selectedPlace!),
            ),
    );
  }

  void _handleMapCreated(GoogleMapController controller) {
    _mapController = controller;
  }

  void _handleCameraMove(CameraPosition position) {
    _mapTarget = position.target;
  }

  void _handleConfirm(PlaceDetails placeDetails) {
    final target = _mapTarget ??
        LatLng(placeDetails.latitude, placeDetails.longitude);
    ref.read(tripDraftProvider.notifier).updateDestination(
          latitude: target.latitude,
          longitude: target.longitude,
          address: placeDetails.formattedAddress,
        );
    developer.log(
      'Destino confirmado (${target.latitude}, ${target.longitude}).',
      name: 'ClientTripDestinationScreen',
    );
    Navigator.of(context).pushNamed('/client/trip/transport');
  }
}

class _SearchStep extends ConsumerWidget {
  const _SearchStep({
    required this.controller,
    required this.focusNode,
  });

  final TextEditingController controller;
  final FocusNode focusNode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(destinationStepProvider);
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.s24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          TextField(
            controller: controller,
            focusNode: focusNode,
            decoration: InputDecoration(
              labelText: 'Para onde vamos?',
              hintText: 'Escreve a morada ou local',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppSpacing.s12),
              ),
              suffixIcon: state.isLoadingSuggestions
                  ? const Padding(
                      padding: EdgeInsets.all(AppSpacing.s12),
                      child: SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    )
                  : (controller.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            controller.clear();
                            ref
                                .read(destinationStepProvider.notifier)
                                .updateQuery('');
                          },
                        )
                      : null),
            ),
            onChanged: (value) {
              ref.read(destinationStepProvider.notifier).updateQuery(value);
            },
          ),
          if (state.errorMessage != null) ...<Widget>[
            const SizedBox(height: AppSpacing.s12),
            Text(
              state.errorMessage!,
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: Theme.of(context).colorScheme.error),
            ),
          ],
          const SizedBox(height: AppSpacing.s16),
          if (state.isLoadingDetails)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpacing.s16),
              child: Center(child: CircularProgressIndicator()),
            )
          else
            Expanded(
              child: state.suggestions.isEmpty
                  ? Center(
                      child: Text(
                        'Introduz um destino para começar.',
                        style: Theme.of(context).textTheme.bodyMedium,
                        textAlign: TextAlign.center,
                      ),
                    )
                  : ListView.separated(
                      itemCount: state.suggestions.length,
                      separatorBuilder: (context, index) => const Divider(),
                      itemBuilder: (context, index) {
                        final suggestion = state.suggestions[index];
                        return ListTile(
                          leading: const Icon(Icons.place_outlined),
                          title: Text(suggestion.description),
                          onTap: () {
                            ref
                                .read(destinationStepProvider.notifier)
                                .selectSuggestion(suggestion);
                          },
                        );
                      },
                    ),
            ),
        ],
      ),
    );
  }
}

class _MapStep extends StatelessWidget {
  const _MapStep({
    required this.placeDetails,
    required this.mapTarget,
    required this.onMapCreated,
    required this.onCameraMove,
    required this.onConfirm,
  });

  final PlaceDetails placeDetails;
  final LatLng? mapTarget;
  final ValueChanged<GoogleMapController> onMapCreated;
  final ValueChanged<CameraPosition> onCameraMove;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    final initialTarget =
        LatLng(placeDetails.latitude, placeDetails.longitude);
    return Stack(
      children: <Widget>[
        GoogleMap(
          initialCameraPosition: CameraPosition(
            target: mapTarget ?? initialTarget,
            zoom: 16,
          ),
          onMapCreated: onMapCreated,
          onCameraMove: onCameraMove,
          myLocationButtonEnabled: false,
          mapToolbarEnabled: false,
          zoomControlsEnabled: false,
        ),
        Center(
          child: Icon(
            Icons.location_pin,
            color: AppColors.brand,
            size: 48,
          ),
        ),
        SafeArea(
          child: Align(
            alignment: Alignment.topCenter,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.s16),
              child: Chip(
                backgroundColor: AppColors.surface,
                label: Text(
                  placeDetails.formattedAddress,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            ),
          ),
        ),
        SafeArea(
          child: Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.s24),
              child: AppPrimaryButton(
                label: 'Confirmar destino',
                onPressed: onConfirm,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
