import '../entities/support_request.dart';

abstract class SupportRequestRepository {
  Stream<SupportRequest?> watchRequest(String requestId);

  Stream<List<SupportRequest>> watchRequests();

  Stream<List<SupportRequest>> watchClientRequests(String clientId);

  Future<void> requestTicket({
    required String subject,
    required String message,
  });

  Future<void> resolveRequest({required String requestId});
}
