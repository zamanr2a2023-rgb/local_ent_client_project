import 'dart:async';
import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../app/presentation/navigation/app_routes.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../app/ui/components/app_button.dart';
import '../../../../core/services/currency_formatter.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../support/application/providers/support_domain_providers.dart';
import '../providers/trip_draft_provider.dart';
import '../providers/trip_preview_provider.dart';
import '../providers/trip_request_provider.dart';
import '../widgets/trip_request_failure_dialog.dart';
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
        return;
      }
      if (_shouldShowFailureDialog(previous, next)) {
        unawaited(_showFailureDialog(next));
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

  bool _shouldShowFailureDialog(
    TripRequestState? previous,
    TripRequestState next,
  ) {
    final failure = next.failure;
    if (failure == null || failure == TripRequestFailure.missingData) {
      return false;
    }
    return failure != previous?.failure ||
        next.limitExceededDetails != previous?.limitExceededDetails;
  }

  Future<void> _showFailureDialog(TripRequestState state) async {
    if (!mounted) {
      return;
    }
    final l10n = AppLocalizations.of(context);
    final reason = _failureMessage(context, l10n, state);
    if (reason == null) {
      return;
    }
    final supportPhone =
        ref
            .read(supportContactConfigStreamProvider)
            .valueOrNull
            ?.supportPhone
            .trim() ??
        '';
    developer.log(
      'A apresentar erro de pedido de viagem ao cliente. '
      'Tipo=${state.failure?.name}, suporte=${supportPhone.isNotEmpty}.',
      name: 'ClientTripNextStepScreen',
      level: 1000,
    );
    await showDialog<void>(
      context: context,
      builder: (context) {
        return TripRequestFailureDialog(
          reason: reason,
          supportPhone: supportPhone,
          onCallSupport: () {
            Navigator.of(context).pop();
            unawaited(_openSupportPhoneCall(supportPhone));
          },
        );
      },
    );
  }

  Future<void> _openSupportPhoneCall(String phone) async {
    final sanitized = phone.trim();
    if (sanitized.isEmpty) {
      return;
    }
    final launched = await launchUrl(
      Uri(scheme: 'tel', path: sanitized),
      mode: LaunchMode.externalApplication,
    );
    if (!launched && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context).tripRequestSupportCallUnavailable,
          ),
        ),
      );
    }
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
