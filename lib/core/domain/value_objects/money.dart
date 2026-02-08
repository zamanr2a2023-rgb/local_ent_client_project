import 'package:intl/intl.dart';

enum CurrencyCode {
  eur('EUR', '€'),
  usd('USD', '\$'),
  gbp('GBP', '£');

  const CurrencyCode(this.code, this.symbol);

  final String code;
  final String symbol;

  static CurrencyCode fromCode(String raw) {
    return CurrencyCode.values.firstWhere(
      (entry) => entry.code.toUpperCase() == raw.toUpperCase(),
      orElse: () => throw ArgumentError.value(raw, 'raw', 'Moeda inválida.'),
    );
  }
}

class Money {
  const Money({required this.amountMinor, required this.currency});

  final int amountMinor;
  final CurrencyCode currency;

  double get amount => amountMinor / 100;

  Map<String, dynamic> toJson() {
    return {
      'amountMinor': amountMinor,
      'currency': currency.code,
    };
  }

  static Money fromJson(Object? value, {String fieldName = 'money'}) {
    if (value is! Map) {
      throw ArgumentError.value(value, fieldName, 'Valor monetário inválido.');
    }
    final amountMinor = value['amountMinor'];
    final currency = value['currency'];
    if (amountMinor is! int || currency is! String || currency.trim().isEmpty) {
      throw ArgumentError.value(value, fieldName, 'Valor monetário inválido.');
    }
    return Money(
      amountMinor: amountMinor,
      currency: CurrencyCode.fromCode(currency),
    );
  }

  String format({required String locale}) {
    final formatter = NumberFormat.currency(
      locale: locale,
      name: currency.code,
      symbol: currency.symbol,
    );
    return formatter.format(amount);
  }
}
