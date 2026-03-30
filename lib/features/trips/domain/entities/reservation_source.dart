enum ReservationSource {
  internalStaff('internal_staff'),
  package('package')
  ;

  const ReservationSource(this.value);

  final String value;

  static ReservationSource fromValue(String value) {
    for (final source in ReservationSource.values) {
      if (source.value == value) {
        return source;
      }
    }
    throw StateError('source inválido: $value');
  }
}
