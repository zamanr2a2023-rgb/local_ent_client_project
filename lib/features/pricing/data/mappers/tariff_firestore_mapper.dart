import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/tariff.dart';

class TariffFirestoreMapper {
  const TariffFirestoreMapper();

  Tariff fromJson(Map<String, dynamic> json, {required String id}) {
    return Tariff(
      id: id,
      baseCents: json['baseCents'] as int? ?? 0,
      perKmCents: json['perKmCents'] as int? ?? 0,
      perMinCents: json['perMinCents'] as int? ?? 0,
      perWaitMinCents: json['perWaitMinCents'] as int? ?? 0,
      multipliers: _mapMultipliers(json['multipliers']),
      createdAt: _mapDate(json['createdAt']),
      updatedAt: _mapDate(json['updatedAt']),
    );
  }

  Map<String, dynamic> toCreateJson(Tariff tariff) {
    return {
      'baseCents': tariff.baseCents,
      'perKmCents': tariff.perKmCents,
      'perMinCents': tariff.perMinCents,
      'perWaitMinCents': tariff.perWaitMinCents,
      'multipliers': tariff.multipliers,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  Map<String, double> _mapMultipliers(Object? value) {
    if (value is Map) {
      return value.map((key, rawValue) {
        final parsed = rawValue is num ? rawValue.toDouble() : 1.0;
        return MapEntry(key.toString(), parsed);
      });
    }
    return {};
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
