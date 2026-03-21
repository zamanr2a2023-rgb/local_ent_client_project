class PostChargeExtensionDurationPolicy {
  static const int minMinutes = 15;
  static const int maxMinutes = 60;
  static const List<int> suggestedMinutes = <int>[15, 30, 45, 60];

  const PostChargeExtensionDurationPolicy._();

  static bool isValid(int minutes) {
    return minutes >= minMinutes && minutes <= maxMinutes;
  }
}
