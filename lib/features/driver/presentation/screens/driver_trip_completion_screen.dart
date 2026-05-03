import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../app/presentation/navigation/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../app/ui/components/app_button.dart';
import '../../../trips/domain/entities/trip.dart';
import '../../../trips/domain/entities/trip_post_charge_extension_closed_reason.dart';
import '../../../trips/domain/entities/trip_post_charge_extension_error_code.dart';
import '../../../trips/domain/entities/trip_post_charge_extension_status.dart';
import '../../../trips/domain/entities/trip_state.dart';
import '../../../trips/presentation/models/trip_completion_route_args.dart';
import '../../../trips/presentation/models/trip_completion_ui_state.dart';
import '../../../trips/presentation/providers/trip_completion_handoff_provider.dart';
import '../../../trips/presentation/providers/trip_completion_trip_provider.dart';
import '../../../trips/presentation/widgets/post_charge_extension_countdown_text.dart';
import '../providers/driver_post_charge_extension_action_controller.dart';

class DriverTripCompletionScreen extends ConsumerStatefulWidget {
  const DriverTripCompletionScreen({
    super.key,
    required this.args,
  });

  final TripCompletionRouteArgs args;

  @override
  ConsumerState<DriverTripCompletionScreen> createState() {
    return _DriverTripCompletionScreenState();
  }
}

class _DriverTripCompletionScreenState
    extends ConsumerState<DriverTripCompletionScreen> {
  static const _resolver = TripCompletionUiStateResolver();

  @override
  void initState() {
    super.initState();
    final snapshot = widget.args.snapshot;
    if (snapshot != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) {
          return;
        }
        ref
            .read(tripCompletionHandoffProvider.notifier)
            .preserve(snapshot, source: 'driver_completion_args');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final tripId = widget.args.tripId.trim();
    if (tripId.isEmpty) {
      developer.log(
        'CRITICAL: ecrã final do motorista aberto sem tripId.',
        name: 'DriverTripCompletionScreen',
        level: 1000,
      );
      return _DriverCompletionPopScope(
        child: const _DriverCompletionErrorScaffold(),
      );
    }

    final tripAsync = ref.watch(tripCompletionTripProvider(tripId));
    final fallbackTrip =
        widget.args.snapshot ??
        ref.watch(
          tripCompletionHandoffProvider.select((state) {
            return state[tripId];
          }),
        );
    final trip = tripAsync.maybeWhen(
      data: (value) => value ?? fallbackTrip,
      error: (error, stackTrace) {
        developer.log(
          'CRITICAL: falha ao observar viagem finalizada do motorista '
          '$tripId: $error. A usar snapshot preservado quando existir.',
          name: 'DriverTripCompletionScreen',
          stackTrace: stackTrace,
          level: 1000,
        );
        return fallbackTrip;
      },
      orElse: () => fallbackTrip,
    );
    final uiState = _resolver.forDriver(
      trip,
      isLoading: trip == null && tripAsync.isLoading,
    );

    return _DriverCompletionPopScope(
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          automaticallyImplyLeading: false,
          title: const Text('Fim da viagem'),
          actions: [
            IconButton(
              tooltip: 'Voltar ao início',
              onPressed: _goHome,
              icon: const Icon(Icons.dashboard_outlined),
            ),
          ],
        ),
        body: SafeArea(
          child: trip == null
              ? _DriverLoadingOrErrorState(uiState: uiState, onHome: _goHome)
              : _DriverCompletionBody(
                  trip: trip,
                  uiState: uiState,
                  onHome: _goHome,
                ),
        ),
      ),
    );
  }

  void _goHome() {
    Navigator.of(
      context,
    ).pushNamedAndRemoveUntil(AppRoutes.driverHome, (route) => false);
  }
}

class _DriverCompletionBody extends StatelessWidget {
  const _DriverCompletionBody({
    required this.trip,
    required this.uiState,
    required this.onHome,
  });

  final Trip trip;
  final TripCompletionUiState uiState;
  final VoidCallback onHome;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toString();
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.s16),
      children: [
        _DriverHeader(trip: trip, uiState: uiState),
        const SizedBox(height: AppSpacing.s16),
        _DriverTripSummaryCard(trip: trip, locale: locale),
        const SizedBox(height: AppSpacing.s16),
        if (uiState == TripCompletionUiState.cancelled)
          _DriverCancellationStatusCard(trip: trip)
        else
          _DriverChargeStatusCard(trip: trip, uiState: uiState),
        if (uiState != TripCompletionUiState.cancelled &&
            trip.state != TripState.completed &&
            (trip.postChargeExtension.exists ||
                trip.postChargeExtension.isActive)) ...[
          const SizedBox(height: AppSpacing.s16),
          _DriverExtensionStatusCard(trip: trip),
        ],
        const SizedBox(height: AppSpacing.s16),
        OutlinedButton.icon(
          onPressed: () => Navigator.of(
            context,
          ).pushNamed(AppRoutes.driverTripDetail(trip.id)),
          icon: const Icon(Icons.receipt_long_outlined),
          label: const Text('Ver detalhe da viagem'),
        ),
        const SizedBox(height: AppSpacing.s8),
        AppPrimaryButton(label: 'Voltar ao início', onPressed: onHome),
      ],
    );
  }
}

class _DriverHeader extends StatelessWidget {
  const _DriverHeader({
    required this.trip,
    required this.uiState,
  });

  final Trip trip;
  final TripCompletionUiState uiState;

  @override
  Widget build(BuildContext context) {
    final title = switch (uiState) {
      TripCompletionUiState.chargingPending => 'A finalizar cobrança',
      TripCompletionUiState.cancelled => 'Viagem cancelada',
      TripCompletionUiState.driverPending => 'Pedido de prolongamento recebido',
      TripCompletionUiState.clientPrompt => 'Cliente a decidir tempo extra',
      TripCompletionUiState.extensionActive => 'Tempo extra ativo',
      TripCompletionUiState.extensionChargeApplying =>
        'Cobrança do prolongamento em curso',
      TripCompletionUiState.extensionClosed => 'Cobrança aplicada',
      _ => 'Viagem concluída',
    };
    final message = switch (uiState) {
      TripCompletionUiState.chargingPending =>
        'Estamos a fechar a cobrança da viagem.',
      TripCompletionUiState.cancelled => _cancellationMessage(trip),
      TripCompletionUiState.clientPrompt =>
        'O cliente ainda pode pedir tempo extra. Se o pedido chegar, aparece aqui.',
      TripCompletionUiState.driverPending => _driverPendingMessage(trip),
      TripCompletionUiState.extensionActive => 'O cliente está em tempo extra.',
      TripCompletionUiState.extensionChargeApplying =>
        'Estamos a fechar a cobrança do tempo extra.',
      TripCompletionUiState.extensionClosed =>
        'A cobrança da viagem foi aplicada. Pode voltar ao início quando quiser.',
      _ =>
        'Pode voltar ao início. Se o cliente pedir tempo extra, o pedido continuará visível.',
    };
    return _DriverHeroPanel(
      icon: uiState == TripCompletionUiState.chargingPending
          ? Icons.sync
          : uiState == TripCompletionUiState.driverPending
          ? Icons.timer_outlined
          : Icons.check_circle_outline,
      title: title,
      message: message,
      showProgress:
          uiState == TripCompletionUiState.chargingPending ||
          uiState == TripCompletionUiState.extensionChargeApplying,
    );
  }

  String _cancellationMessage(Trip trip) {
    return switch (trip.state) {
      TripState.cancelledByClient => 'O cliente cancelou esta viagem.',
      TripState.cancelledByDriver => 'Cancelaste esta viagem.',
      _ => 'Esta viagem foi cancelada.',
    };
  }

  String _driverPendingMessage(Trip trip) {
    final minutes = trip.postChargeExtension.currentCycle?.requestedMinutes;
    if (minutes == null) {
      return 'O cliente pediu tempo extra. Responda antes do tempo terminar.';
    }
    return 'O cliente pediu mais $minutes minutos. Responda antes do tempo terminar.';
  }
}

class _DriverExtensionStatusCard extends ConsumerWidget {
  const _DriverExtensionStatusCard({required this.trip});

  final Trip trip;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final flow = trip.postChargeExtension;
    final actionState = ref.watch(
      driverPostChargeExtensionActionControllerProvider,
    );
    final actionController = ref.read(
      driverPostChargeExtensionActionControllerProvider.notifier,
    );
    return _DriverSectionCard(
      title: _title(flow.status),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ...switch (flow.status) {
            TripPostChargeExtensionStatus.driverPending => [
              Text(
                _pendingDescription(trip),
                style: AppTypography.body,
              ),
              const SizedBox(height: AppSpacing.s8),
              PostChargeExtensionCountdownText(
                targetAt: flow.nextActionAt,
                prefix: 'Tempo para responder:',
                expiredText: 'Pedido a expirar...',
                style: AppTypography.bodySmall.copyWith(color: AppColors.brand),
              ),
              const SizedBox(height: AppSpacing.s12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: actionState.isSubmitting
                          ? null
                          : () => actionController.respond(
                              trip: trip,
                              isAccepted: false,
                            ),
                      child: const Text('Recusar'),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.s12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: actionState.isSubmitting
                          ? null
                          : () => actionController.respond(
                              trip: trip,
                              isAccepted: true,
                            ),
                      child: const Text('Aceitar'),
                    ),
                  ),
                ],
              ),
            ],
            TripPostChargeExtensionStatus.active => [
              Text(
                'O pedido foi aceite e o cliente está a usar tempo extra.',
                style: AppTypography.body,
              ),
              const SizedBox(height: AppSpacing.s8),
              _DriverTimestampCountdown(
                targetAt: flow.currentCycle?.endsAt ?? flow.nextActionAt,
              ),
            ],
            TripPostChargeExtensionStatus.chargeApplying => [
              Text(
                'A cobrança do prolongamento está em curso.',
                style: AppTypography.body,
              ),
            ],
            TripPostChargeExtensionStatus.clientPrompt => [
              Text(
                'A viagem terminou e o cliente ainda pode pedir tempo extra.',
                style: AppTypography.body,
              ),
              if (flow.nextActionAt != null) ...[
                const SizedBox(height: AppSpacing.s8),
                PostChargeExtensionCountdownText(
                  targetAt: flow.nextActionAt,
                  prefix: 'Janela do cliente:',
                  expiredText: 'Janela a terminar...',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.brand,
                  ),
                ),
              ],
            ],
            TripPostChargeExtensionStatus.closed => [
              Text(_closedDescription(trip), style: AppTypography.body),
            ],
          },
          if (actionState.isSubmitting) ...[
            const SizedBox(height: AppSpacing.s12),
            const LinearProgressIndicator(),
          ],
          if (actionState.errorMessage != null) ...[
            const SizedBox(height: AppSpacing.s8),
            Text(
              'Não foi possível responder ao prolongamento.',
              style: AppTypography.bodySmall.copyWith(color: AppColors.error),
            ),
          ],
        ],
      ),
    );
  }

  String _title(TripPostChargeExtensionStatus status) {
    return switch (status) {
      TripPostChargeExtensionStatus.driverPending => 'Pedido de prolongamento',
      TripPostChargeExtensionStatus.active => 'Tempo extra ativo',
      TripPostChargeExtensionStatus.chargeApplying =>
        'Cobrança do prolongamento',
      TripPostChargeExtensionStatus.clientPrompt =>
        'A aguardar decisão do cliente',
      TripPostChargeExtensionStatus.closed => 'Fluxo encerrado',
    };
  }

  String _pendingDescription(Trip trip) {
    final minutes = trip.postChargeExtension.currentCycle?.requestedMinutes;
    if (minutes == null) {
      return 'O cliente pediu tempo extra.';
    }
    return 'O cliente pediu mais $minutes minutos.';
  }

  String _closedDescription(Trip trip) {
    final flow = trip.postChargeExtension;
    if (flow.lastErrorCode != null) {
      return 'O prolongamento terminou com erro: '
          '${_errorLabel(flow.lastErrorCode!)}.';
    }
    if (flow.completedCyclesCount > 0 || flow.history.isNotEmpty) {
      return 'Tempo extra encerrado. Ciclos concluídos: '
          '${flow.completedCyclesCount}.';
    }
    final reason = flow.closedReason;
    if (reason == null) {
      return 'Sem tempo extra ativo neste momento.';
    }
    return _closedReasonLabel(reason);
  }

  String _closedReasonLabel(TripPostChargeExtensionClosedReason reason) {
    switch (reason) {
      case TripPostChargeExtensionClosedReason.clientClosed:
        return 'O cliente fechou o tempo extra.';
      case TripPostChargeExtensionClosedReason.declinedByDriver:
        return 'O motorista recusou o pedido de tempo extra.';
      case TripPostChargeExtensionClosedReason.driverUnavailable:
        return 'O motorista ficou indisponível para tempo extra.';
      case TripPostChargeExtensionClosedReason.driverNoResponseTimeout:
        return 'O pedido expirou sem resposta do motorista.';
      case TripPostChargeExtensionClosedReason.chargeFailed:
        return 'A cobrança do tempo extra falhou.';
      case TripPostChargeExtensionClosedReason.maxCycles:
        return 'O limite de ciclos de tempo extra foi atingido.';
    }
  }

  String _errorLabel(TripPostChargeExtensionErrorCode code) {
    switch (code) {
      case TripPostChargeExtensionErrorCode.creditLimit:
        return 'limite de crédito';
      case TripPostChargeExtensionErrorCode.invalidState:
        return 'estado inválido';
      case TripPostChargeExtensionErrorCode.notOwner:
        return 'utilizador inválido';
      case TripPostChargeExtensionErrorCode.roleMismatch:
        return 'perfil inválido';
      case TripPostChargeExtensionErrorCode.alreadyProcessed:
        return 'pedido já processado';
      case TripPostChargeExtensionErrorCode.durationOutOfRange:
        return 'duração inválida';
      case TripPostChargeExtensionErrorCode.driverUnavailable:
        return 'motorista indisponível';
      case TripPostChargeExtensionErrorCode.driverNoResponseTimeout:
        return 'resposta expirada';
      case TripPostChargeExtensionErrorCode.paymentInternal:
        return 'erro de cobrança';
      case TripPostChargeExtensionErrorCode.validationFailed:
        return 'validação falhada';
    }
  }
}

class _DriverLoadingOrErrorState extends StatelessWidget {
  const _DriverLoadingOrErrorState({
    required this.uiState,
    required this.onHome,
  });

  final TripCompletionUiState uiState;
  final VoidCallback onHome;

  @override
  Widget build(BuildContext context) {
    if (uiState == TripCompletionUiState.loadingSnapshot) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.s24),
          child: _DriverHeroPanel(
            icon: Icons.sync,
            title: 'A abrir fim da viagem',
            message: 'A sincronizar os detalhes da viagem.',
            showProgress: true,
          ),
        ),
      );
    }
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const _DriverHeroPanel(
              icon: Icons.error_outline,
              title: 'Não foi possível carregar a viagem',
              message: 'Pode voltar ao início e consultar o histórico.',
            ),
            const SizedBox(height: AppSpacing.s16),
            AppPrimaryButton(label: 'Voltar ao início', onPressed: onHome),
          ],
        ),
      ),
    );
  }
}

class _DriverCompletionPopScope extends StatelessWidget {
  const _DriverCompletionPopScope({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) {
          return;
        }
        Navigator.of(context).pushNamedAndRemoveUntil(
          AppRoutes.driverHome,
          (route) => false,
        );
      },
      child: child,
    );
  }
}

class _DriverCompletionErrorScaffold extends StatelessWidget {
  const _DriverCompletionErrorScaffold();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const _DriverHeroPanel(
                icon: Icons.error_outline,
                title: 'Viagem indisponível',
                message: 'Não foi possível identificar a viagem finalizada.',
              ),
              const SizedBox(height: AppSpacing.s16),
              AppPrimaryButton(
                label: 'Voltar ao início',
                onPressed: () => Navigator.of(context).pushNamedAndRemoveUntil(
                  AppRoutes.driverHome,
                  (route) => false,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DriverHeroPanel extends StatelessWidget {
  const _DriverHeroPanel({
    required this.icon,
    required this.title,
    required this.message,
    this.showProgress = false,
  });

  final IconData icon;
  final String title;
  final String message;
  final bool showProgress;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.s24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.s12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.brand, size: AppSpacing.s32),
          const SizedBox(height: AppSpacing.s12),
          Text(title, style: AppTypography.headline),
          const SizedBox(height: AppSpacing.s8),
          Text(message, style: AppTypography.body),
          if (showProgress) ...[
            const SizedBox(height: AppSpacing.s16),
            const LinearProgressIndicator(),
          ],
        ],
      ),
    );
  }
}

class _DriverSectionCard extends StatelessWidget {
  const _DriverSectionCard({
    required this.title,
    required this.child,
  });

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.s16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.s12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTypography.title),
          const SizedBox(height: AppSpacing.s12),
          child,
        ],
      ),
    );
  }
}

class _DriverTripSummaryCard extends StatelessWidget {
  const _DriverTripSummaryCard({
    required this.trip,
    required this.locale,
  });

  final Trip trip;
  final String locale;

  @override
  Widget build(BuildContext context) {
    final clientName = trip.participants.clientSummary?.displayName.trim();
    return _DriverSectionCard(
      title: 'Resumo',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (clientName != null && clientName.isNotEmpty)
            _DriverInfoRow(label: 'Cliente', value: clientName),
          _DriverInfoRow(label: 'Recolha', value: trip.pickup.address),
          _DriverInfoRow(label: 'Destino', value: trip.destination.address),
          _DriverInfoRow(
            label: 'Data',
            value: DateFormat.yMMMd(locale).add_Hm().format(
              trip.timestamps.completedAt ??
                  trip.timestamps.updatedAt ??
                  DateTime.now(),
            ),
          ),
        ],
      ),
    );
  }
}

class _DriverChargeStatusCard extends StatelessWidget {
  const _DriverChargeStatusCard({
    required this.trip,
    required this.uiState,
  });

  final Trip trip;
  final TripCompletionUiState uiState;

  @override
  Widget build(BuildContext context) {
    final isCharging =
        trip.state == TripState.completed ||
        uiState == TripCompletionUiState.extensionChargeApplying;
    final title = isCharging ? 'Cobrança em curso' : 'Cobrança aplicada';
    final message = trip.state == TripState.completed
        ? 'A app está a confirmar o fecho financeiro da viagem.'
        : uiState == TripCompletionUiState.extensionChargeApplying
        ? 'A app está a confirmar a cobrança do tempo extra.'
        : 'A cobrança principal da viagem foi aplicada ao cliente.';
    return _DriverSectionCard(
      title: title,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(message, style: AppTypography.body),
          if (isCharging) ...[
            const SizedBox(height: AppSpacing.s12),
            const LinearProgressIndicator(),
          ],
        ],
      ),
    );
  }
}

class _DriverCancellationStatusCard extends StatelessWidget {
  const _DriverCancellationStatusCard({required this.trip});

  final Trip trip;

  @override
  Widget build(BuildContext context) {
    final reason = trip.cancellationInfo?.reason?.trim();
    return _DriverSectionCard(
      title: 'Cancelamento',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'A viagem foi encerrada sem prolongamento pós-cobrança.',
            style: AppTypography.body,
          ),
          if (reason != null && reason.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.s8),
            _DriverInfoRow(label: 'Motivo', value: reason),
          ],
        ],
      ),
    );
  }
}

class _DriverTimestampCountdown extends StatelessWidget {
  const _DriverTimestampCountdown({required this.targetAt});

  final DateTime? targetAt;

  @override
  Widget build(BuildContext context) {
    if (targetAt == null) {
      return Text('Tempo em atualização.', style: AppTypography.bodySmall);
    }
    final locale = Localizations.localeOf(context).toString();
    final formattedTime = DateFormat.Hm(locale).format(targetAt!);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PostChargeExtensionCountdownText(
          targetAt: targetAt,
          prefix: 'Faltam',
          expiredText: 'A fechar ciclo...',
          style: AppTypography.title.copyWith(color: AppColors.brand),
        ),
        const SizedBox(height: AppSpacing.s4),
        Text('Termina às $formattedTime', style: AppTypography.bodySmall),
      ],
    );
  }
}

class _DriverInfoRow extends StatelessWidget {
  const _DriverInfoRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 92,
            child: Text(
              label,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
          Expanded(child: Text(value, style: AppTypography.body)),
        ],
      ),
    );
  }
}
