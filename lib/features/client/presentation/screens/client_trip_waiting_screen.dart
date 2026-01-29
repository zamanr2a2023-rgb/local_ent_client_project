import 'dart:async';
import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../app/ui/components/app_button.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../trips/domain/entities/trip.dart';
import '../../../trips/domain/entities/trip_state.dart';
import '../../../trips/domain/providers/trips_domain_providers.dart';
import '../../../trips/presentation/providers/current_trip_provider.dart';
import '../providers/trip_draft_provider.dart';
import '../providers/trip_request_cancellation_provider.dart';

class ClientTripWaitingArgs {
  const ClientTripWaitingArgs({required this.tripId});

  final String tripId;
}

class ClientTripWaitingScreen extends ConsumerStatefulWidget {
  const ClientTripWaitingScreen({super.key});

  @override
  ConsumerState<ClientTripWaitingScreen> createState() {
    return _ClientTripWaitingScreenState();
  }
}

class _ClientTripWaitingScreenState
    extends ConsumerState<ClientTripWaitingScreen> {
  StreamSubscription<Trip?>? _tripSubscription;
  Trip? _trip;
  String? _tripId;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args =
        ModalRoute.of(context)?.settings.arguments as ClientTripWaitingArgs?;
    if (args == null) {
      return;
    }
    if (_tripId == args.tripId) {
      return;
    }
    _tripId = args.tripId;
    _startWatchingTrip(args.tripId);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cancellationState = ref.watch(tripRequestCancellationProvider);
    ref.listen<TripRequestCancellationState>(
      tripRequestCancellationProvider,
      (previous, next) {
        if (next.didCancel) {
          developer.log(
            'Pedido de viagem cancelado. A regressar à pré-visualização.',
            name: 'ClientTripWaitingScreen',
          );
          ref.read(tripRequestCancellationProvider.notifier).clearOutcome();
          _navigateToPreview();
        } else if (next.errorMessage != null &&
            next.errorMessage != previous?.errorMessage) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(l10n.tripRequestCancelError)),
          );
        }
      },
    );
    final trip = _trip;
    final isAwaitingAssignment = trip != null
        ? ref.read(isTripAwaitingAssignmentProvider)(trip.state)
        : false;
    final statusMessage = _statusMessage(
      l10n,
      trip?.state,
      isAwaitingAssignment,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.tripRequestWaitingTitle),
        automaticallyImplyLeading: false,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: AppSpacing.s16),
              Text(
                statusMessage,
                style: AppTypography.body,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.s24),
              AppPrimaryButton(
                label: l10n.tripRequestCancelSearch,
                onPressed: trip == null || !isAwaitingAssignment
                    ? null
                    : cancellationState.isCancelling
                        ? null
                        : () => _confirmCancellation(trip),
              ),
              const SizedBox(height: AppSpacing.s12),
              Text(
                l10n.tripRequestCancelHint,
                style: AppTypography.bodySmall,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _statusMessage(
    AppLocalizations l10n,
    TripState? state,
    bool isAwaitingAssignment,
  ) {
    if (state == null) {
      return l10n.tripRequestPendingDriver;
    }
    if (state == TripState.driverAssigned) {
      return l10n.tripRequestDriverAssigned;
    }
    if (state == TripState.driverDeclined) {
      return l10n.tripRequestDriverDeclined;
    }
    if (isAwaitingAssignment) {
      return l10n.tripRequestPendingDriver;
    }
    return l10n.tripRequestWaitingUpdate;
  }

  void _startWatchingTrip(String tripId) {
    developer.log(
      'A iniciar observação da viagem $tripId.',
      name: 'ClientTripWaitingScreen',
    );
    _tripSubscription?.cancel();
    _tripSubscription = ref.read(watchTripByIdProvider)(tripId).listen(
      _handleTripUpdate,
      onError: (error, stackTrace) {
        developer.log(
          'Erro ao observar viagem $tripId: $error',
          name: 'ClientTripWaitingScreen',
          stackTrace: stackTrace,
        );
      },
    );
  }

  void _handleTripUpdate(Trip? trip) {
    if (trip == null) {
      return;
    }
    setState(() {
      _trip = trip;
    });
    if (trip.state == TripState.driverDeclined) {
      developer.log(
        'Motorista recusou a viagem ${trip.id}. A aguardar nova atribuição.',
        name: 'ClientTripWaitingScreen',
      );
    }
    final isTripAcceptedOrLater = ref.read(isTripAcceptedOrLaterProvider);
    if (!isTripAcceptedOrLater(trip.state)) {
      return;
    }
    ref.read(tripDraftProvider.notifier).clear();
    ref.read(currentTripProvider.notifier).setTrip(trip);
    _navigateToCurrentTrip(trip);
  }

  void _confirmCancellation(Trip trip) {
    developer.log(
      'A confirmar cancelamento do pedido ${trip.id}.',
      name: 'ClientTripWaitingScreen',
    );
    final l10n = AppLocalizations.of(context);
    showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(l10n.tripRequestCancelTitle),
          content: Text(l10n.tripRequestCancelDescription),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(l10n.tripRequestCancelKeep),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                ref
                    .read(tripRequestCancellationProvider.notifier)
                    .cancelRequest(trip);
              },
              child: Text(l10n.tripRequestCancelConfirm),
            ),
          ],
        );
      },
    );
  }

  void _navigateToCurrentTrip(Trip trip) {
    if (!mounted) {
      return;
    }
    developer.log(
      'CRITICAL: A navegar para /client/trip/current. Estado: ${trip.state.name}.',
      name: 'ClientTripWaitingScreen',
      level: 1000,
    );
    Navigator.of(context).pushNamedAndRemoveUntil(
      '/client/trip/current',
      (route) => false,
    );
  }

  void _navigateToPreview() {
    if (!mounted) {
      return;
    }
    Navigator.of(context).pushNamedAndRemoveUntil(
      '/client/trip/preview',
      (route) => false,
    );
  }

  @override
  void dispose() {
    _tripSubscription?.cancel();
    super.dispose();
  }
}
