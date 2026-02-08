import '../../../../core/domain/value_objects/money.dart';
import 'trip_cancellation_type.dart';

class TripCancellationQuote {
  final TripCancellationType type;
  final Money fee;

  const TripCancellationQuote({
    required this.type,
    required this.fee,
  });

  bool get isNoShow => type == TripCancellationType.noShow;

  bool get isFree => fee.amountMinor == 0;

  int get feeCents => fee.amountMinor;

  const TripCancellationQuote.driver()
      : type = TripCancellationType.driver,
        fee = const Money(amountMinor: 0, currency: CurrencyCode.eur);
}
