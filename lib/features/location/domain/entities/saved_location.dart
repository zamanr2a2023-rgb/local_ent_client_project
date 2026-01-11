import '../../../trips/domain/entities/geo_point.dart';

enum SavedLocationType { recent, favorite }

class SavedLocation {
  const SavedLocation({
    required this.id,
    required this.label,
    required this.address,
    required this.point,
    required this.type,
    this.lastUsedAt,
  });

  final String id;
  final String label;
  final String address;
  final GeoPoint point;
  final SavedLocationType type;
  final DateTime? lastUsedAt;

  SavedLocation copyWith({
    String? id,
    String? label,
    String? address,
    GeoPoint? point,
    SavedLocationType? type,
    DateTime? lastUsedAt,
  }) {
    return SavedLocation(
      id: id ?? this.id,
      label: label ?? this.label,
      address: address ?? this.address,
      point: point ?? this.point,
      type: type ?? this.type,
      lastUsedAt: lastUsedAt ?? this.lastUsedAt,
    );
  }
}
