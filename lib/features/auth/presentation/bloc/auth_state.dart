import '../../domain/entities/user_account.dart';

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
  const AuthFailure(this.message);

  final String message;
}

class AuthSuccess extends AuthState {
  const AuthSuccess(this.account);

  final UserAccount account;
}
