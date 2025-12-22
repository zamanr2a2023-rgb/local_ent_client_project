class Failure implements Exception {
  Failure(
    this.message, {
    this.code,
  });

  final String message;
  final String? code;

  @override
  String toString() => 'Failure(code: $code, message: $message)';
}
