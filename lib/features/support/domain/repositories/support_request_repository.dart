import '../entities/support_request.dart';

abstract class SupportRequestRepository {
  Stream<List<SupportRequest>> watchRequests();

  Future<void> resolveRequest({required String requestId});
}
