import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers/operational_incident_repository_provider.dart';
import '../../domain/usecases/operational_incident_usecases.dart';

final watchOperationalIncidentsProvider = Provider<WatchOperationalIncidents>((
  ref,
) {
  return WatchOperationalIncidents(
    ref.watch(operationalIncidentRepositoryProvider),
  );
});

final watchOperationalIncidentProvider = Provider<WatchOperationalIncident>((
  ref,
) {
  return WatchOperationalIncident(
    ref.watch(operationalIncidentRepositoryProvider),
  );
});

final watchOperationalIncidentEventsProvider =
    Provider<WatchOperationalIncidentEvents>((ref) {
      return WatchOperationalIncidentEvents(
        ref.watch(operationalIncidentRepositoryProvider),
      );
    });

final watchOperationalIncidentApprovalProvider =
    Provider<WatchOperationalIncidentApproval>((ref) {
      return WatchOperationalIncidentApproval(
        ref.watch(operationalIncidentRepositoryProvider),
      );
    });

final watchEligibleOperationalCandidatesProvider =
    Provider<WatchEligibleOperationalCandidates>((ref) {
      return WatchEligibleOperationalCandidates(
        ref.watch(operationalIncidentRepositoryProvider),
      );
    });

final reviewOperationalIncidentProvider = Provider<ReviewOperationalIncident>((
  ref,
) {
  return ReviewOperationalIncident(
    ref.watch(operationalIncidentRepositoryProvider),
  );
});

final approveOperationalRepositionProvider =
    Provider<ApproveOperationalReposition>((ref) {
      return ApproveOperationalReposition(
        ref.watch(operationalIncidentRepositoryProvider),
      );
    });
