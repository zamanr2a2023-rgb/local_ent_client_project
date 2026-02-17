import 'dart:developer' as developer;
import '../../../../app/presentation/navigation/app_routes.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../app/ui/components/app_button.dart';
import '../../../../core/services/currency_formatter.dart';
import '../../../../l10n/app_localizations.dart';
import '../providers/trip_draft_provider.dart';
import '../providers/trip_preview_provider.dart';
import '../providers/trip_request_provider.dart';
import 'client_trip_waiting_screen.dart';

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
    final previewState = ref.watch(tripPreviewProvider);
    ref.listen<TripRequestState>(tripRequestProvider, (previous, next) {
      final trip = next.trip;
      if (trip != null && trip != previous?.trip) {
        _navigateToWaiting(trip.id);
      }
    });
    ref.listen<TripPreviewState>(tripPreviewProvider, (previous, next) {
      if (_shouldAutoSubmit(ref.read(tripRequestProvider), next)) {
        _submitRequest();
      }
    });
    final failureMessage = _failureMessage(context, l10n, requestState);
    final shouldAutoSubmit = _shouldAutoSubmit(requestState, previewState);
    final isLoading =
        requestState.isSubmitting || previewState.isLoading || shouldAutoSubmit;
    final previewError = previewState.errorMessage;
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
              if (!isLoading &&
                  failureMessage == null &&
                  previewError != null) ...[
                Text(
                  previewError,
                  style: AppTypography.body,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.s16),
                AppPrimaryButton(
                  label: l10n.tripRequestRetry,
                  onPressed: _retryPreview,
                ),
              ],
              if (!isLoading &&
                  failureMessage == null &&
                  previewError == null) ...[
                Text(
                  l10n.tripRequestMissingData,
                  style: AppTypography.body,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.s16),
                AppPrimaryButton(
                  label: l10n.tripRequestRetry,
                  onPressed: _submitRequest,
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
        previewState.estimatedTotalMinor == null &&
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
          estimatedTotalMinor: previewState.estimatedTotalMinor,
        );
  }

  void _navigateToWaiting(String tripId) {
    if (!mounted) {
      return;
    }
    developer.log(
      'A navegar para /client/trip/waiting. TripId: $tripId.',
      name: 'ClientTripNextStepScreen',
    );
    Navigator.of(context).pushReplacementNamed(
      AppRoutes.clientTripWaiting,
      arguments: ClientTripWaitingArgs(tripId: tripId),
    );
  }

  void _retryPreview() {
    final draft = ref.read(tripDraftProvider);
    developer.log(
      'A recarregar pré-visualização antes de submeter pedido.',
      name: 'ClientTripNextStepScreen',
    );
    ref.read(tripPreviewProvider.notifier).loadPreview(draft);
  }

  String? _failureMessage(
    BuildContext context,
    AppLocalizations l10n,
    TripRequestState state,
  ) {
    switch (state.failure) {
      case TripRequestFailure.missingData:
        return l10n.tripRequestMissingData;
      case TripRequestFailure.limitExceeded:
        final details = state.limitExceededDetails;
        if (details == null) {
          return l10n.tripRequestInsufficientFunds;
        }
        final locale = Localizations.localeOf(context).toLanguageTag();
        final balanceBefore = euroCurrencyFormatter.formatMoney(
          details.balanceBefore,
          locale: locale,
        );
        final debitAmount = euroCurrencyFormatter.formatMoney(
          details.debitAmount,
          locale: locale,
        );
        final creditLimit = euroCurrencyFormatter.formatMoney(
          details.creditLimit,
          locale: locale,
        );
        final balanceAfter = euroCurrencyFormatter.formatMoney(
          details.balanceAfter,
          locale: locale,
        );
        return l10n.tripRequestLimitExceededDetailed(
          balanceBefore,
          debitAmount,
          creditLimit,
          balanceAfter,
        );
      case TripRequestFailure.requestFailed:
        return l10n.tripRequestError;
      case TripRequestFailure.offline:
        return l10n.connectivityOfflineTitle;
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
        previewState.estimatedTotalMinor != null;
  }
}
