class AdminUserCreationException implements Exception {
  const AdminUserCreationException(this.message);

  final String message;

  @override
  String toString() => 'AdminUserCreationException(message: $message)';
}

class AdminUserEmailInUseException extends AdminUserCreationException {
  const AdminUserEmailInUseException(String email)
      : super('Email já utilizado: $email');
}

class AdminUserWeakPasswordException extends AdminUserCreationException {
  const AdminUserWeakPasswordException(String message) : super(message);
}

class AdminUserInvalidEmailException extends AdminUserCreationException {
  const AdminUserInvalidEmailException(String email)
      : super('Email inválido: $email');
}

class AdminUserOperationNotAllowedException extends AdminUserCreationException {
  const AdminUserOperationNotAllowedException()
      : super('Criação de utilizadores não permitida.');
}

class AdminUserCreationFailedException extends AdminUserCreationException {
  const AdminUserCreationFailedException([String? message])
      : super(message ?? 'Falha ao criar utilizador.');
}
