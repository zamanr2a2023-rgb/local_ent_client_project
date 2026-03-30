import '../../../../core/domain/value_objects/money.dart';

class AdminTransportTypeDraft {
  final String id;
  final String name;
  final String description;
  final Money initialBaseFare;

  const AdminTransportTypeDraft({
    required this.id,
    required this.name,
    required this.description,
    required this.initialBaseFare,
  });
}
