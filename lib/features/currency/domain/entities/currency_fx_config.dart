class CurrencyFxConfig {
  const CurrencyFxConfig({
    required this.cveToEur,
    required this.cveToUsd,
    this.updatedAt,
    this.updatedBy,
    this.version,
  });

  final String cveToEur;
  final String cveToUsd;
  final DateTime? updatedAt;
  final String? updatedBy;
  final int? version;
}

class CurrencyFxConfigDraft {
  const CurrencyFxConfigDraft({
    required this.cveToEur,
    required this.cveToUsd,
    required this.updatedBy,
    this.version,
  });

  final String cveToEur;
  final String cveToUsd;
  final String updatedBy;
  final int? version;
}
