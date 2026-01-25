import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/special_day.dart';

class SpecialDayFirestoreMapper {
  const SpecialDayFirestoreMapper();

  SpecialDay fromJson(Map<String, dynamic> json, {required String id}) {
    return SpecialDay(
      id: id,
      date: _mapDate(json['date']) ?? DateTime(1970, 1, 1),
      coefficientOverride:
          (json['coefficientOverride'] as num?)?.toDouble() ?? 1.0,
      label: json['label'] as String? ?? '',
    );
  }

  DateTime? _mapDate(Object? value) {
    if (value is Timestamp) {
      return value.toDate();
    }
    if (value is DateTime) {
      return value;
    }
    if (value is String) {
      return DateTime.tryParse(value);
    }
    return null;
  }
}
