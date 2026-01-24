import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/ui/components/app_button.dart';
import '../../domain/entities/place_details.dart';
import '../../domain/entities/place_suggestion.dart';

class PlaceSearchPanel extends StatelessWidget {
  const PlaceSearchPanel({
    required this.controller,
    required this.focusNode,
    required this.searchLabel,
    required this.searchHint,
    required this.emptyMessage,
    required this.isLoadingSuggestions,
    required this.isLoadingDetails,
    required this.suggestions,
    required this.onQueryChanged,
    required this.onSuggestionSelected,
    this.errorMessage,
    this.permissionMessage,
    super.key,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final String searchLabel;
  final String searchHint;
  final String emptyMessage;
  final bool isLoadingSuggestions;
  final bool isLoadingDetails;
  final List<PlaceSuggestion> suggestions;
  final ValueChanged<String> onQueryChanged;
  final ValueChanged<PlaceSuggestion> onSuggestionSelected;
  final String? errorMessage;
  final String? permissionMessage;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.s24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (permissionMessage != null) ...<Widget>[
            _PermissionRationale(message: permissionMessage!),
            const SizedBox(height: AppSpacing.s16),
          ],
          TextField(
            controller: controller,
            focusNode: focusNode,
            decoration: InputDecoration(
              labelText: searchLabel,
              hintText: searchHint,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppSpacing.s12),
              ),
              suffixIcon: isLoadingSuggestions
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
                            onQueryChanged('');
                          },
                        )
                      : null),
            ),
            onChanged: onQueryChanged,
          ),
          if (errorMessage != null) ...<Widget>[
            const SizedBox(height: AppSpacing.s12),
            Text(
              errorMessage!,
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: Theme.of(context).colorScheme.error),
            ),
          ],
          const SizedBox(height: AppSpacing.s16),
          if (isLoadingDetails)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpacing.s16),
              child: Center(child: CircularProgressIndicator()),
            )
          else
            Expanded(
              child: suggestions.isEmpty
                  ? Center(
                      child: Text(
                        emptyMessage,
                        style: Theme.of(context).textTheme.bodyMedium,
                        textAlign: TextAlign.center,
                      ),
                    )
                  : ListView.separated(
                      itemCount: suggestions.length,
                      separatorBuilder: (context, index) => const Divider(),
                      itemBuilder: (context, index) {
                        final suggestion = suggestions[index];
                        return ListTile(
                          leading: const Icon(Icons.place_outlined),
                          title: Text(suggestion.description),
                          onTap: () => onSuggestionSelected(suggestion),
                        );
                      },
                    ),
            ),
        ],
      ),
    );
  }
}

class PlaceMapPanel extends StatelessWidget {
  const PlaceMapPanel({
    required this.placeDetails,
    required this.mapTarget,
    required this.onMapCreated,
    required this.onCameraMove,
    required this.onConfirm,
    required this.confirmLabel,
    super.key,
  });

  final PlaceDetails placeDetails;
  final LatLng? mapTarget;
  final ValueChanged<GoogleMapController> onMapCreated;
  final ValueChanged<CameraPosition> onCameraMove;
  final VoidCallback onConfirm;
  final String confirmLabel;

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
                label: confirmLabel,
                onPressed: onConfirm,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _PermissionRationale extends StatelessWidget {
  const _PermissionRationale({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.s16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.s12),
        border: Border.all(color: AppColors.divider),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(
            Icons.info_outline,
            color: AppColors.textSecondary,
          ),
          const SizedBox(width: AppSpacing.s12),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}
