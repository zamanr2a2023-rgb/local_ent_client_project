import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/transport_type.dart';
import '../providers/reservation_draft_provider.dart';
import '../providers/transport_step_provider.dart';
import '../widgets/transport_type_selection_view.dart';

class ClientReservationTransportScreen extends ConsumerStatefulWidget {
  const ClientReservationTransportScreen({super.key});

  @override
  ConsumerState<ClientReservationTransportScreen> createState() {
    return _ClientReservationTransportScreenState();
  }
}

class _ClientReservationTransportScreenState
    extends ConsumerState<ClientReservationTransportScreen> {
  late final ProviderSubscription<TransportStepState>
      _transportStepSubscription;

  @override
  void initState() {
    super.initState();
    _transportStepSubscription = ref.listenManual<TransportStepState>(
      transportStepProvider,
      (previous, next) {
        final draft = ref.read(reservationDraftProvider);
        final selected = next.selectedType;
        if (selected != null &&
            draft?.transportType?.id != selected.id) {
          ref
              .read(reservationDraftProvider.notifier)
              .updateTransportType(selected);
        }
        if (next.shouldApplyFallback && next.fallbackType != null) {
          ref
              .read(reservationDraftProvider.notifier)
              .updateTransportType(next.fallbackType!);
          ref.read(transportStepProvider.notifier).markFallbackApplied();
        }
      },
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final draft = ref.read(reservationDraftProvider);
      final currentSelection = draft?.transportType == null
          ? null
          : TransportType(
              id: draft!.transportType!.id,
              name: draft.transportType!.name,
              description: '',
              multiplier: 1,
            );
      ref
          .read(transportStepProvider.notifier)
          .loadTypes(currentSelection);
    });
  }

  @override
  void dispose() {
    _transportStepSubscription.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(transportStepProvider);
    final draft = ref.watch(reservationDraftProvider);
    final canProceed = (state.selectedType ?? draft?.transportType) != null;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tipo de transporte'),
      ),
      body: TransportTypeSelectionView(
        state: state,
        canProceed: canProceed,
        onSelect: (type) {
          ref.read(transportStepProvider.notifier).selectType(type);
        },
        onContinue: canProceed ? () => Navigator.of(context).pop() : null,
        title: 'Escolhe o tipo de transporte',
        description: 'Seleciona o tipo para a reserva agendada.',
        continueLabel: 'Confirmar',
      ),
    );
  }
}
