class FirestoreSchemaValidationException implements Exception {
  FirestoreSchemaValidationException({
    required this.path,
    required this.collectionKey,
    required this.issues,
  });

  final String path;
  final String collectionKey;
  final List<String> issues;

  @override
  String toString() {
    return 'FirestoreSchemaValidationException($collectionKey @ $path): ${issues.join('; ')}';
  }
}
