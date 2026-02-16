class FirestoreValidationResult {
  FirestoreValidationResult({
    List<String>? criticalIssues,
    List<String>? warnings,
  }) : criticalIssues = criticalIssues ?? <String>[],
       warnings = warnings ?? <String>[];

  const FirestoreValidationResult.valid()
    : criticalIssues = const <String>[],
      warnings = const <String>[];

  final List<String> criticalIssues;
  final List<String> warnings;

  bool get isValid => criticalIssues.isEmpty;

  bool get hasWarnings => warnings.isNotEmpty;

  FirestoreValidationResult merge(FirestoreValidationResult other) {
    return FirestoreValidationResult(
      criticalIssues: [...criticalIssues, ...other.criticalIssues],
      warnings: [...warnings, ...other.warnings],
    );
  }
}
