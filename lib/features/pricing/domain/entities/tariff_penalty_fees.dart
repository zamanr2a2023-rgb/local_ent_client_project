import '../../../../core/domain/value_objects/money.dart';

class TariffPenaltyFees {
  final Money lateCancellation;
  final Money noShow;

  const TariffPenaltyFees({
    required this.lateCancellation,
    required this.noShow,
  });

  int get lateCancellationMinor => lateCancellation.amountMinor;

  int get noShowMinor => noShow.amountMinor;

  const TariffPenaltyFees.empty()
    : lateCancellation = const Money(
        amountMinor: 0,
        currency: CurrencyCode.eur,
      ),
      noShow = const Money(
        amountMinor: 0,
        currency: CurrencyCode.eur,
      );
}
