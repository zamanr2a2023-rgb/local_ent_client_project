import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../app/ui/components/app_button.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../trips/presentation/providers/current_trip_provider.dart';
import '../providers/trip_draft_provider.dart';
import '../providers/trip_preview_provider.dart';
import '../providers/trip_request_provider.dart';

class ClientTripNextStepScreen extends ConsumerStatefulWidget {
  const ClientTripNextStepScreen({super.key});

  @override
  ConsumerState<ClientTripNextStepScreen> createState() {
    return _ClientTripNextStepScreenState();
  }
}

class _ClientTripNextStepScreenState
    extends ConsumerState<ClientTripNextStepScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _submitRequest();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final requestState = ref.watch(tripRequestProvider);
    ref.listen<TripRequestState>(tripRequestProvider, (previous, next) {
      final trip = next.trip;
      if (trip != null && trip != previous?.trip) {
        ref.read(currentTripProvider.notifier).setTrip(trip);
        ref.read(tripDraftProvider.notifier).clear();
        _navigateToCurrentTrip();
      }
    });
    ref.listen<TripPreviewState>(tripPreviewProvider, (previous, next) {
      if (_shouldAutoSubmit(ref.read(tripRequestProvider), next)) {
        _submitRequest();
      }
    });
    final failureMessage = _failureMessage(l10n, requestState.failure);
    final isLoading = requestState.isSubmitting;
    final trip = requestState.trip;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.tripRequestTitle)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isLoading) ...[
                const CircularProgressIndicator(),
                const SizedBox(height: AppSpacing.s16),
                Text(
                  l10n.tripRequestLoading,
                  style: AppTypography.body,
                  textAlign: TextAlign.center,
                ),
              ],
              if (!isLoading && failureMessage != null) ...[
                Text(
                  failureMessage,
                  style: AppTypography.body,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.s16),
                AppPrimaryButton(
                  label: l10n.tripRequestRetry,
                  onPressed: _submitRequest,
                ),
              ],
              if (!isLoading && failureMessage == null && trip != null) ...[
                Text(
                  l10n.tripRequestSuccess,
                  style: AppTypography.body,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.s16),
                AppPrimaryButton(
                  label: l10n.tripRequestTrackTrip,
                  onPressed: () {
                    Navigator.of(context).pushNamedAndRemoveUntil(
                      '/client/trip/current',
                      (route) => false,
                    );
                  },
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  void _submitRequest() {
    final draft = ref.read(tripDraftProvider);
    final previewState = ref.read(tripPreviewProvider);
    if (_shouldAutoSubmit(ref.read(tripRequestProvider), previewState)) {
      developer.log(
        'A iniciar pedido de viagem com dados de pré-visualização.',
        name: 'ClientTripNextStepScreen',
      );
    } else if (previewState.isLoading) {
      developer.log(
        'Pré-visualização ainda a carregar para pedido de viagem.',
        name: 'ClientTripNextStepScreen',
      );
      return;
    } else if (previewState.tariff == null &&
        previewState.estimatedTotalCents == null &&
        previewState.errorMessage == null) {
      developer.log(
        'Pré-visualização ainda não está pronta.',
        name: 'ClientTripNextStepScreen',
      );
      return;
    }
    ref
        .read(tripRequestProvider.notifier)
        .submit(
          draft: draft,
          tariff: previewState.tariff,
          estimatedTotalCents: previewState.estimatedTotalCents,
        );
  }

  void _navigateToCurrentTrip() {
    if (!mounted) {
      return;
    }
    developer.log(
      'CRITICAL: A navegar para /client/trip/current após o pedido de viagem.',
      name: 'ClientTripNextStepScreen',
      level: 1000,
    );
    Navigator.of(context).pushNamedAndRemoveUntil(
      '/client/trip/current',
      (route) => false,
    );
  }

  String? _failureMessage(AppLocalizations l10n, TripRequestFailure? failure) {
    switch (failure) {
      case TripRequestFailure.missingData:
        return l10n.tripRequestMissingData;
      case TripRequestFailure.insufficientFunds:
        return l10n.tripRequestInsufficientFunds;
      case TripRequestFailure.noDrivers:
        return l10n.tripRequestNoDrivers;
      case TripRequestFailure.requestFailed:
        return l10n.tripRequestError;
      case null:
        return null;
    }
  }

  bool _shouldAutoSubmit(
    TripRequestState requestState,
    TripPreviewState previewState,
  ) {
    return !requestState.isSubmitting &&
        requestState.trip == null &&
        requestState.failure == null &&
        !previewState.isLoading &&
        previewState.tariff != null &&
        previewState.estimatedTotalCents != null;
  }
}
