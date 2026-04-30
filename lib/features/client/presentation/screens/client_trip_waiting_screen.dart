import 'dart:async';
import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../app/ui/components/app_button.dart';
import '../../../../core/services/preferences/destination_preference_entry.dart';
import '../../../../core/services/providers/recent_destinations_preferences_service_provider.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../fleet/domain/entities/vehicle.dart';
import '../../../trips/domain/entities/trip.dart';
import '../../../../app/presentation/navigation/app_routes.dart';
import '../../../trips/domain/entities/trip_driver_contact.dart';
import '../../../trips/domain/entities/trip_state.dart';
import '../../../trips/application/providers/trips_domain_providers.dart';
import '../../../trips/presentation/providers/current_trip_provider.dart';
import '../../../trips/presentation/providers/trip_driver_contact_provider.dart';
import '../../../trips/presentation/providers/trip_vehicle_provider.dart';
import '../../../support/application/providers/support_domain_providers.dart';
import '../formatters/client_trip_eta_presenter.dart';
import '../providers/current_trip_route_provider.dart';
import '../providers/trip_draft_provider.dart';
import '../providers/trip_request_cancellation_provider.dart';
import '../services/repeat_trip_request_coordinator.dart';
import '../widgets/trip_driver_info_card.dart';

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
  static const ClientTripEtaPresenter _etaPresenter = ClientTripEtaPresenter();
  StreamSubscription<Trip?>? _tripSubscription;
  Trip? _trip;
  String? _tripId;
  bool _quickRepeatPendingCancellation = false;
  DateTime? _waitingStartedAt;
  bool _isHandlingNoDriversAvailable = false;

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
    _waitingStartedAt = DateTime.now();
    _isHandlingNoDriversAvailable = false;
    _startWatchingTrip(args.tripId);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cancellationState = ref.watch(tripRequestCancellationProvider);
    ref.listen<TripRequestCancellationState>(tripRequestCancellationProvider, (
      previous,
      next,
    ) {
      if (next.didCancel) {
        developer.log(
          'Pedido de viagem cancelado. A regressar à pré-visualização.',
          name: 'ClientTripWaitingScreen',
        );
        ref.read(tripRequestCancellationProvider.notifier).clearOutcome();
        if (_quickRepeatPendingCancellation) {
          _quickRepeatPendingCancellation = false;
          _openQuickRepeatFlow();
          return;
        }
        _navigateBackAfterCancellation();
      } else if (next.errorMessage != null &&
          next.errorMessage != previous?.errorMessage) {
        _quickRepeatPendingCancellation = false;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.tripRequestCancelError)));
      }
    });
    final trip = _trip;
    final isAwaitingAssignment = trip != null
        ? ref.read(isTripAwaitingAssignmentProvider)(trip.state)
        : false;
    final statusMessage = _statusMessage(
      l10n,
      trip?.state,
      isAwaitingAssignment,
    );
    final routeState = ref.watch(currentTripRouteProvider);
    final etaMessage = _etaMessage(trip, routeState);
    final driverContactState = _watchDriverContact(trip);
    final vehicleState = _watchVehicle(trip);
    final driverInfo = _buildDriverInfo(
      l10n,
      trip,
      driverContactState,
      vehicleState,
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
              if (_shouldShowQuickRepeatAction(trip?.state)) ...[
                const SizedBox(height: AppSpacing.s12),
                OutlinedButton(
                  onPressed: cancellationState.isCancelling || trip == null
                      ? null
                      : () => _requestQuickRepeat(trip),
                  child: Text(l10n.tripRequestRepeatAction),
                ),
              ],
              if (etaMessage != null) ...[
                const SizedBox(height: AppSpacing.s8),
                Text(
                  etaMessage,
                  style: AppTypography.caption,
                  textAlign: TextAlign.center,
                ),
              ],
              if (driverInfo != null) ...[
                const SizedBox(height: AppSpacing.s16),
                driverInfo,
              ],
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
    if (state == TripState.driverAssignedWaitingAcceptance) {
      return l10n.tripRequestDriverAssigned;
    }
    if (state == TripState.driverDeclined) {
      return l10n.tripRequestDriverDeclined;
    }
    if (state == TripState.noDriversAvailable) {
      return l10n.tripRequestNoDriversAvailable;
    }
    if (isAwaitingAssignment) {
      return l10n.tripRequestPendingDriver;
    }
    return l10n.tripRequestWaitingUpdate;
  }

  String? _etaMessage(Trip? trip, CurrentTripRouteState routeState) {
    if (trip == null) {
      return null;
    }
    final l10n = AppLocalizations.of(context);
    return _etaPresenter.present(
      state: trip.state,
      hasAssignedDriver: trip.participants.driverId?.isNotEmpty ?? false,
      routeState: routeState,
      locale: Localizations.localeOf(context).toString(),
      copy: ClientTripEtaCopy(
        pickupReady: l10n.clientTripEtaPickupReady,
        pickupLoading: l10n.clientTripEtaPickupLoading,
        pickupUnavailable: l10n.clientTripEtaPickupUnavailable,
        destinationReady: l10n.clientTripEtaDestinationReady,
        destinationLoading: l10n.clientTripEtaDestinationLoading,
        destinationUnavailable: l10n.clientTripEtaDestinationUnavailable,
      ),
    );
  }

  bool _supportsClientTrackingEta(Trip trip) {
    if (trip.participants.driverId?.isEmpty ?? true) {
      return false;
    }
    switch (trip.state) {
      case TripState.driverAssignedWaitingAcceptance:
      case TripState.driverAccepted:
      case TripState.driverEnRoute:
      case TripState.inTrip:
        return true;
      case TripState.requested:
      case TripState.driverDeclined:
      case TripState.driverArrived:
      case TripState.arrivedDestination:
      case TripState.extensionWindow:
      case TripState.noDriversAvailable:
      case TripState.cancelledByClient:
      case TripState.cancelledByDriver:
      case TripState.noShow:
      case TripState.completed:
      case TripState.chargeApplied:
        return false;
    }
  }

  bool _shouldShowQuickRepeatAction(TripState? state) {
    if (state == null) {
      return false;
    }
    switch (state) {
      case TripState.driverDeclined:
      case TripState.cancelledByClient:
        return true;
      case TripState.requested:
      case TripState.driverAssignedWaitingAcceptance:
      case TripState.driverAccepted:
      case TripState.driverEnRoute:
      case TripState.driverArrived:
      case TripState.inTrip:
      case TripState.arrivedDestination:
      case TripState.extensionWindow:
      case TripState.noDriversAvailable:
      case TripState.cancelledByDriver:
      case TripState.noShow:
      case TripState.completed:
      case TripState.chargeApplied:
        return false;
    }
  }

  void _requestQuickRepeat(Trip? trip) {
    if (trip == null) {
      return;
    }
    developer.log(
      'Cliente a iniciar repetição rápida da viagem ${trip.id} '
      '(estado=${trip.state.name}).',
      name: 'ClientTripWaitingScreen',
      level: 1000,
    );
    final prepared =
        RepeatTripRequestCoordinator(
          ref,
        ).prepareDraftFromTripRoute(
          trip: trip,
          source: 'client_trip_waiting_${trip.state.name}',
        );
    if (!prepared) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context).clientTripReuseRouteError,
          ),
        ),
      );
      return;
    }
    final isAwaitingAssignment = ref.read(isTripAwaitingAssignmentProvider)(
      trip.state,
    );
    if (!isAwaitingAssignment) {
      _openQuickRepeatFlow();
      return;
    }
    _quickRepeatPendingCancellation = true;
    ref.read(tripRequestCancellationProvider.notifier).cancelRequest(trip);
  }

  void _startWatchingTrip(String tripId) {
    developer.log(
      'A iniciar observação da viagem $tripId.',
      name: 'ClientTripWaitingScreen',
    );
    _tripSubscription?.cancel();
    _tripSubscription = ref
        .read(watchTripByIdProvider)(tripId)
        .listen(
          _handleTripUpdate,
          onError: (Object error, StackTrace stackTrace) {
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
    _syncCurrentTripForEta(trip);
    setState(() {
      _trip = trip;
    });
    if (trip.state == TripState.driverDeclined) {
      developer.log(
        'Motorista recusou a viagem ${trip.id}. A aguardar nova atribuição.',
        name: 'ClientTripWaitingScreen',
      );
    }
    if (trip.state == TripState.noDriversAvailable) {
      unawaited(_handleNoDriversAvailable(trip));
      return;
    }
    final isTripAcceptedOrLater = ref.read(isTripAcceptedOrLaterProvider);
    if (!isTripAcceptedOrLater(trip.state)) {
      return;
    }
    ref.read(tripDraftProvider.notifier).clear();
    ref.read(currentTripProvider.notifier).setTrip(trip);
    _navigateToCurrentTrip(trip);
  }

  void _syncCurrentTripForEta(Trip trip) {
    final currentTrip = ref.read(currentTripProvider);
    if (_supportsClientTrackingEta(trip)) {
      ref.read(currentTripProvider.notifier).setTrip(trip);
      return;
    }
    if (currentTrip?.id == trip.id) {
      ref.read(currentTripProvider.notifier).clear();
    }
  }

  Future<void> _handleNoDriversAvailable(Trip trip) async {
    if (_isHandlingNoDriversAvailable) {
      return;
    }
    _isHandlingNoDriversAvailable = true;
    developer.log(
      'Sem motoristas disponíveis para a viagem ${trip.id}. '
      'Motivo=${trip.unfulfilledReason ?? 'indisponível'}.',
      name: 'ClientTripWaitingScreen',
      level: 1000,
    );
    await _saveNoDriversDestination(trip);
    final waitingStartedAt = _waitingStartedAt ?? DateTime.now();
    final elapsed = DateTime.now().difference(waitingStartedAt);
    final remainingDelay = const Duration(seconds: 10) - elapsed;
    if (remainingDelay > Duration.zero) {
      await Future<void>.delayed(remainingDelay);
    }
    if (!mounted ||
        _trip?.id != trip.id ||
        _trip?.state != TripState.noDriversAvailable) {
      _isHandlingNoDriversAvailable = false;
      return;
    }
    final l10n = AppLocalizations.of(context);
    final supportPhone =
        ref
            .read(supportContactConfigStreamProvider)
            .valueOrNull
            ?.supportPhone
            .trim() ??
        '';
    await showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(l10n.tripRequestNoDriversDialogTitle),
          content: Text(
            supportPhone.isEmpty
                ? l10n.tripRequestNoDriversDialogBody
                : l10n.tripRequestNoDriversDialogBodyWithPhone(supportPhone),
          ),
          actions: <Widget>[
            if (supportPhone.isNotEmpty)
              TextButton(
                onPressed: () {
                  unawaited(_openSupportPhoneCall(supportPhone));
                  Navigator.of(context).pop();
                },
                child: Text(l10n.tripRequestSupportCallAction),
              ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(l10n.closeActionLabel),
            ),
          ],
        );
      },
    );
    if (mounted) {
      _navigateToDashboard();
    }
    _isHandlingNoDriversAvailable = false;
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

  Future<void> _saveNoDriversDestination(Trip trip) async {
    final clientId = trip.participants.clientId.trim();
    final address = trip.destination.address.trim();
    if (clientId.isEmpty || address.isEmpty) {
      developer.log(
        'Destino sem motoristas não guardado por dados incompletos '
        '(trip=${trip.id}).',
        name: 'ClientTripWaitingScreen',
      );
      return;
    }
    final destination = DestinationPreferenceEntry(
      latitude: trip.destination.latitude,
      longitude: trip.destination.longitude,
      formattedAddress: address,
    );
    final preferences = ref.read(recentDestinationsPreferencesServiceProvider);
    await preferences.writeFailedDestination(
      clientId: clientId,
      destination: destination,
    );
    developer.log(
      'CRITICAL: destino falhado guardado para próxima interação '
      '(trip=${trip.id}, clientId=$clientId, source=noDriversAvailable, '
      'key=${preferences.destinationKey(destination)}).',
      name: 'ClientTripWaitingScreen',
      level: 1000,
    );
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
    Navigator.of(
      context,
    ).pushNamedAndRemoveUntil(AppRoutes.clientTripCurrent, (route) => false);
  }

  Future<void> _navigateBackAfterCancellation() async {
    if (!mounted) {
      return;
    }
    final navigator = Navigator.of(context);
    final didPop = await navigator.maybePop();
    if (didPop) {
      return;
    }
    await navigator.pushReplacementNamed(AppRoutes.clientTripPreview);
  }

  void _openQuickRepeatFlow() {
    if (!mounted) {
      return;
    }
    developer.log(
      'A abrir fluxo rápido de pedido com percurso reaproveitado.',
      name: 'ClientTripWaitingScreen',
      level: 1000,
    );
    Navigator.of(context).pushReplacementNamed(AppRoutes.clientTripTransport);
  }

  void _navigateToDashboard() {
    if (!mounted) {
      return;
    }
    Navigator.of(
      context,
    ).pushNamedAndRemoveUntil(AppRoutes.clientDashboard, (route) => false);
  }

  AsyncValue<TripDriverContact?> _watchDriverContact(Trip? trip) {
    final driverId = trip?.participants.driverId;
    if (trip == null || driverId == null || driverId.isEmpty) {
      return const AsyncValue<TripDriverContact?>.data(null);
    }
    return ref.watch(
      tripDriverContactProvider(
        TripDriverContactRequest(tripId: trip.id, driverId: driverId),
      ),
    );
  }

  Widget? _buildDriverInfo(
    AppLocalizations l10n,
    Trip? trip,
    AsyncValue<TripDriverContact?> driverContactState,
    AsyncValue<Vehicle?> vehicleState,
  ) {
    if (trip == null ||
        trip.state != TripState.driverAssignedWaitingAcceptance) {
      return null;
    }
    final driverContact = driverContactState.maybeWhen(
      data: (contact) => contact,
      orElse: () => null,
    );
    final driverName = driverContact?.name.isNotEmpty ?? false
        ? driverContact?.name
        : trip.participants.driverSummary?.displayName;
    final driverPhone = driverContact?.phone;
    final vehicle = vehicleState.maybeWhen(
      data: (value) => value,
      orElse: () => null,
    );
    final vehiclePlate =
        trip.participants.vehicleSummary?.plate ?? vehicle?.plate;
    final vehiclePhoto = vehicle?.photoUrl;
    final driverPhoto =
        driverContact?.photoUrl ?? trip.participants.driverSummary?.photoUrl;
    if ((driverName == null || driverName.isEmpty) &&
        (vehiclePlate == null || vehiclePlate.isEmpty) &&
        (driverPhone == null || driverPhone.isEmpty)) {
      return null;
    }
    return TripDriverInfoCard(
      driverName: driverName,
      vehicleName: vehicle?.model ?? trip.transportType.name,
      plateNumber: vehiclePlate,
      driverPhone: driverPhone,
      driverPhotoUrl: driverPhoto,
      vehiclePhotoUrl: vehiclePhoto,
    );
  }

  AsyncValue<Vehicle?> _watchVehicle(Trip? trip) {
    return ref.watch(tripVehicleProvider(trip?.participants.vehicleId));
  }

  @override
  void dispose() {
    _tripSubscription?.cancel();
    super.dispose();
  }
}
