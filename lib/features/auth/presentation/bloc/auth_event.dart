abstract class AuthEvent {
  const AuthEvent();
}

class AuthSignInRequested extends AuthEvent {
  const AuthSignInRequested({
    required this.email,
    required this.password,
  });

  final String email;
  final String password;
}

class AuthErrorCleared extends AuthEvent {
  const AuthErrorCleared();
}
