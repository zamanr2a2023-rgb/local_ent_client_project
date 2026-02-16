import 'firestore_validation_result.dart';
import 'firestore_value_validator.dart';

enum FirestoreValidationMode { read, write }

class FirestoreValidationBuilder {
  FirestoreValidationBuilder({
    required this.path,
    required this.collectionKey,
    required this.mode,
  });

  final String path;
  final String collectionKey;
  final FirestoreValidationMode mode;
  final FirestoreValueValidator _validator = FirestoreValueValidator();
  final List<String> _critical = <String>[];
  final List<String> _warnings = <String>[];

  FirestoreValidationResult build() {
    return FirestoreValidationResult(
      criticalIssues: _critical,
      warnings: _warnings,
    );
  }

  void requireString(
    Map<String, dynamic> data,
    String key, {
    bool allowFieldValue = false,
  }) {
    final value = data[key];
    final isValid = allowFieldValue
        ? _validator.isStringOrFieldValue(value)
        : _validator.isString(value);
    if (!isValid) {
      _critical.add('$key deve ser string.');
    }
  }

  void optionalString(
    Map<String, dynamic> data,
    String key, {
    bool allowFieldValue = false,
  }) {
    final value = data[key];
    if (value == null) {
      return;
    }
    final isValid = allowFieldValue
        ? _validator.isStringOrFieldValue(value)
        : _validator.isString(value);
    if (!isValid) {
      _warnings.add('$key deve ser string.');
    }
  }

  void requireNonEmptyString(Map<String, dynamic> data, String key) {
    final value = data[key];
    if (!_validator.isNonEmptyString(value)) {
      _critical.add('$key deve ser string não vazia.');
    }
  }

  void optionalNonEmptyString(Map<String, dynamic> data, String key) {
    final value = data[key];
    if (value == null) {
      return;
    }
    if (!_validator.isNonEmptyString(value)) {
      _warnings.add('$key deve ser string não vazia.');
    }
  }

  void requireBool(
    Map<String, dynamic> data,
    String key, {
    bool allowFieldValue = false,
  }) {
    final value = data[key];
    final isValid = allowFieldValue
        ? _validator.isBoolOrFieldValue(value)
        : _validator.isBool(value);
    if (!isValid) {
      _critical.add('$key deve ser booleano.');
    }
  }

  void optionalBool(
    Map<String, dynamic> data,
    String key, {
    bool allowFieldValue = false,
  }) {
    final value = data[key];
    if (value == null) {
      return;
    }
    final isValid = allowFieldValue
        ? _validator.isBoolOrFieldValue(value)
        : _validator.isBool(value);
    if (!isValid) {
      _warnings.add('$key deve ser booleano.');
    }
  }

  void requireNum(
    Map<String, dynamic> data,
    String key, {
    bool allowFieldValue = false,
  }) {
    final value = data[key];
    final isValid = allowFieldValue
        ? _validator.isNumOrFieldValue(value)
        : _validator.isNum(value);
    if (!isValid) {
      _critical.add('$key deve ser número.');
    }
  }

  void optionalNum(
    Map<String, dynamic> data,
    String key, {
    bool allowFieldValue = false,
  }) {
    final value = data[key];
    if (value == null) {
      return;
    }
    final isValid = allowFieldValue
        ? _validator.isNumOrFieldValue(value)
        : _validator.isNum(value);
    if (!isValid) {
      _warnings.add('$key deve ser número.');
    }
  }

  void requireInt(
    Map<String, dynamic> data,
    String key, {
    bool allowFieldValue = false,
  }) {
    final value = data[key];
    final isValid = allowFieldValue
        ? _validator.isNumOrFieldValue(value)
        : _validator.isInt(value);
    if (!isValid) {
      _critical.add('$key deve ser inteiro.');
    }
  }

  void optionalInt(
    Map<String, dynamic> data,
    String key, {
    bool allowFieldValue = false,
  }) {
    final value = data[key];
    if (value == null) {
      return;
    }
    final isValid = allowFieldValue
        ? _validator.isNumOrFieldValue(value)
        : _validator.isInt(value);
    if (!isValid) {
      _warnings.add('$key deve ser inteiro.');
    }
  }

  void requireTimestamp(Map<String, dynamic> data, String key) {
    final value = data[key];
    final isValid = mode == FirestoreValidationMode.write
        ? _validator.isTimestampOrFieldValue(value)
        : _validator.isTimestampLike(value);
    if (!isValid) {
      _critical.add('$key deve ser timestamp.');
    }
  }

  void optionalTimestamp(Map<String, dynamic> data, String key) {
    final value = data[key];
    if (value == null) {
      return;
    }
    final isValid = mode == FirestoreValidationMode.write
        ? _validator.isTimestampOrFieldValue(value)
        : _validator.isTimestampLike(value);
    if (!isValid) {
      _warnings.add('$key deve ser timestamp.');
    }
  }

  Map<String, dynamic>? requireMap(Map<String, dynamic> data, String key) {
    final value = data[key];
    if (value is Map) {
      return Map<String, dynamic>.from(value);
    }
    _critical.add('$key deve ser mapa.');
    return null;
  }

  Map<String, dynamic>? optionalMap(Map<String, dynamic> data, String key) {
    final value = data[key];
    if (value == null) {
      return null;
    }
    if (value is Map) {
      return Map<String, dynamic>.from(value);
    }
    _warnings.add('$key deve ser mapa.');
    return null;
  }

  List<dynamic>? requireList(Map<String, dynamic> data, String key) {
    final value = data[key];
    if (value is List) {
      return value;
    }
    _critical.add('$key deve ser lista.');
    return null;
  }

  List<dynamic>? optionalList(Map<String, dynamic> data, String key) {
    final value = data[key];
    if (value == null) {
      return null;
    }
    if (value is List) {
      return value;
    }
    _warnings.add('$key deve ser lista.');
    return null;
  }

  void warn(String message) {
    _warnings.add(message);
  }

  void critical(String message) {
    _critical.add(message);
  }
}
