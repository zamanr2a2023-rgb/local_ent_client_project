enum TripPackageWeekday {
  monday('mon', DateTime.monday),
  tuesday('tue', DateTime.tuesday),
  wednesday('wed', DateTime.wednesday),
  thursday('thu', DateTime.thursday),
  friday('fri', DateTime.friday),
  saturday('sat', DateTime.saturday),
  sunday('sun', DateTime.sunday)
  ;

  const TripPackageWeekday(this.code, this.isoWeekday);

  final String code;
  final int isoWeekday;

  static TripPackageWeekday fromCode(String raw) {
    return TripPackageWeekday.values.firstWhere(
      (value) => value.code == raw.trim().toLowerCase(),
      orElse: () => throw ArgumentError.value(
        raw,
        'raw',
        'Dia da semana inválido.',
      ),
    );
  }
}
