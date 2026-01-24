import 'trip_cancellation_type.dart';

class TripCancellationQuote {
  final TripCancellationType type;
  final int feeCents;

  const TripCancellationQuote({
    required this.type,
    required this.feeCents,
  });

  bool get isNoShow => type == TripCancellationType.noShow;

  bool get isFree => feeCents == 0;

  const TripCancellationQuote.driver()
      : type = TripCancellationType.driver,
        feeCents = 0;
}
