import '../entities/password_help_request_result.dart';
import '../repositories/auth_repository.dart';

class RequestPasswordHelp {
  const RequestPasswordHelp(this._repository);

  final AuthRepository _repository;

  Future<PasswordHelpRequestResult> call({required String emailOrLogin}) {
    return _repository.requestPasswordHelp(emailOrLogin: emailOrLogin);
  }
}
