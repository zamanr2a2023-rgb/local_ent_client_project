import 'currency_metadata.dart';

enum CurrencyCode {
  cve,
  eur,
  usd,
  gbp,
  jpy,
  bhd
  ;

  CurrencyMetadata get metadata {
    switch (this) {
      case CurrencyCode.cve:
        return CurrencyMetadataCatalog.cve;
      case CurrencyCode.eur:
        return CurrencyMetadataCatalog.eur;
      case CurrencyCode.usd:
        return CurrencyMetadataCatalog.usd;
      case CurrencyCode.gbp:
        return CurrencyMetadataCatalog.gbp;
      case CurrencyCode.jpy:
        return CurrencyMetadataCatalog.jpy;
      case CurrencyCode.bhd:
        return CurrencyMetadataCatalog.bhd;
    }
  }

  String get code => metadata.code;

  String get symbol => metadata.symbol;

  int get minorUnitExponent => metadata.minorUnitExponent;

  int get minorUnitFactor => metadata.minorUnitFactor;

  static CurrencyCode fromCode(String raw) {
    switch (raw.toUpperCase()) {
      case 'CVE':
        return CurrencyCode.cve;
      case 'EUR':
        return CurrencyCode.eur;
      case 'USD':
        return CurrencyCode.usd;
      case 'GBP':
        return CurrencyCode.gbp;
      case 'JPY':
        return CurrencyCode.jpy;
      case 'BHD':
        return CurrencyCode.bhd;
      default:
        throw ArgumentError.value(raw, 'raw', 'Moeda inválida.');
    }
  }
}

class Money implements Comparable<Money> {
  const Money({required this.amountMinor, required this.currency});

  final int amountMinor;
  final CurrencyCode currency;

  double get amount => amountMinor / currency.minorUnitFactor;

  bool hasSameCurrency(Money other) => currency == other.currency;

  void assertSameCurrency(
    Money other, {
    String operation = 'money_operation',
  }) {
    if (!hasSameCurrency(other)) {
      throw ArgumentError(
        'Moedas incompatíveis em $operation: '
        '${currency.code} != ${other.currency.code}.',
      );
    }
  }

  Money add(Money other) {
    assertSameCurrency(other, operation: 'add');
    return Money(
      amountMinor: amountMinor + other.amountMinor,
      currency: currency,
    );
  }

  Money subtract(Money other) {
    assertSameCurrency(other, operation: 'subtract');
    return Money(
      amountMinor: amountMinor - other.amountMinor,
      currency: currency,
    );
  }

  @override
  int compareTo(Money other) {
    assertSameCurrency(other, operation: 'compareTo');
    return amountMinor.compareTo(other.amountMinor);
  }

  Map<String, dynamic> toJson() {
    return {
      'amountMinor': amountMinor,
      'currency': currency.code,
    };
  }

  factory Money.fromJson(Object? value, {String fieldName = 'money'}) {
    if (value is! Map) {
      throw ArgumentError.value(value, fieldName, 'Valor monetário inválido.');
    }
    final rawAmountMinor = value['amountMinor'];
    final currency = value['currency'];
    final amountMinor = _parseMinorAmount(rawAmountMinor);
    if (amountMinor == null || currency is! String || currency.trim().isEmpty) {
      throw ArgumentError.value(value, fieldName, 'Valor monetário inválido.');
    }
    return Money(
      amountMinor: amountMinor,
      currency: CurrencyCode.fromCode(currency),
    );
  }

  static int? _parseMinorAmount(Object? value) {
    if (value is int) {
      return value;
    }
    if (value is num && value.isFinite) {
      final asInt = value.toInt();
      if (value == asInt.toDouble()) {
        return asInt;
      }
    }
    return null;
  }
}
