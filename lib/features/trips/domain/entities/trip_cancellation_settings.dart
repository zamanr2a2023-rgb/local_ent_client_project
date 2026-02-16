import '../../../../core/domain/value_objects/money.dart';

class TripCancellationSettings {
  final Money preArrivalFee;
  final Money postArrivalFee;
  final Money noShowFee;
  final int noShowMinutes;

  const TripCancellationSettings({
    required this.preArrivalFee,
    required this.postArrivalFee,
    required this.noShowFee,
    required this.noShowMinutes,
  });

  const TripCancellationSettings.free({this.noShowMinutes = 10})
    : preArrivalFee = const Money(amountMinor: 0, currency: CurrencyCode.eur),
      postArrivalFee = const Money(amountMinor: 0, currency: CurrencyCode.eur),
      noShowFee = const Money(amountMinor: 0, currency: CurrencyCode.eur);

  int get preArrivalFeeMinor => preArrivalFee.amountMinor;
  int get postArrivalFeeMinor => postArrivalFee.amountMinor;
  int get noShowFeeMinor => noShowFee.amountMinor;
}
