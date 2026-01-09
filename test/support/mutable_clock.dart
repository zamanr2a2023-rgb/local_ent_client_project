import 'package:local_transport/core/time/clock.dart';

class MutableClock implements Clock {
  MutableClock(this._now);

  DateTime _now;

  @override
  DateTime now() => _now;

  void setNow(DateTime value) {
    _now = value;
  }

  void add(Duration duration) {
    _now = _now.add(duration);
  }
}
