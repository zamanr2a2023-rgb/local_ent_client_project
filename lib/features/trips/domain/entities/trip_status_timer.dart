enum TripStatusTimerMode { elapsed, countdown }

class TripStatusTimer {
  const TripStatusTimer({required this.mode, required this.value});

  final TripStatusTimerMode mode;
  final Duration value;
}
