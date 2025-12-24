import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

String formatCurrency(BuildContext context, double value) {
  final locale = Localizations.localeOf(context).toString();
  final formatter = NumberFormat.currency(
    locale: locale,
    symbol: '€',
    decimalDigits: 2,
  );
  return formatter.format(value);
}

String formatDecimal(
  BuildContext context,
  double value,
  int fractionDigits,
) {
  final locale = Localizations.localeOf(context).toString();
  final formatter = NumberFormat.decimalPattern(locale)
    ..minimumFractionDigits = fractionDigits
    ..maximumFractionDigits = fractionDigits;
  return formatter.format(value);
}
