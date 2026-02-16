import '../../../../core/domain/value_objects/money.dart';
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
      discountPercentGlobal: (json['discountPercentGlobal'] as num?)
          ?.toDouble(),
      discountPercentByTime: (json['discountPercentByTime'] as num?)
          ?.toDouble(),
      discountPercentByDistance: (json['discountPercentByDistance'] as num?)
          ?.toDouble(),
      discountFixed: json['discountFixed'] == null
          ? null
          : Money.fromJson(
              json['discountFixed'],
              fieldName: 'discountFixed',
            ),
    );
  }
}
