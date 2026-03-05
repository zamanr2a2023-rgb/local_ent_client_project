class CurrencyMetadata {
  const CurrencyMetadata({
    required this.code,
    required this.symbol,
    required this.minorUnitExponent,
  });

  final String code;
  final String symbol;
  final int minorUnitExponent;

  int get minorUnitFactor {
    var factor = 1;
    for (var i = 0; i < minorUnitExponent; i++) {
      factor *= 10;
    }
    return factor;
  }
}

class CurrencyMetadataCatalog {
  const CurrencyMetadataCatalog._();

  static const CurrencyMetadata cve = CurrencyMetadata(
    code: 'CVE',
    symbol: 'CVE',
    minorUnitExponent: 2,
  );

  static const CurrencyMetadata eur = CurrencyMetadata(
    code: 'EUR',
    symbol: '€',
    minorUnitExponent: 2,
  );

  static const CurrencyMetadata usd = CurrencyMetadata(
    code: 'USD',
    symbol: '\$',
    minorUnitExponent: 2,
  );

  static const CurrencyMetadata gbp = CurrencyMetadata(
    code: 'GBP',
    symbol: '£',
    minorUnitExponent: 2,
  );

  static const CurrencyMetadata jpy = CurrencyMetadata(
    code: 'JPY',
    symbol: '¥',
    minorUnitExponent: 0,
  );

  static const CurrencyMetadata bhd = CurrencyMetadata(
    code: 'BHD',
    symbol: 'BD',
    minorUnitExponent: 3,
  );
}
