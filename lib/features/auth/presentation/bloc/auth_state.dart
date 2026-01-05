import '../../../profiles/domain/entities/user_profile.dart';
import 'auth_failure_reason.dart';

abstract class AuthState {
  const AuthState();
}

class AuthInitial extends AuthState {
  const AuthInitial();
}

class AuthLoading extends AuthState {
  const AuthLoading();
}

class AuthFailure extends AuthState {
  const AuthFailure(this.reason);

  final AuthFailureReason reason;
}

class AuthSuccess extends AuthState {
  const AuthSuccess(this.profile);

  final UserProfile profile;
}
