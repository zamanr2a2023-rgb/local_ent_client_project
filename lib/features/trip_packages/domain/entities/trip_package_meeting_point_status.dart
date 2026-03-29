enum TripPackageMeetingPointStatus {
  pending('pending'),
  published('published')
  ;

  const TripPackageMeetingPointStatus(this.code);

  final String code;

  static TripPackageMeetingPointStatus fromCode(String raw) {
    return TripPackageMeetingPointStatus.values.firstWhere(
      (value) => value.code == raw.trim(),
      orElse: () => throw ArgumentError.value(
        raw,
        'raw',
        'Estado do ponto de encontro inválido.',
      ),
    );
  }
}
