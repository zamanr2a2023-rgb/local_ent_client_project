import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/pricing_schedule.dart';

class PricingScheduleFirestoreMapper {
  const PricingScheduleFirestoreMapper();

  PricingSchedule fromJson(Map<String, dynamic> json, {required String id}) {
    return PricingSchedule(
      id: id,
      dateFrom: _mapDate(json['dateFrom']) ?? DateTime(1970, 1, 1),
      dateTo: _mapDate(json['dateTo']) ?? DateTime(1970, 1, 1),
      hourStart: json['hourStart'] as int? ?? 0,
      hourEnd: json['hourEnd'] as int? ?? 0,
      coefficient: (json['coefficient'] as num?)?.toDouble() ?? 1.0,
      label: json['label'] as String? ?? '',
      isActive: json['isActive'] as bool? ?? true,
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
