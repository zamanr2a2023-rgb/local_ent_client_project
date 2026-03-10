import '../entities/support_request.dart';
import '../repositories/support_request_repository.dart';

class WatchSupportRequests {
  const WatchSupportRequests(this._repository);

  final SupportRequestRepository _repository;

  Stream<List<SupportRequest>> call() {
    return _repository.watchRequests();
  }
}
