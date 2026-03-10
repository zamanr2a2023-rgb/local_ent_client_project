import 'package:intl/intl.dart';

import '../../../../core/domain/value_objects/money.dart';
import '../../../../core/services/currency_formatter.dart';
import '../../../trips/domain/entities/trip_receipt.dart';
import '../models/trip_receipt_content.dart';

class TripReceiptContentBuilder {
  const TripReceiptContentBuilder();

  TripReceiptContent build({
    required TripReceipt receipt,
    required CurrencyFormatter moneyFormatter,
    required String locale,
    required TripReceiptLabels labels,
  }) {
    final distanceFormat = NumberFormat('#0.0', locale);
    final minuteFormat = NumberFormat.decimalPattern(locale);
    final distanceLabel =
        '${labels.distance} (${distanceFormat.format(receipt.totalDistanceKm)} km)';
    final timeLabel =
        '${labels.time} (${minuteFormat.format(receipt.totalMinutes)} min)';
    final waitLabel =
        '${labels.waiting} (${minuteFormat.format(receipt.totalWaitMinutes)} min)';
    final multiplierLabel =
        '${labels.multiplier} (x${receipt.multiplier.toStringAsFixed(2)})';
    final discountFormatted = moneyFormatter.formatMinor(
      receipt.discountMinor.abs(),
      locale: locale,
      sourceCurrency: CurrencyCode.eur,
    );
    final discountValue = receipt.discountMinor > 0
        ? '-$discountFormatted'
        : discountFormatted;
    return TripReceiptContent(
      note: receipt.hasMeteringData ? null : labels.noMetering,
      lines: <TripReceiptContentLine>[
        TripReceiptContentLine(
          label: labels.base,
          value: _formatMinor(
            receipt.baseMinor,
            moneyFormatter: moneyFormatter,
            locale: locale,
          ),
        ),
        TripReceiptContentLine(
          label: distanceLabel,
          value: _formatMinor(
            receipt.distanceChargeMinor,
            moneyFormatter: moneyFormatter,
            locale: locale,
          ),
        ),
        TripReceiptContentLine(
          label: timeLabel,
          value: _formatMinor(
            receipt.timeChargeMinor,
            moneyFormatter: moneyFormatter,
            locale: locale,
          ),
        ),
        TripReceiptContentLine(
          label: waitLabel,
          value: _formatMinor(
            receipt.waitChargeMinor,
            moneyFormatter: moneyFormatter,
            locale: locale,
          ),
        ),
        TripReceiptContentLine(
          label: labels.penalties,
          value: _formatMinor(
            receipt.penaltiesMinor,
            moneyFormatter: moneyFormatter,
            locale: locale,
          ),
        ),
        if (receipt.surchargeMinor > 0)
          TripReceiptContentLine(
            label: labels.surcharge,
            value: _formatMinor(
              receipt.surchargeMinor,
              moneyFormatter: moneyFormatter,
              locale: locale,
            ),
          ),
        TripReceiptContentLine(
          label: multiplierLabel,
          value: _formatMinor(
            receipt.multiplierChargeMinor,
            moneyFormatter: moneyFormatter,
            locale: locale,
          ),
        ),
        TripReceiptContentLine(
          label: labels.subtotal,
          value: _formatMinor(
            receipt.subtotalMinor,
            moneyFormatter: moneyFormatter,
            locale: locale,
          ),
        ),
        TripReceiptContentLine(
          label: labels.discount,
          value: discountValue,
        ),
        TripReceiptContentLine(
          label: labels.total,
          value: _formatMinor(
            receipt.totalMinor,
            moneyFormatter: moneyFormatter,
            locale: locale,
          ),
          isHighlighted: true,
        ),
      ],
    );
  }

  String _formatMinor(
    int amountMinor, {
    required CurrencyFormatter moneyFormatter,
    required String locale,
  }) {
    return moneyFormatter.formatMinor(
      amountMinor,
      locale: locale,
      sourceCurrency: CurrencyCode.eur,
    );
  }
}
