import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/domain/entities/manager_permission.dart';
import '../../../auth/domain/entities/profile_role.dart';
import '../../../auth/presentation/providers/current_user_profile_provider.dart';
import '../../../auth/presentation/providers/manager_permissions_provider.dart';
import '../../application/providers/operational_incident_domain_providers.dart';
import '../../domain/entities/operational_incident.dart';
import '../../domain/entities/operational_incident_event.dart';
import '../../domain/entities/operational_movement_approval.dart';
import '../../domain/entities/operational_reposition_candidate.dart';

final operationalIncidentsProvider = StreamProvider<List<OperationalIncident>>((
  ref,
) {
  return ref.watch(watchOperationalIncidentsProvider)();
});

final operationalIncidentProvider =
    StreamProvider.family<OperationalIncident?, String>((ref, incidentId) {
      return ref.watch(watchOperationalIncidentProvider)(incidentId);
    });

final operationalIncidentEventsProvider =
    StreamProvider.family<List<OperationalIncidentEvent>, String>((
      ref,
      incidentId,
    ) {
      return ref.watch(watchOperationalIncidentEventsProvider)(incidentId);
    });

final operationalIncidentApprovalProvider =
    StreamProvider.family<OperationalMovementApproval?, String>((
      ref,
      incidentId,
    ) {
      return ref.watch(watchOperationalIncidentApprovalProvider)(incidentId);
    });

final operationalRepositionCandidatesProvider =
    StreamProvider<List<OperationalRepositionCandidate>>((ref) {
      return ref.watch(watchEligibleOperationalCandidatesProvider)();
    });

final operationalIncidentCanReviewProvider = Provider<bool>((ref) {
  final canUpdateTripSupport = ref.watch(
    managerCanAccessProvider(ManagerPermission.updateTripSupport),
  );
  final profileAsync = ref.watch(currentUserProfileProvider);
  return profileAsync.maybeWhen(
    data: (profile) {
      if (profile == null) {
        return false;
      }
      if (profile.role == ProfileRole.admin) {
        return true;
      }
      return profile.role == ProfileRole.manager && canUpdateTripSupport;
    },
    orElse: () => false,
  );
});
