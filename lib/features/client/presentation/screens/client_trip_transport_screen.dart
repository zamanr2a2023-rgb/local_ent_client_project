import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/app_localizations.dart';
import '../providers/transport_step_provider.dart';
import '../providers/trip_draft_provider.dart';
import '../../../../app/presentation/navigation/app_routes.dart';
import '../widgets/transport_type_selection_view.dart';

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
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final draft = ref.read(tripDraftProvider);
      ref.read(transportStepProvider.notifier).loadTypes(draft?.transportType);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    ref.listen<TransportStepState>(transportStepProvider, (previous, next) {
      final draft = ref.read(tripDraftProvider);
      final selected = next.selectedType;
      if (selected != null && draft?.transportType?.id != selected.id) {
        debugPrint(
          'ClientTripTransportScreen: sincronizar tipo selecionado: ${selected.id}',
        );
        ref
            .read(tripDraftProvider.notifier)
            .updateTransportType(transportType: selected);
      }
      if (next.shouldApplyFallback && next.fallbackType != null) {
        debugPrint('ClientTripTransportScreen: aplicar fallback de transporte');
        ref
            .read(tripDraftProvider.notifier)
            .updateTransportType(transportType: next.fallbackType!);
        ref.read(transportStepProvider.notifier).markFallbackApplied();
      }
    });
    final state = ref.watch(transportStepProvider);
    final draft = ref.watch(tripDraftProvider);

    final canProceed =
        (state.selectedType ?? draft?.transportType) != null &&
        draft?.pickupLatitude != null &&
        draft?.destinationLatitude != null;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.clientTripTransportTitle)),
      body: TransportTypeSelectionView(
        state: state,
        canProceed: canProceed,
        onSelect: (type) {
          ref.read(transportStepProvider.notifier).selectType(type);
        },
        onContinue: canProceed
            ? () {
                Navigator.of(context).pushNamed(AppRoutes.clientTripPreview);
              }
            : null,
        title: l10n.clientTripTransportSelectionTitle,
        description: l10n.clientTripTransportSelectionDescription,
        continueLabel: l10n.clientTripTransportContinue,
      ),
    );
  }
}
