import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../app/presentation/navigation/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../app/ui/components/app_button.dart';
import '../../../../app/ui/components/rating_stars.dart';
import '../../../../core/domain/value_objects/money.dart';
import '../../../../core/services/currency_formatter.dart';
import '../../../auth/application/providers/auth_domain_providers.dart';
import '../../../trips/application/providers/trips_domain_providers.dart';
import '../../../trips/domain/entities/trip.dart';
import '../../../trips/domain/entities/trip_post_charge_extension_status.dart';
import '../../../trips/domain/entities/trip_state.dart';
import '../../../trips/presentation/models/trip_completion_route_args.dart';
import '../../../trips/presentation/models/trip_completion_ui_state.dart';
import '../../../trips/presentation/providers/trip_completion_handoff_provider.dart';
import '../../../trips/presentation/providers/trip_completion_trip_provider.dart';
import '../../../trips/presentation/widgets/post_charge_extension_countdown_text.dart';
import '../providers/client_post_charge_extension_action_controller.dart';
import '../providers/trip_rating_controller.dart';
import '../widgets/post_charge_extension_custom_duration_dialog.dart';
import '../widgets/post_charge_extension_duration_selector.dart';
import '../widgets/post_charge_extension_estimate_summary.dart';

class ClientTripCompletionScreen extends ConsumerStatefulWidget {
  const ClientTripCompletionScreen({
    super.key,
    required this.args,
  });

  final TripCompletionRouteArgs args;

  @override
  ConsumerState<ClientTripCompletionScreen> createState() {
    return _ClientTripCompletionScreenState();
  }
}

class _ClientTripCompletionScreenState
    extends ConsumerState<ClientTripCompletionScreen> {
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
            .preserve(snapshot, source: 'client_completion_args');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final tripId = widget.args.tripId.trim();
    if (tripId.isEmpty) {
      developer.log(
        'CRITICAL: ecrã final do cliente aberto sem tripId.',
        name: 'ClientTripCompletionScreen',
        level: 1000,
      );
      return _CompletionPopScope(
        routeName: AppRoutes.clientDashboard,
        child: const _CompletionErrorScaffold(
          title: 'Viagem indisponível',
          message: 'Não foi possível identificar a viagem finalizada.',
          routeName: AppRoutes.clientDashboard,
        ),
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
          'CRITICAL: falha ao observar viagem finalizada $tripId: $error. '
          'A usar snapshot preservado quando existir.',
          name: 'ClientTripCompletionScreen',
          stackTrace: stackTrace,
          level: 1000,
        );
        return fallbackTrip;
      },
      orElse: () => fallbackTrip,
    );
    final isLoading = trip == null && tripAsync.isLoading;
    final uiState = _resolver.forClient(trip, isLoading: isLoading);

    return _CompletionPopScope(
      routeName: AppRoutes.clientDashboard,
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
              ? _ClientLoadingOrErrorState(uiState: uiState, onHome: _goHome)
              : _ClientCompletionBody(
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
    ).pushNamedAndRemoveUntil(AppRoutes.clientDashboard, (route) => false);
  }
}

class _ClientCompletionBody extends ConsumerWidget {
  const _ClientCompletionBody({
    required this.trip,
    required this.uiState,
    required this.onHome,
  });

  final Trip trip;
  final TripCompletionUiState uiState;
  final VoidCallback onHome;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = Localizations.localeOf(context).toString();
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.s16),
      children: [
        _ClientHeader(trip: trip, uiState: uiState, locale: locale),
        const SizedBox(height: AppSpacing.s16),
        _TripSummaryCard(trip: trip, locale: locale),
        const SizedBox(height: AppSpacing.s16),
        if (uiState == TripCompletionUiState.cancelled) ...[
          _CancellationSummaryCard(trip: trip),
          const SizedBox(height: AppSpacing.s16),
          AppPrimaryButton(label: 'Voltar ao início', onPressed: onHome),
        ] else if (uiState == TripCompletionUiState.chargingPending)
          const _ChargingPendingCard()
        else ...[
          if (_shouldShowExtension(trip)) ...[
            _ClientExtensionCard(trip: trip),
            const SizedBox(height: AppSpacing.s16),
          ],
          _ReceiptSummaryCard(trip: trip, locale: locale),
          const SizedBox(height: AppSpacing.s16),
          _RatingCard(trip: trip),
          const SizedBox(height: AppSpacing.s16),
          OutlinedButton.icon(
            onPressed: () => Navigator.of(
              context,
            ).pushNamed(AppRoutes.clientTripDetail(trip.id)),
            icon: const Icon(Icons.receipt_long_outlined),
            label: const Text('Ver detalhe da viagem'),
          ),
          const SizedBox(height: AppSpacing.s8),
          AppPrimaryButton(label: 'Voltar ao início', onPressed: onHome),
        ],
      ],
    );
  }

  bool _shouldShowExtension(Trip trip) {
    return trip.state == TripState.chargeApplied &&
        trip.postChargeExtension.isActive &&
        trip.postChargeExtension.status != TripPostChargeExtensionStatus.closed;
  }
}

class _ClientHeader extends StatelessWidget {
  const _ClientHeader({
    required this.trip,
    required this.uiState,
    required this.locale,
  });

  final Trip trip;
  final TripCompletionUiState uiState;
  final String locale;

  @override
  Widget build(BuildContext context) {
    final title = switch (uiState) {
      TripCompletionUiState.chargingPending => 'A finalizar a viagem',
      TripCompletionUiState.cancelled => 'Viagem cancelada',
      TripCompletionUiState.driverPending => 'Pedido enviado',
      TripCompletionUiState.extensionActive => 'Tempo extra ativo',
      TripCompletionUiState.extensionChargeApplying => 'A fechar o tempo extra',
      TripCompletionUiState.clientPrompt ||
      TripCompletionUiState.chargedExtensionEligible => 'Viagem cobrada',
      _ => 'Viagem concluída',
    };
    final total = _formatTripTotal(trip, locale);
    final message = switch (uiState) {
      TripCompletionUiState.chargingPending =>
        'Estamos a calcular e aplicar a cobrança ao seu saldo.',
      TripCompletionUiState.cancelled => _cancellationMessage(trip),
      TripCompletionUiState.driverPending =>
        'O motorista recebeu o pedido de tempo extra.',
      TripCompletionUiState.extensionActive => _extensionActiveMessage(
        context,
        trip,
      ),
      TripCompletionUiState.extensionChargeApplying =>
        'Estamos a aplicar a cobrança do tempo extra ao saldo.',
      TripCompletionUiState.clientPrompt ||
      TripCompletionUiState.chargedExtensionEligible =>
        total == null
            ? 'Cobrança aplicada ao saldo.'
            : 'Total aplicado ao saldo: $total',
      _ => 'Obrigado por viajar connosco.',
    };
    return _HeroPanel(
      icon: uiState == TripCompletionUiState.chargingPending
          ? Icons.sync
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
      TripState.cancelledByClient => 'Cancelaste esta viagem.',
      TripState.cancelledByDriver => 'O motorista cancelou esta viagem.',
      _ => 'Esta viagem foi cancelada.',
    };
  }

  String _extensionActiveMessage(BuildContext context, Trip trip) {
    final targetAt =
        trip.postChargeExtension.currentCycle?.endsAt ??
        trip.postChargeExtension.nextActionAt;
    if (targetAt == null) {
      return 'O tempo extra está em curso.';
    }
    final formattedTime = DateFormat.Hm(
      Localizations.localeOf(context).toString(),
    ).format(targetAt);
    return 'Tempo extra em curso · termina às $formattedTime.';
  }
}

class _ClientExtensionCard extends ConsumerWidget {
  const _ClientExtensionCard({required this.trip});

  final Trip trip;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final flow = trip.postChargeExtension;
    final actionState = ref.watch(
      clientPostChargeExtensionActionControllerProvider,
    );
    final actionController = ref.read(
      clientPostChargeExtensionActionControllerProvider.notifier,
    );
    final locale = Localizations.localeOf(context).toString();
    final estimatePostChargeExtensionCharge = ref.read(
      estimatePostChargeExtensionChargeProvider,
    );
    Money estimateForMinutes(int minutes) {
      return estimatePostChargeExtensionCharge(
        pricingSnapshot: trip.pricingSnapshot,
        requestedMinutes: minutes,
      );
    }

    return _SectionCard(
      title: _extensionTitle(flow.status),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ...switch (flow.status) {
            TripPostChargeExtensionStatus.clientPrompt => [
              Text(
                'Pode pedir tempo extra ao motorista. A cobrança será feita por minuto, após aceitação.',
                style: AppTypography.body,
              ),
              const SizedBox(height: AppSpacing.s12),
              PostChargeExtensionDurationSelector(
                isSubmitting: actionState.isSubmitting,
                locale: locale,
                moneyFormatter: euroCurrencyFormatter,
                estimateForMinutes: estimateForMinutes,
                onSelectMinutes: (minutes) => actionController.requestDuration(
                  trip: trip,
                  durationMinutes: minutes,
                ),
                onCustomDuration: () => _promptCustomMinutes(
                  context: context,
                  locale: locale,
                  estimateForMinutes: estimateForMinutes,
                  onSubmit: (minutes) => actionController.requestDuration(
                    trip: trip,
                    durationMinutes: minutes,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.s12),
              OutlinedButton(
                onPressed: actionState.isSubmitting
                    ? null
                    : () => actionController.closeFlow(tripId: trip.id),
                child: const Text('Terminar sem prolongar'),
              ),
            ],
            TripPostChargeExtensionStatus.driverPending => [
              Text(
                'Pedido enviado ao motorista.',
                style: AppTypography.body,
              ),
              if (flow.currentCycle != null) ...[
                const SizedBox(height: AppSpacing.s8),
                PostChargeExtensionEstimateSummary(
                  requestedMinutes: flow.currentCycle!.requestedMinutes,
                  estimatedCharge: estimateForMinutes(
                    flow.currentCycle!.requestedMinutes,
                  ),
                  locale: locale,
                  moneyFormatter: euroCurrencyFormatter,
                ),
              ],
              const SizedBox(height: AppSpacing.s8),
              PostChargeExtensionCountdownText(
                targetAt: flow.nextActionAt,
                prefix: 'Tempo para resposta:',
                expiredText: 'A terminar pedido...',
                style: AppTypography.bodySmall.copyWith(color: AppColors.brand),
              ),
              const SizedBox(height: AppSpacing.s12),
              OutlinedButton(
                onPressed: actionState.isSubmitting
                    ? null
                    : () => actionController.closeFlow(tripId: trip.id),
                child: const Text('Cancelar pedido'),
              ),
            ],
            TripPostChargeExtensionStatus.active => [
              Text('O tempo extra está ativo.', style: AppTypography.body),
              const SizedBox(height: AppSpacing.s8),
              _TimestampCountdown(
                targetAt: flow.currentCycle?.endsAt ?? flow.nextActionAt,
              ),
              if (flow.currentCycle != null) ...[
                const SizedBox(height: AppSpacing.s8),
                PostChargeExtensionEstimateSummary(
                  requestedMinutes: flow.currentCycle!.requestedMinutes,
                  estimatedCharge: estimateForMinutes(
                    flow.currentCycle!.requestedMinutes,
                  ),
                  locale: locale,
                  moneyFormatter: euroCurrencyFormatter,
                ),
              ],
              const SizedBox(height: AppSpacing.s12),
              AppPrimaryButton(
                label: 'Terminar tempo extra',
                onPressed: actionState.isSubmitting
                    ? null
                    : () => actionController.endEarly(tripId: trip.id),
              ),
            ],
            TripPostChargeExtensionStatus.chargeApplying => [
              Text(
                'Estamos a aplicar a cobrança do tempo extra ao saldo.',
                style: AppTypography.body,
              ),
            ],
            TripPostChargeExtensionStatus.closed => [
              Text('Fluxo encerrado.', style: AppTypography.body),
            ],
          },
          if (actionState.isSubmitting) ...[
            const SizedBox(height: AppSpacing.s12),
            const LinearProgressIndicator(),
          ],
          if (actionState.errorMessage != null) ...[
            const SizedBox(height: AppSpacing.s8),
            Text(
              'Não foi possível atualizar o prolongamento.',
              style: AppTypography.bodySmall.copyWith(color: AppColors.error),
            ),
          ],
        ],
      ),
    );
  }

  String _extensionTitle(TripPostChargeExtensionStatus status) {
    return switch (status) {
      TripPostChargeExtensionStatus.clientPrompt => 'Precisa de mais tempo?',
      TripPostChargeExtensionStatus.driverPending => 'A aguardar motorista',
      TripPostChargeExtensionStatus.active => 'Tempo extra ativo',
      TripPostChargeExtensionStatus.chargeApplying =>
        'Cobrança do prolongamento',
      TripPostChargeExtensionStatus.closed => 'Prolongamento encerrado',
    };
  }

  Future<void> _promptCustomMinutes({
    required BuildContext context,
    required String locale,
    required Money Function(int minutes) estimateForMinutes,
    required ValueChanged<int> onSubmit,
  }) async {
    final minutes = await showDialog<int>(
      context: context,
      builder: (context) => PostChargeExtensionCustomDurationDialog(
        locale: locale,
        moneyFormatter: euroCurrencyFormatter,
        estimateForMinutes: estimateForMinutes,
      ),
    );
    if (minutes != null) {
      onSubmit(minutes);
    }
  }
}

class _RatingCard extends ConsumerWidget {
  const _RatingCard({required this.trip});

  final Trip trip;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ratingState = ref.watch(tripRatingControllerProvider(trip.id));
    final ratingController = ref.read(
      tripRatingControllerProvider(trip.id).notifier,
    );
    final clientId = ref.watch(getCurrentUserIdProvider)() ?? '';
    final existingRating = trip.rating;
    if (existingRating != null) {
      return _SectionCard(
        title: 'Avaliação enviada',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            RatingStars(rating: existingRating.stars),
            if ((existingRating.feedback ?? '').trim().isNotEmpty) ...[
              const SizedBox(height: AppSpacing.s8),
              Text(existingRating.feedback!.trim(), style: AppTypography.body),
            ],
          ],
        ),
      );
    }
    return _SectionCard(
      title: 'Como foi a viagem?',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Pode avaliar agora ou mais tarde.',
            style: AppTypography.bodySmall,
          ),
          const SizedBox(height: AppSpacing.s12),
          RatingStars(
            rating: ratingState.rating,
            onChanged: ratingController.updateRating,
          ),
          const SizedBox(height: AppSpacing.s12),
          TextField(
            maxLines: 3,
            maxLength: 500,
            maxLengthEnforcement: MaxLengthEnforcement.enforced,
            onChanged: ratingController.updateFeedback,
            decoration: const InputDecoration(
              labelText: 'Comentário opcional',
              hintText: 'Conte-nos como correu a viagem.',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: AppSpacing.s8),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: ratingState.isSubmitting
                      ? null
                      : ratingController.clearOutcome,
                  child: const Text('Ignorar por agora'),
                ),
              ),
              const SizedBox(width: AppSpacing.s12),
              Expanded(
                child: ElevatedButton(
                  onPressed: ratingState.isSubmitting || ratingState.rating == 0
                      ? null
                      : () => ratingController.submit(
                          trip: trip,
                          clientId: clientId,
                        ),
                  child: const Text('Avaliar'),
                ),
              ),
            ],
          ),
          if (ratingState.isSubmitting) ...[
            const SizedBox(height: AppSpacing.s12),
            const LinearProgressIndicator(),
          ],
          if (ratingState.errorCode != null) ...[
            const SizedBox(height: AppSpacing.s8),
            Text(
              'Não foi possível enviar a avaliação.',
              style: AppTypography.bodySmall.copyWith(color: AppColors.error),
            ),
          ],
        ],
      ),
    );
  }
}

class _ClientLoadingOrErrorState extends StatelessWidget {
  const _ClientLoadingOrErrorState({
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
          child: _HeroPanel(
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
            const _HeroPanel(
              icon: Icons.error_outline,
              title: 'Não foi possível carregar os detalhes da viagem',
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

class _CompletionPopScope extends StatelessWidget {
  const _CompletionPopScope({
    required this.routeName,
    required this.child,
  });

  final String routeName;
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
          routeName,
          (route) => false,
        );
      },
      child: child,
    );
  }
}

class _CompletionErrorScaffold extends StatelessWidget {
  const _CompletionErrorScaffold({
    required this.title,
    required this.message,
    required this.routeName,
  });

  final String title;
  final String message;
  final String routeName;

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
              _HeroPanel(
                icon: Icons.error_outline,
                title: title,
                message: message,
              ),
              const SizedBox(height: AppSpacing.s16),
              AppPrimaryButton(
                label: 'Voltar ao início',
                onPressed: () => Navigator.of(context).pushNamedAndRemoveUntil(
                  routeName,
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

class _HeroPanel extends StatelessWidget {
  const _HeroPanel({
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

class _SectionCard extends StatelessWidget {
  const _SectionCard({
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

class _TripSummaryCard extends StatelessWidget {
  const _TripSummaryCard({
    required this.trip,
    required this.locale,
  });

  final Trip trip;
  final String locale;

  @override
  Widget build(BuildContext context) {
    final driverName = trip.participants.driverSummary?.displayName.trim();
    return _SectionCard(
      title: 'Resumo',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _InfoRow(label: 'Destino', value: trip.destination.address),
          if (driverName != null && driverName.isNotEmpty)
            _InfoRow(label: 'Motorista', value: driverName),
          _InfoRow(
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

class _ReceiptSummaryCard extends StatelessWidget {
  const _ReceiptSummaryCard({
    required this.trip,
    required this.locale,
  });

  final Trip trip;
  final String locale;

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      title: 'Cobrança',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _InfoRow(
            label: 'Total',
            value: _formatTripTotal(trip, locale) ?? 'A atualizar',
          ),
          const _InfoRow(label: 'Método', value: 'Cobrança aplicada ao saldo'),
          _InfoRow(label: 'Destino', value: trip.destination.address),
        ],
      ),
    );
  }
}

class _CancellationSummaryCard extends StatelessWidget {
  const _CancellationSummaryCard({required this.trip});

  final Trip trip;

  @override
  Widget build(BuildContext context) {
    final reason = trip.cancellationInfo?.reason?.trim();
    return _SectionCard(
      title: 'Cancelamento',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Não há prolongamento disponível para viagens canceladas.',
            style: AppTypography.body,
          ),
          if (reason != null && reason.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.s8),
            _InfoRow(label: 'Motivo', value: reason),
          ],
        ],
      ),
    );
  }
}

class _ChargingPendingCard extends StatelessWidget {
  const _ChargingPendingCard();

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      title: 'Cobrança em curso',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Pode sair. Atualizaremos o histórico quando a cobrança terminar.',
            style: AppTypography.body,
          ),
          const SizedBox(height: AppSpacing.s12),
          const LinearProgressIndicator(),
        ],
      ),
    );
  }
}

class _TimestampCountdown extends StatelessWidget {
  const _TimestampCountdown({required this.targetAt});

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

class _InfoRow extends StatelessWidget {
  const _InfoRow({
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

String? _formatTripTotal(Trip trip, String locale) {
  final receipt = trip.receipt;
  if (receipt != null) {
    return euroCurrencyFormatter.formatMinor(
      receipt.totalMinor,
      locale: locale,
      sourceCurrency: trip.pricingSnapshot.base.currency,
    );
  }
  final estimatedTotal = trip.pricingSnapshot.estimatedTotal;
  if (estimatedTotal != null) {
    return euroCurrencyFormatter.formatMoney(estimatedTotal, locale: locale);
  }
  return null;
}
