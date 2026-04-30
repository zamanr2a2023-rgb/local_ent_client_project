import '../repositories/support_request_repository.dart';

class RequestSupportTicket {
  const RequestSupportTicket(this._repository);

  final SupportRequestRepository _repository;

  Future<void> call({
    required String subject,
    required String message,
  }) {
    return _repository.requestTicket(
      subject: subject,
      message: message,
    );
  }
}
