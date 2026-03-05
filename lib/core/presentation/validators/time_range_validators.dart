import '../../domain/services/day_minute_overlap_detector.dart';

class NormalizedTimeRangeSegment {
  const NormalizedTimeRangeSegment({
    required this.startInclusive,
    required this.endExclusive,
  });

  final int startInclusive;
  final int endExclusive;
}

class TimeRangeValidators {
  const TimeRangeValidators._();

  static const int minutesPerDay = DayMinuteOverlapDetector.minutesPerDay;
  static const DayMinuteOverlapDetector _detector = DayMinuteOverlapDetector();

  static int? parseHhMmToMinutes(String? value) {
    final text = (value ?? '').trim();
    final match = RegExp(r'^([01]\d|2[0-3]):([0-5]\d)$').firstMatch(text);
    if (match == null) {
      return null;
    }
    final hour = int.parse(match.group(1)!);
    final minute = int.parse(match.group(2)!);
    return (hour * 60) + minute;
  }

  static List<NormalizedTimeRangeSegment>? normalizeRange({
    required int startMinutes,
    required int endMinutes,
  }) {
    if (!_isInRange(startMinutes) || !_isInRange(endMinutes)) {
      return null;
    }
    if (startMinutes == endMinutes) {
      return null;
    }
    if (startMinutes < endMinutes) {
      return <NormalizedTimeRangeSegment>[
        NormalizedTimeRangeSegment(
          startInclusive: startMinutes,
          endExclusive: endMinutes,
        ),
      ];
    }
    return <NormalizedTimeRangeSegment>[
      NormalizedTimeRangeSegment(
        startInclusive: startMinutes,
        endExclusive: minutesPerDay,
      ),
      NormalizedTimeRangeSegment(
        startInclusive: 0,
        endExclusive: endMinutes,
      ),
    ];
  }

  static DayMinuteOverlapValidationResult validateNonOverlapping(
    Iterable<DayMinuteRange> ranges,
  ) {
    return _detector.validate(ranges);
  }

  static bool _isInRange(int value) => value >= 0 && value < minutesPerDay;
}
