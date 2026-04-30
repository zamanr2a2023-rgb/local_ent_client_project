import '../entities/support_request.dart';
import '../repositories/support_request_repository.dart';

class WatchClientSupportRequests {
  const WatchClientSupportRequests(this._repository);

  final SupportRequestRepository _repository;

  Stream<List<SupportRequest>> call(String clientId) {
    return _repository.watchClientRequests(clientId);
  }
}
