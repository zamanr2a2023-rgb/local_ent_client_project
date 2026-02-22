class FormatExtensionCountdown {
  const FormatExtensionCountdown();

  String call(Duration remaining) {
    final totalSeconds = remaining.inSeconds;
    final minutes = (totalSeconds ~/ 60).clamp(0, 999);
    final seconds = (totalSeconds % 60).clamp(0, 59);
    final minutesLabel = minutes.toString().padLeft(2, '0');
    final secondsLabel = seconds.toString().padLeft(2, '0');
    return '$minutesLabel:$secondsLabel';
  }
}
