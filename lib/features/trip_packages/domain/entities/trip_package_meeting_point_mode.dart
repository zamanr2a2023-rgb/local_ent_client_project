enum TripPackageMeetingPointMode {
  fixed('fixed'),
  definedLater('definedLater')
  ;

  const TripPackageMeetingPointMode(this.code);

  final String code;

  static TripPackageMeetingPointMode fromCode(String raw) {
    return TripPackageMeetingPointMode.values.firstWhere(
      (value) => value.code == raw.trim(),
      orElse: () => throw ArgumentError.value(
        raw,
        'raw',
        'Modo do ponto de encontro inválido.',
      ),
    );
  }
}
