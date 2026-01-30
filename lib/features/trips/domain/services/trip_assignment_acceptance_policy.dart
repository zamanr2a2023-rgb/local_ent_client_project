class TripAssignmentAcceptancePolicy {
  static const Duration windowDuration = Duration(minutes: 5);

  Duration remaining(DateTime? assignedAt, DateTime now) {
    if (assignedAt == null) {
      return windowDuration;
    }
    final elapsed = now.difference(assignedAt);
    final remaining = windowDuration - elapsed;
    return remaining.isNegative ? Duration.zero : remaining;
  }

  bool isWithinWindow(DateTime? assignedAt, DateTime now) {
    return remaining(assignedAt, now) > Duration.zero;
  }
}
