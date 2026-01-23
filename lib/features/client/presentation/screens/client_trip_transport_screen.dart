import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/ui/components/app_button.dart';
import '../../domain/entities/transport_type.dart';
import '../providers/transport_step_provider.dart';
import '../providers/trip_draft_provider.dart';

class ClientTripTransportScreen extends ConsumerStatefulWidget {
  const ClientTripTransportScreen({super.key});

  @override
  ConsumerState<ClientTripTransportScreen> createState() {
    return _ClientTripTransportScreenState();
  }
}

class _ClientTripTransportScreenState
    extends ConsumerState<ClientTripTransportScreen> {
  @override
  void initState() {
    super.initState();
    ref.listen<TransportStepState>(
      transportStepProvider,
      (previous, next) {
        final draft = ref.read(tripDraftProvider);
        final selected = next.selectedType;
        if (selected != null &&
            draft?.transportType?.id != selected.id) {
          ref
              .read(tripDraftProvider.notifier)
              .updateTransportType(transportType: selected);
        }
        if (next.shouldApplyFallback && next.fallbackType != null) {
          ref.read(tripDraftProvider.notifier).updateTransportType(
                transportType: next.fallbackType!,
              );
          ref.read(transportStepProvider.notifier).markFallbackApplied();
        }
      },
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final draft = ref.read(tripDraftProvider);
      ref
          .read(transportStepProvider.notifier)
          .loadTypes(draft?.transportType);
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(transportStepProvider);
    final draft = ref.watch(tripDraftProvider);
    final numberFormat = NumberFormat.decimalPattern('pt_PT');
    final canProceed = (state.selectedType ?? draft?.transportType) != null &&
        draft?.pickupLatitude != null &&
        draft?.destinationLatitude != null;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tipo de transporte'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.s24),
        child: state.isLoading
            ? const Center(child: CircularProgressIndicator())
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Escolhe o tipo de transporte',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: AppSpacing.s8),
                  Text(
                    'O preço será ajustado com base no tipo selecionado.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  if (state.errorMessage != null) ...<Widget>[
                    const SizedBox(height: AppSpacing.s12),
                    Text(
                      state.errorMessage!,
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.copyWith(
                            color: Theme.of(context).colorScheme.error,
                          ),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.s16),
                  Expanded(
                    child: state.types.isEmpty
                        ? _EmptyTransportState(
                            fallbackType: state.fallbackType,
                          )
                        : ListView.separated(
                            itemCount: state.types.length,
                            separatorBuilder: (context, index) =>
                                const SizedBox(height: AppSpacing.s12),
                            itemBuilder: (context, index) {
                              final type = state.types[index];
                              final multiplierText = numberFormat
                                  .format(type.multiplier);
                              return _TransportTypeCard(
                                type: type,
                                multiplierText: multiplierText,
                                isSelected:
                                    state.selectedType?.id == type.id,
                                onTap: () {
                                  ref
                                      .read(transportStepProvider.notifier)
                                      .selectType(type);
                                },
                              );
                            },
                          ),
                  ),
                  const SizedBox(height: AppSpacing.s16),
                  AppPrimaryButton(
                    label: 'Continuar',
                    onPressed: canProceed
                        ? () {
                            Navigator.of(context)
                                .pushNamed('/client/trip/preview');
                          }
                        : null,
                  ),
                ],
              ),
      ),
    );
  }
}

class _TransportTypeCard extends StatelessWidget {
  const _TransportTypeCard({
    required this.type,
    required this.multiplierText,
    required this.isSelected,
    required this.onTap,
  });

  final TransportType type;
  final String multiplierText;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cardColor = isSelected ? AppColors.brand : AppColors.surface;
    final textColor =
        isSelected ? AppColors.surface : AppColors.textPrimary;
    final subtitleColor =
        isSelected ? AppColors.surface : AppColors.textSecondary;
    return Material(
      color: cardColor,
      borderRadius: BorderRadius.circular(AppSpacing.s16),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppSpacing.s16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      type.name,
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(color: textColor),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.s8,
                      vertical: AppSpacing.s4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.overlay,
                      borderRadius:
                          BorderRadius.circular(AppSpacing.s12),
                    ),
                    child: Text(
                      'x$multiplierText',
                      style: Theme.of(context)
                          .textTheme
                          .labelMedium
                          ?.copyWith(color: textColor),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.s8),
              Text(
                type.description,
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(color: subtitleColor),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyTransportState extends StatelessWidget {
  const _EmptyTransportState({required this.fallbackType});

  final TransportType? fallbackType;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          const Icon(
            Icons.directions_car_filled_outlined,
            size: AppSpacing.s48,
            color: AppColors.textSecondary,
          ),
          const SizedBox(height: AppSpacing.s16),
          Text(
            'Ainda não há tipos disponíveis.',
            style: Theme.of(context).textTheme.titleMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.s8),
          Text(
            fallbackType == null
                ? 'Vamos continuar com o modo standard.'
                : 'Vamos continuar com ${fallbackType!.name}.',
            style: Theme.of(context).textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
