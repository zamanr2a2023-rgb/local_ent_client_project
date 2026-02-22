class DayMinuteRange {
  const DayMinuteRange({
    required this.startMinutes,
    required this.endMinutes,
  });

  final int startMinutes;
  final int endMinutes;
}

class DayMinuteOverlapValidationResult {
  const DayMinuteOverlapValidationResult({
    required this.hasOutOfBounds,
    required this.hasZeroLengthRange,
    required this.hasOverlap,
  });

  final bool hasOutOfBounds;
  final bool hasZeroLengthRange;
  final bool hasOverlap;

  bool get isValid => !hasOutOfBounds && !hasZeroLengthRange && !hasOverlap;
}

class DayMinuteOverlapDetector {
  const DayMinuteOverlapDetector();

  static const int minutesPerDay = 24 * 60;

  DayMinuteOverlapValidationResult validate(Iterable<DayMinuteRange> ranges) {
    final segments = <_DayMinuteSegment>[];
    var hasOutOfBounds = false;
    var hasZeroLengthRange = false;

    for (final range in ranges) {
      if (!_isWithinBounds(range.startMinutes) ||
          !_isWithinBounds(range.endMinutes)) {
        hasOutOfBounds = true;
        continue;
      }
      if (range.startMinutes == range.endMinutes) {
        hasZeroLengthRange = true;
        continue;
      }
      segments.addAll(_normalizeSegments(range));
    }

    segments.sort(
      (left, right) {
        final startComparison = left.start.compareTo(right.start);
        if (startComparison != 0) {
          return startComparison;
        }
        return left.end.compareTo(right.end);
      },
    );

    var hasOverlap = false;
    for (var index = 1; index < segments.length; index++) {
      final previous = segments[index - 1];
      final current = segments[index];
      if (current.start < previous.end) {
        hasOverlap = true;
        break;
      }
    }

    return DayMinuteOverlapValidationResult(
      hasOutOfBounds: hasOutOfBounds,
      hasZeroLengthRange: hasZeroLengthRange,
      hasOverlap: hasOverlap,
    );
  }

  bool _isWithinBounds(int minutes) {
    return minutes >= 0 && minutes < minutesPerDay;
  }

  List<_DayMinuteSegment> _normalizeSegments(DayMinuteRange range) {
    if (range.startMinutes < range.endMinutes) {
      return _nonEmptySegments(range.startMinutes, range.endMinutes);
    }
    return [
      ..._nonEmptySegments(range.startMinutes, minutesPerDay),
      ..._nonEmptySegments(0, range.endMinutes),
    ];
  }

  List<_DayMinuteSegment> _nonEmptySegments(int start, int end) {
    if (start >= end) {
      return const [];
    }
    return [_DayMinuteSegment(start: start, end: end)];
  }
}

class _DayMinuteSegment {
  const _DayMinuteSegment({
    required this.start,
    required this.end,
  });

  final int start;
  final int end;
}
