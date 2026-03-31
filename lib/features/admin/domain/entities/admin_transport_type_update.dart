import '../../../../core/domain/value_objects/money.dart';

class AdminTransportTypeUpdate {
  final String id;
  final String name;
  final String description;
  final Money baseFare;

  const AdminTransportTypeUpdate({
    required this.id,
    required this.name,
    required this.description,
    required this.baseFare,
  });
}
