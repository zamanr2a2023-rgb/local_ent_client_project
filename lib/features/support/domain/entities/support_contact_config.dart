class SupportContactConfig {
  const SupportContactConfig({
    required this.supportPhone,
    this.updatedAt,
    this.updatedBy,
    this.version,
  });

  final String supportPhone;
  final DateTime? updatedAt;
  final String? updatedBy;
  final int? version;
}

class SupportContactConfigDraft {
  const SupportContactConfigDraft({
    required this.supportPhone,
    required this.updatedBy,
    this.version,
  });

  final String supportPhone;
  final String updatedBy;
  final int? version;
}
