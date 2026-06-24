import 'dart:async';
import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../client/application/providers/client_domain_providers.dart';
import '../../../client/application/providers/place_autocomplete_policy_provider.dart';
import '../../../client/domain/entities/place_suggestion.dart';
import '../../../client/domain/entities/place_suggestions_request.dart';
import '../../../client/presentation/utils/place_autocomplete_session_token_generator.dart';
import '../../../client/presentation/widgets/place_selection_view.dart';
import '../../../trips/domain/entities/trip_location.dart';

class TripPackageLocationPickerSheet extends ConsumerStatefulWidget {
  const TripPackageLocationPickerSheet({
    required this.title,
    required this.searchLabel,
    required this.searchHint,
    super.key,
  });

  final String title;
  final String searchLabel;
  final String searchHint;

  @override
  ConsumerState<TripPackageLocationPickerSheet> createState() =>
      _TripPackageLocationPickerSheetState();
}

class _TripPackageLocationPickerSheetState
    extends ConsumerState<TripPackageLocationPickerSheet> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  Timer? _debounce;
  List<PlaceSuggestion> _suggestions = const <PlaceSuggestion>[];
  bool _isLoadingSuggestions = false;
  bool _isLoadingDetails = false;
  String? _errorMessage;
  String? _sessionToken;

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          left: AppSpacing.s24,
          right: AppSpacing.s24,
          top: AppSpacing.s24,
          bottom: MediaQuery.of(context).viewInsets.bottom + AppSpacing.s24,
        ),
        child: SizedBox(
          height: 520,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(widget.title, style: AppTypography.headline),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                    color: AppColors.icon,
                    tooltip: l10n.closeActionLabel,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.s12),
              Expanded(
                child: PlaceSearchPanel(
                  controller: _controller,
                  focusNode: _focusNode,
                  searchQuery: _controller.text,
                  searchLabel: widget.searchLabel,
                  searchHint: widget.searchHint,
                  emptyMessage: l10n.tripPackageLocationPickerEmpty,
                  isLoadingSuggestions: _isLoadingSuggestions,
                  isLoadingDetails: _isLoadingDetails,
                  suggestions: _suggestions,
                  onQueryChanged: _handleQueryChanged,
                  onSuggestionSelected: _handleSuggestionSelected,
                  errorMessage: _errorMessage,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _handleQueryChanged(String value) {
    _debounce?.cancel();
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      setState(() {
        _suggestions = const <PlaceSuggestion>[];
        _isLoadingSuggestions = false;
        _errorMessage = null;
      });
      return;
    }
    setState(() {
      _isLoadingSuggestions = true;
      _errorMessage = null;
    });
    _debounce = Timer(const Duration(milliseconds: 350), () {
      unawaited(_loadSuggestions(trimmed));
    });
  }

  Future<void> _loadSuggestions(String query) async {
    final policy = ref.read(placeAutocompletePolicyProvider);
    setState(() {
      _isLoadingSuggestions = true;
      _errorMessage = null;
    });
    try {
      _sessionToken ??= PlaceAutocompleteSessionTokenGenerator.generate();
      final suggestions = await ref.read(getPlaceSuggestionsProvider)(
        PlaceSuggestionsRequest(
          query: query,
          countryCodes: policy.countryCodes,
          sessionToken: _sessionToken!,
        ),
      );
      if (!mounted || _controller.text.trim() != query) {
        setState(() {
          _isLoadingSuggestions = false;
        });
        return;
      }
      setState(() {
        _suggestions = suggestions;
        _isLoadingSuggestions = false;
      });
    } catch (error, stackTrace) {
      developer.log(
        'Falha ao procurar localizações para packages.',
        name: 'TripPackageLocationPickerSheet',
        error: error,
        stackTrace: stackTrace,
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _isLoadingSuggestions = false;
        _errorMessage = AppLocalizations.of(
          context,
        ).tripPackageLocationPickerError;
      });
    }
  }

  Future<void> _handleSuggestionSelected(PlaceSuggestion suggestion) async {
    setState(() {
      _isLoadingDetails = true;
      _errorMessage = null;
    });
    try {
      final details = await ref.read(getPlaceDetailsProvider)(
        suggestion.placeId,
        sessionToken: _sessionToken,
      );
      if (!mounted) {
        return;
      }
      Navigator.of(context).pop(
        TripLocation(
          latitude: details.latitude,
          longitude: details.longitude,
          address: details.formattedAddress,
        ),
      );
    } catch (error, stackTrace) {
      developer.log(
        'Falha ao resolver detalhe da localização para packages.',
        name: 'TripPackageLocationPickerSheet',
        error: error,
        stackTrace: stackTrace,
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _isLoadingDetails = false;
        _errorMessage = AppLocalizations.of(
          context,
        ).tripPackageLocationPickerError;
      });
    }
  }
}
