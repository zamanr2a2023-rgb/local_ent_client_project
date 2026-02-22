import '../../../../core/domain/value_objects/money.dart';

class TariffDistanceTier {
  final int startMetersInclusive;
  final int? endMetersExclusive;
  final Money perKm;

  const TariffDistanceTier({
    required this.startMetersInclusive,
    required this.endMetersExclusive,
    required this.perKm,
  });
}
