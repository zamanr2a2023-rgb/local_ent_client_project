import '../entities/pricing_schedule.dart';

abstract class PricingScheduleRepository {
  Future<List<PricingSchedule>> fetchSchedulesFor(DateTime date);
}
