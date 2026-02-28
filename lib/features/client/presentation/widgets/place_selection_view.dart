import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/ui/components/app_button.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/place_details.dart';
import '../../domain/entities/place_suggestion.dart';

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
    this.showRecentDestinations = false,
    this.recentDestinations = const <PlaceDetails>[],
    this.isLoadingRecentDestinations = false,
    this.recentDestinationsLabel,
    this.onRecentDestinationSelected,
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
  final bool showRecentDestinations;
  final List<PlaceDetails> recentDestinations;
  final bool isLoadingRecentDestinations;
  final String? recentDestinationsLabel;
  final ValueChanged<PlaceDetails>? onRecentDestinationSelected;
  final String? errorMessage;
  final String? permissionMessage;
  final VoidCallback? onRetry;
  final VoidCallback? onOpenSettings;

  @override
  State<PlaceSearchPanel> createState() => _PlaceSearchPanelState();
}

class _PlaceSearchPanelState extends State<PlaceSearchPanel> {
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

  @override
  Widget build(BuildContext context) {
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
                    'A obter detalhes do local...',
                    style: Theme.of(context).textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            )
          else
            Expanded(
              child: widget.showRecentDestinations
                  ? _RecentDestinationsList(
                      emptyMessage: widget.emptyMessage,
                      isLoadingRecentDestinations:
                          widget.isLoadingRecentDestinations,
                      recentDestinations: widget.recentDestinations,
                      recentDestinationsLabel: widget.recentDestinationsLabel,
                      onRecentDestinationSelected:
                          widget.onRecentDestinationSelected,
                    )
                  : (widget.suggestions.isEmpty
                        ? Center(
                            child: Text(
                              widget.emptyMessage,
                              style: Theme.of(context).textTheme.bodyMedium,
                              textAlign: TextAlign.center,
                            ),
                          )
                        : ListView.separated(
                            itemCount: widget.suggestions.length,
                            separatorBuilder: (context, index) =>
                                const Divider(),
                            itemBuilder: (context, index) {
                              final suggestion = widget.suggestions[index];
                              return ListTile(
                                leading: const Icon(Icons.place_outlined),
                                title: Text(suggestion.description),
                                onTap: () =>
                                    widget.onSuggestionSelected(suggestion),
                              );
                            },
                          )),
            ),
        ],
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
    required this.onRecentDestinationSelected,
  });

  final String emptyMessage;
  final bool isLoadingRecentDestinations;
  final List<PlaceDetails> recentDestinations;
  final String? recentDestinationsLabel;
  final ValueChanged<PlaceDetails>? onRecentDestinationSelected;

  @override
  Widget build(BuildContext context) {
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
    if (recentDestinations.isEmpty) {
      return Center(
        child: Text(
          emptyMessage,
          style: Theme.of(context).textTheme.bodyMedium,
          textAlign: TextAlign.center,
        ),
      );
    }
    return ListView.separated(
      itemCount: recentDestinations.length + (hasHeader ? 1 : 0),
      separatorBuilder: (context, index) => const Divider(),
      itemBuilder: (context, index) {
        if (hasHeader && index == 0) {
          return ListTile(
            dense: true,
            title: Text(
              recentDestinationsLabel!,
              style: Theme.of(context).textTheme.titleSmall,
            ),
          );
        }
        final destination = recentDestinations[hasHeader ? index - 1 : index];
        return ListTile(
          leading: const Icon(Icons.history),
          title: Text(destination.formattedAddress),
          onTap: () => onRecentDestinationSelected?.call(destination),
        );
      },
    );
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
    super.key,
  });

  final PlaceDetails placeDetails;
  final LatLng? mapTarget;
  final ValueChanged<GoogleMapController> onMapCreated;
  final ValueChanged<CameraPosition> onCameraMove;
  final VoidCallback onCameraIdle;
  final VoidCallback onConfirm;
  final String confirmLabel;

  @override
  Widget build(BuildContext context) {
    final initialTarget = LatLng(placeDetails.latitude, placeDetails.longitude);
    return Stack(
      children: <Widget>[
        GoogleMap(
          initialCameraPosition: CameraPosition(
            target: mapTarget ?? initialTarget,
            zoom: 16,
          ),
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
