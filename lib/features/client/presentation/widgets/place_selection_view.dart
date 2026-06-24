import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/ui/components/app_button.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/geo_coordinates.dart';
import '../../domain/entities/place_details.dart';
import '../../domain/entities/place_suggestion.dart';

enum _PlaceDestinationListMode { recent, favorites }

class PlaceSearchPanel extends StatefulWidget {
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
    this.searchQuery,
    this.noResultsMessage,
    this.showRecentDestinations = false,
    this.recentDestinations = const <PlaceDetails>[],
    this.isLoadingRecentDestinations = false,
    this.recentDestinationsLabel,
    this.removableRecentDestinationKeys = const <String>{},
    this.favoriteDestinationKeys = const <String>{},
    this.onRecentDestinationSelected,
    this.onRecentDestinationRemoved,
    this.onFavoriteDestinationToggled,
    this.errorMessage,
    this.permissionMessage,
    this.onRetry,
    this.onOpenSettings,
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
  final String? searchQuery;
  final String? noResultsMessage;
  final bool showRecentDestinations;
  final List<PlaceDetails> recentDestinations;
  final bool isLoadingRecentDestinations;
  final String? recentDestinationsLabel;
  final Set<String> removableRecentDestinationKeys;
  final Set<String> favoriteDestinationKeys;
  final ValueChanged<PlaceDetails>? onRecentDestinationSelected;
  final ValueChanged<PlaceDetails>? onRecentDestinationRemoved;
  final ValueChanged<PlaceDetails>? onFavoriteDestinationToggled;
  final String? errorMessage;
  final String? permissionMessage;
  final VoidCallback? onRetry;
  final VoidCallback? onOpenSettings;

  @override
  State<PlaceSearchPanel> createState() => _PlaceSearchPanelState();
}

class _PlaceSearchPanelState extends State<PlaceSearchPanel> {
  _PlaceDestinationListMode _destinationListMode =
      _PlaceDestinationListMode.recent;

  @override
  void initState() {
    super.initState();
    widget.focusNode.addListener(_handleFocusChange);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _ensureFocus();
    });
  }

  @override
  void didUpdateWidget(covariant PlaceSearchPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      oldWidget.focusNode.removeListener(_handleFocusChange);
      widget.focusNode.addListener(_handleFocusChange);
    }
    if (!widget.showRecentDestinations &&
        _destinationListMode != _PlaceDestinationListMode.recent) {
      _destinationListMode = _PlaceDestinationListMode.recent;
    }
    _ensureFocus();
  }

  @override
  void dispose() {
    widget.focusNode.removeListener(_handleFocusChange);
    super.dispose();
  }

  void _handleFocusChange() {
    developer.log(
      'Foco no campo de pesquisa: ${widget.focusNode.hasFocus}.',
      name: 'PlaceSearchPanel',
    );
    // When the field receives focus, trigger a query update with the
    // current text so suggestions are loaded immediately (tap-to-show).
    if (widget.focusNode.hasFocus) {
      final current = widget.controller.text.trim();
      if (current.isNotEmpty) {
        widget.onQueryChanged(current);
      }
    }
  }

  void _ensureFocus() {
    if (!mounted) {
      return;
    }
    if (!widget.focusNode.hasFocus) {
      developer.log(
        'A solicitar foco para o campo de pesquisa.',
        name: 'PlaceSearchPanel',
      );
      widget.focusNode.requestFocus();
    }
  }

  void _handleDestinationModeChanged(_PlaceDestinationListMode mode) {
    if (_destinationListMode == mode) {
      return;
    }
    setState(() {
      _destinationListMode = mode;
    });
  }

  @override
  Widget build(BuildContext context) {
    final trimmedSearchQuery = (widget.searchQuery ?? widget.controller.text).trim();
    final hasSearchQuery = trimmedSearchQuery.isNotEmpty;
    final shouldShowRecentDestinations =
        widget.showRecentDestinations &&
        !hasSearchQuery &&
        widget.suggestions.isEmpty;
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.s24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (widget.permissionMessage != null) ...<Widget>[
            _PermissionRationale(
              message: widget.permissionMessage!,
              onRetry: widget.onRetry,
              onOpenSettings: widget.onOpenSettings,
            ),
            const SizedBox(height: AppSpacing.s16),
          ],
          TextField(
            controller: widget.controller,
            focusNode: widget.focusNode,
            autofocus: true,
            keyboardType: TextInputType.streetAddress,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              labelText: widget.searchLabel,
              hintText: widget.searchHint,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppSpacing.s12),
              ),
              suffixIcon: widget.isLoadingSuggestions
                  ? const Padding(
                      padding: EdgeInsets.all(AppSpacing.s12),
                      child: SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    )
                  : (widget.controller.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              widget.controller.clear();
                              widget.onQueryChanged('');
                            },
                          )
                        : null),
            ),
            onChanged: widget.onQueryChanged,
          ),
          if (widget.errorMessage != null) ...<Widget>[
            const SizedBox(height: AppSpacing.s12),
            Text(
              widget.errorMessage!,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.error,
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.s16),
          if (widget.isLoadingDetails)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.s16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  const SizedBox(
                    width: AppSpacing.s24,
                    height: AppSpacing.s24,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  const SizedBox(height: AppSpacing.s8),
                  Text(
                    l10n.placeSelectionLoadingDetails,
                    style: Theme.of(context).textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            )
          else
            Expanded(
              child: shouldShowRecentDestinations
                  ? _RecentDestinationsList(
                      emptyMessage: widget.emptyMessage,
                      isLoadingRecentDestinations:
                          widget.isLoadingRecentDestinations,
                      recentDestinations: widget.recentDestinations,
                      recentDestinationsLabel:
                          widget.recentDestinationsLabel,
                      removableRecentDestinationKeys:
                          widget.removableRecentDestinationKeys,
                      onRecentDestinationSelected:
                          widget.onRecentDestinationSelected,
                      onRecentDestinationRemoved:
                          widget.onRecentDestinationRemoved,
                      selectedMode: _destinationListMode,
                      favoriteDestinationKeys:
                          widget.favoriteDestinationKeys,
                      onDestinationModeChanged:
                          _handleDestinationModeChanged,
                      onToggleFavoriteDestination:
                          widget.onFavoriteDestinationToggled,
                    )
                  : _buildSearchResults(context, l10n, hasSearchQuery),
            ),
        ],
      ),
    );
  }

  Widget _buildSearchResults(
    BuildContext context,
    AppLocalizations l10n,
    bool hasSearchQuery,
  ) {
    if (widget.isLoadingSuggestions) {
      return const Center(
        child: SizedBox(
          width: AppSpacing.s24,
          height: AppSpacing.s24,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      );
    }
    if (widget.suggestions.isNotEmpty) {
      return ListView.separated(
        itemCount: widget.suggestions.length,
        separatorBuilder: (_, __) => const Divider(),
        itemBuilder: (context, index) {
          final suggestion = widget.suggestions[index];

          return ListTile(
            leading: const Icon(Icons.place_outlined),
            title: Text(suggestion.description),
            onTap: () {
              widget.onSuggestionSelected(suggestion);
            },
          );
        },
      );
    }
    return Center(
      child: Text(
        hasSearchQuery
            ? (widget.noResultsMessage ?? l10n.listFiltersNoResultsTitle)
            : widget.emptyMessage,
        style: Theme.of(context).textTheme.bodyMedium,
        textAlign: TextAlign.center,
      ),
    );
  }
}

class _RecentDestinationsList extends StatelessWidget {
  const _RecentDestinationsList({
    required this.emptyMessage,
    required this.isLoadingRecentDestinations,
    required this.recentDestinations,
    required this.recentDestinationsLabel,
    required this.removableRecentDestinationKeys,
    required this.onRecentDestinationSelected,
    required this.onRecentDestinationRemoved,
    required this.selectedMode,
    required this.favoriteDestinationKeys,
    required this.onDestinationModeChanged,
    required this.onToggleFavoriteDestination,
  });

  final String emptyMessage;
  final bool isLoadingRecentDestinations;
  final List<PlaceDetails> recentDestinations;
  final String? recentDestinationsLabel;
  final Set<String> removableRecentDestinationKeys;
  final ValueChanged<PlaceDetails>? onRecentDestinationSelected;
  final ValueChanged<PlaceDetails>? onRecentDestinationRemoved;
  final _PlaceDestinationListMode selectedMode;
  final Set<String> favoriteDestinationKeys;
  final ValueChanged<_PlaceDestinationListMode> onDestinationModeChanged;
  final ValueChanged<PlaceDetails>? onToggleFavoriteDestination;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final hasHeader =
        recentDestinationsLabel != null &&
        recentDestinationsLabel!.trim().isNotEmpty;
    if (isLoadingRecentDestinations) {
      return const Center(
        child: SizedBox(
          width: AppSpacing.s24,
          height: AppSpacing.s24,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      );
    }
    final filteredDestinations =
        selectedMode == _PlaceDestinationListMode.favorites
        ? recentDestinations
              .where((destination) {
                final key = _destinationKey(destination);
                return favoriteDestinationKeys.contains(key);
              })
              .toList(growable: false)
        : recentDestinations;
    if (recentDestinations.isEmpty) {
      return Center(
        child: Text(
          emptyMessage,
          style: Theme.of(context).textTheme.bodyMedium,
          textAlign: TextAlign.center,
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: AppSpacing.s8,
          runSpacing: AppSpacing.s8,
          children: [
            ChoiceChip(
              label: Text(l10n.placeSelectionRecentFilter),
              selected: selectedMode == _PlaceDestinationListMode.recent,
              onSelected: (_) =>
                  onDestinationModeChanged(_PlaceDestinationListMode.recent),
            ),
            ChoiceChip(
              label: Text(l10n.placeSelectionFavoritesFilter),
              selected: selectedMode == _PlaceDestinationListMode.favorites,
              onSelected: (_) =>
                  onDestinationModeChanged(_PlaceDestinationListMode.favorites),
            ),
          ],
        ),
        if (hasHeader) ...[
          const SizedBox(height: AppSpacing.s8),
          Text(
            recentDestinationsLabel!,
            style: Theme.of(context).textTheme.titleSmall,
          ),
        ],
        const SizedBox(height: AppSpacing.s8),
        Expanded(
          child: filteredDestinations.isEmpty
              ? Center(
                  child: Text(
                    selectedMode == _PlaceDestinationListMode.favorites
                        ? l10n.placeSelectionFavoritesEmptyMessage
                        : emptyMessage,
                    style: Theme.of(context).textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                )
              : ListView.separated(
                  itemCount: filteredDestinations.length,
                  separatorBuilder: (context, index) => const Divider(),
                  itemBuilder: (context, index) {
                    final destination = filteredDestinations[index];
                    final destinationKey = _destinationKey(destination);
                    final isFavorite = favoriteDestinationKeys.contains(
                      destinationKey,
                    );
                    final canRemoveRecent =
                        selectedMode == _PlaceDestinationListMode.recent &&
                        removableRecentDestinationKeys.contains(
                          destinationKey,
                        );
                    return ListTile(
                      leading: Icon(
                        selectedMode == _PlaceDestinationListMode.favorites
                            ? Icons.star
                            : Icons.history,
                      ),
                      title: Text(destination.formattedAddress),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          IconButton(
                            onPressed: onToggleFavoriteDestination == null
                                ? null
                                : () => onToggleFavoriteDestination!(
                                    destination,
                                  ),
                            icon: Icon(
                              isFavorite ? Icons.star : Icons.star_outline,
                            ),
                            tooltip: isFavorite
                                ? l10n.placeSelectionFavoriteRemoveAction
                                : l10n.placeSelectionFavoriteAddAction,
                          ),
                          if (canRemoveRecent)
                            IconButton(
                              onPressed: () => onRecentDestinationRemoved?.call(
                                destination,
                              ),
                              icon: const Icon(Icons.delete_outline),
                              tooltip: l10n.placeSelectionRecentRemoveAction,
                            ),
                        ],
                      ),
                      onTap: () =>
                          onRecentDestinationSelected?.call(destination),
                    );
                  },
                ),
        ),
      ],
    );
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

class PlaceMapPanel extends StatelessWidget {
  const PlaceMapPanel({
    required this.placeDetails,
    required this.mapTarget,
    required this.onMapCreated,
    required this.onCameraMove,
    required this.onCameraIdle,
    required this.onConfirm,
    required this.confirmLabel,
    this.isFavorite = false,
    this.onToggleFavorite,
    this.currentClientLocation,
    this.currentClientLocationLabel,
    super.key,
  });

  final PlaceDetails placeDetails;
  final LatLng? mapTarget;
  final GeoCoordinates? currentClientLocation;
  final String? currentClientLocationLabel;
  final ValueChanged<GoogleMapController> onMapCreated;
  final ValueChanged<CameraPosition> onCameraMove;
  final VoidCallback onCameraIdle;
  final VoidCallback onConfirm;
  final String confirmLabel;
  final bool isFavorite;
  final VoidCallback? onToggleFavorite;

  @override
  Widget build(BuildContext context) {
    final initialTarget = LatLng(placeDetails.latitude, placeDetails.longitude);
    final clientLocation = currentClientLocation;
    final l10n = AppLocalizations.of(context);
    final markers = <Marker>{
      if (clientLocation != null)
        Marker(
          markerId: const MarkerId('current-client-location'),
          position: LatLng(
            clientLocation.latitude,
            clientLocation.longitude,
          ),
          icon: BitmapDescriptor.defaultMarkerWithHue(
            BitmapDescriptor.hueAzure,
          ),
          infoWindow: InfoWindow(
            title: currentClientLocationLabel,
          ),
        ),
    };
    return Stack(
      children: <Widget>[
        GoogleMap(
          initialCameraPosition: CameraPosition(
            target: mapTarget ?? initialTarget,
            zoom: 16,
          ),
          markers: markers,
          onMapCreated: onMapCreated,
          onCameraMove: onCameraMove,
          onCameraIdle: onCameraIdle,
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
        if (onToggleFavorite != null)
          SafeArea(
            child: Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.s16),
                child: Material(
                  color: AppColors.surface,
                  shape: const CircleBorder(),
                  child: IconButton(
                    onPressed: onToggleFavorite,
                    icon: Icon(isFavorite ? Icons.star : Icons.star_outline),
                    tooltip: isFavorite
                        ? l10n.placeSelectionFavoriteRemoveAction
                        : l10n.placeSelectionFavoriteAddAction,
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
  const _PermissionRationale({
    required this.message,
    this.onRetry,
    this.onOpenSettings,
  });

  final String message;
  final VoidCallback? onRetry;
  final VoidCallback? onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  message,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: AppSpacing.s12),
                Wrap(
                  spacing: AppSpacing.s8,
                  runSpacing: AppSpacing.s8,
                  children: <Widget>[
                    if (onRetry != null)
                      OutlinedButton(
                        onPressed: onRetry,
                        child: Text(l10n.retryAction),
                      ),
                    if (onOpenSettings != null)
                      TextButton(
                        onPressed: onOpenSettings,
                        child: Text(l10n.settingsAction),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
