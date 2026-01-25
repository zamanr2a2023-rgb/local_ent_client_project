import '../entities/special_day.dart';

abstract class SpecialDayRepository {
  Future<SpecialDay?> fetchSpecialDay(DateTime date);
}
