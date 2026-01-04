import 'dart:developer';

import '../repositories/session_repository.dart';
import '../../../profiles/domain/entities/user_profile.dart';

class WatchSessionUseCase {
  WatchSessionUseCase(this._repository);

  final SessionRepository _repository;

  Stream<UserProfile?> execute() {
    log('Session watch started.', name: 'WatchSessionUseCase');
    return _repository.watchSession();
  }
}
