import '../../domain/entities/transport_type.dart';

class TransportTypeFirestoreMapper {
  const TransportTypeFirestoreMapper();

  TransportType fromJson(
    Map<String, dynamic> json, {
    required String id,
  }) {
    return TransportType(
      id: id,
      name: json['name'] as String? ?? 'Standard',
      description: json['description'] as String? ?? '',
      packagePriceMultiplierBasisPoints:
          (json['packagePriceMultiplierBasisPoints'] as num?)?.toInt() ?? 10000,
    );
  }
}
