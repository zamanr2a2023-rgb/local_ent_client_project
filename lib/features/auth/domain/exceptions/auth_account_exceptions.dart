class AuthAccountException implements Exception {
  const AuthAccountException(this.message);

  final String message;

  @override
  String toString() => 'AuthAccountException(message: $message)';
}

class AuthWrongCurrentPasswordException extends AuthAccountException {
  const AuthWrongCurrentPasswordException()
    : super('Palavra-passe atual inválida.');
}

class AuthWeakPasswordException extends AuthAccountException {
  const AuthWeakPasswordException()
    : super('A nova palavra-passe não cumpre a política.');
}

class AuthRequiresRecentLoginException extends AuthAccountException {
  const AuthRequiresRecentLoginException()
    : super('É necessário autenticar novamente para concluir esta ação.');
}

class AuthPasswordProviderUnsupportedException extends AuthAccountException {
  const AuthPasswordProviderUnsupportedException()
    : super('Esta conta não suporta alteração de palavra-passe neste fluxo.');
}

class AuthPasswordHelpRequestException extends AuthAccountException {
  const AuthPasswordHelpRequestException()
    : super('Falha ao submeter pedido de ajuda para palavra-passe.');
}
