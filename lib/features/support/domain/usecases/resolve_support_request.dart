import '../repositories/support_request_repository.dart';

class ResolveSupportRequest {
  const ResolveSupportRequest(this._repository);

  final SupportRequestRepository _repository;

  Future<void> call({required String requestId}) {
    return _repository.resolveRequest(requestId: requestId);
  }
}
