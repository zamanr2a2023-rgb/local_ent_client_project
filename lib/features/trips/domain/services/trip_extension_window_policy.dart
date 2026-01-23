class TripExtensionWindowPolicy {
  static const Duration windowDuration = Duration(minutes: 1);

  Duration remaining(DateTime? startedAt, DateTime now) {
    if (startedAt == null) {
      return Duration.zero;
    }
    final elapsed = now.difference(startedAt);
    final remaining = windowDuration - elapsed;
    if (remaining.isNegative) {
      return Duration.zero;
    }
    return remaining;
  }

  bool isOpen(DateTime? startedAt, DateTime now) {
    return remaining(startedAt, now) > Duration.zero;
  }
}
