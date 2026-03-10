class ShortReferenceFormatter {
  const ShortReferenceFormatter();

  static const int _headLength = 4;
  static const int _tailLength = 4;

  String format(String? value) {
    final normalized = value?.trim() ?? '';
    if (normalized.isEmpty) {
      return '';
    }
    if (normalized.length <= (_headLength + _tailLength)) {
      return normalized;
    }
    final head = normalized.substring(0, _headLength);
    final tail = normalized.substring(normalized.length - _tailLength);
    return '$head...$tail';
  }
}
