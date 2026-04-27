import '../entities/support_request.dart';

abstract class SupportRequestRepository {
  Stream<List<SupportRequest>> watchRequests();

  Future<void> requestTicket({
    required String subject,
    required String message,
  });

  Future<void> resolveRequest({required String requestId});
}
