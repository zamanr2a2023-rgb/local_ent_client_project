String mediaFileExtension(String contentType) {
  final normalized = contentType.toLowerCase();
  if (normalized.contains('png')) {
    return 'png';
  }
  if (normalized.contains('webp')) {
    return 'webp';
  }
  if (normalized.contains('gif')) {
    return 'gif';
  }
  return 'jpg';
}
