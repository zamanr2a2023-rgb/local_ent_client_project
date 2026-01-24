import '../../domain/entities/client_profile.dart';

class ClientProfileFirestoreMapper {
  const ClientProfileFirestoreMapper();

  ClientProfile fromJson(Map<String, dynamic> json, String id) {
    return ClientProfile(
      id: id,
      name: json['name'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      email: json['email'] as String? ?? '',
      isActive: json['isActive'] as bool? ?? false,
    );
  }
}
