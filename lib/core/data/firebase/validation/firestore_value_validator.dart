import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreValueValidator {
  bool isString(Object? value) => value is String;

  bool isNonEmptyString(Object? value) =>
      value is String && value.trim().isNotEmpty;

  bool isBool(Object? value) => value is bool;

  bool isNum(Object? value) => value is num;

  bool isInt(Object? value) => value is int;

  bool isMap(Object? value) => value is Map;

  bool isList(Object? value) => value is List;

  bool isFieldValue(Object? value) => value is FieldValue;

  bool isTimestampLike(Object? value) {
    return value is Timestamp || value is DateTime || value is String;
  }

  bool isTimestampOrFieldValue(Object? value) {
    return value is Timestamp || value is DateTime || value is FieldValue;
  }

  bool isNumOrFieldValue(Object? value) {
    return value is num || value is FieldValue;
  }

  bool isBoolOrFieldValue(Object? value) {
    return value is bool || value is FieldValue;
  }

  bool isStringOrFieldValue(Object? value) {
    return value is String || value is FieldValue;
  }
}
