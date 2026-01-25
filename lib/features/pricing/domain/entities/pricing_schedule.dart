class PricingSchedule {
  final String id;
  final DateTime dateFrom;
  final DateTime dateTo;
  final int hourStart;
  final int hourEnd;
  final double coefficient;
  final String label;
  final bool isActive;

  const PricingSchedule({
    required this.id,
    required this.dateFrom,
    required this.dateTo,
    required this.hourStart,
    required this.hourEnd,
    required this.coefficient,
    required this.label,
    required this.isActive,
  });
}
