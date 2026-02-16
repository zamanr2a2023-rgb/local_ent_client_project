class FirestorePathParser {
  static String collectionKeyFromPath(String path) {
    final segments = path
        .split('/')
        .where((segment) => segment.trim().isNotEmpty)
        .toList();
    if (segments.isEmpty) {
      return '';
    }
    final collectionSegments = <String>[];
    for (var i = 0; i < segments.length; i += 2) {
      collectionSegments.add(segments[i]);
    }
    return collectionSegments.join('/');
  }
}
