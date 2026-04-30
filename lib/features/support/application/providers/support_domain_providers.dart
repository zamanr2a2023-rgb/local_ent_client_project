import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/support_contact_config.dart';
import '../../domain/entities/support_request.dart';
import '../../domain/repositories/support_config_repository.dart';
import '../../domain/repositories/support_request_repository.dart';
import '../../domain/usecases/resolve_support_request.dart';
import '../../domain/usecases/request_support_ticket.dart';
import '../../domain/usecases/save_support_contact_config.dart';
import '../../domain/usecases/watch_support_contact_config.dart';
import '../../domain/usecases/watch_client_support_requests.dart';
import '../../domain/usecases/watch_support_request.dart';
import '../../domain/usecases/watch_support_requests.dart';

final supportConfigRepositoryProvider = Provider<SupportConfigRepository>((
  ref,
) {
  throw UnimplementedError('SupportConfigRepository deve ser fornecido.');
});

final supportRequestRepositoryProvider = Provider<SupportRequestRepository>((
  ref,
) {
  throw UnimplementedError('SupportRequestRepository deve ser fornecido.');
});

final watchSupportContactConfigProvider = Provider<WatchSupportContactConfig>((
  ref,
) {
  return WatchSupportContactConfig(ref.watch(supportConfigRepositoryProvider));
});

final saveSupportContactConfigProvider = Provider<SaveSupportContactConfig>((
  ref,
) {
  return SaveSupportContactConfig(ref.watch(supportConfigRepositoryProvider));
});

final watchSupportRequestsProvider = Provider<WatchSupportRequests>((ref) {
  return WatchSupportRequests(ref.watch(supportRequestRepositoryProvider));
});

final watchSupportRequestProvider = Provider<WatchSupportRequest>((ref) {
  return WatchSupportRequest(ref.watch(supportRequestRepositoryProvider));
});

final watchClientSupportRequestsProvider = Provider<WatchClientSupportRequests>(
  (ref) {
    return WatchClientSupportRequests(
      ref.watch(supportRequestRepositoryProvider),
    );
  },
);

final resolveSupportRequestProvider = Provider<ResolveSupportRequest>((ref) {
  return ResolveSupportRequest(ref.watch(supportRequestRepositoryProvider));
});

final requestSupportTicketProvider = Provider<RequestSupportTicket>((ref) {
  return RequestSupportTicket(ref.watch(supportRequestRepositoryProvider));
});

final supportContactConfigStreamProvider =
    StreamProvider<SupportContactConfig?>(
      (ref) {
        return ref.watch(watchSupportContactConfigProvider)();
      },
    );

final supportRequestsStreamProvider = StreamProvider<List<SupportRequest>>((
  ref,
) {
  return ref.watch(watchSupportRequestsProvider)();
});

final supportRequestStreamProvider =
    StreamProvider.family<SupportRequest?, String>((ref, requestId) {
      return ref.watch(watchSupportRequestProvider)(requestId);
    });

final clientSupportRequestsStreamProvider =
    StreamProvider.family<List<SupportRequest>, String>((ref, clientId) {
      return ref.watch(watchClientSupportRequestsProvider)(clientId);
    });
