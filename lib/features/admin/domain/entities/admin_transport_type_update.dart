import '../../../../core/domain/value_objects/money.dart';

class AdminTransportTypeUpdate {
  final String id;
  final String name;
  final String description;
  final Money baseFare;
  final int packagePriceMultiplierBasisPoints;

  const AdminTransportTypeUpdate({
    required this.id,
    required this.name,
    required this.description,
    required this.baseFare,
    required this.packagePriceMultiplierBasisPoints,
  });
}
