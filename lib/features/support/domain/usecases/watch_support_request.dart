import '../entities/support_request.dart';
import '../repositories/support_request_repository.dart';

class WatchSupportRequest {
  const WatchSupportRequest(this._repository);

  final SupportRequestRepository _repository;

  Stream<SupportRequest?> call(String requestId) {
    return _repository.watchRequest(requestId);
  }
}
