import '../../domain/entities/transport_type.dart';

class TransportTypeFirestoreMapper {
  const TransportTypeFirestoreMapper();

  TransportType fromJson(
    Map<String, dynamic> json, {
    required String id,
  }) {
    final multiplierValue = json['multiplier'];
    return TransportType(
      id: id,
      name: json['name'] as String? ?? 'Standard',
      description: json['description'] as String? ?? '',
      multiplier:
          multiplierValue is num ? multiplierValue.toDouble() : 1.0,
    );
  }
}
