enum TripPackageDepartureStatus {
  scheduled('scheduled'),
  cancelled('cancelled'),
  completed('completed')
  ;

  const TripPackageDepartureStatus(this.code);

  final String code;

  static TripPackageDepartureStatus fromCode(String raw) {
    return TripPackageDepartureStatus.values.firstWhere(
      (value) => value.code == raw.trim(),
      orElse: () => throw ArgumentError.value(
        raw,
        'raw',
        'Estado da saída inválido.',
      ),
    );
  }
}
