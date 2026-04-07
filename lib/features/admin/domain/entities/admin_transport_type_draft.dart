import '../../../../core/domain/value_objects/money.dart';

class AdminTransportTypeDraft {
  final String name;
  final String description;
  final Money initialBaseFare;
  final int packagePriceMultiplierBasisPoints;

  const AdminTransportTypeDraft({
    required this.name,
    required this.description,
    required this.initialBaseFare,
    required this.packagePriceMultiplierBasisPoints,
  });
}
