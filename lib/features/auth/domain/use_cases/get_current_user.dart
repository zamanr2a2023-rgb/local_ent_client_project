import '../entities/user_account.dart';
import '../repositories/auth_repository.dart';

class GetCurrentUserUseCase {
  GetCurrentUserUseCase(this._repository);

  final AuthRepository _repository;

  UserAccount? execute() {
    return _repository.getCurrentUser();
  }
}
