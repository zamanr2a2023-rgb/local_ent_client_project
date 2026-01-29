import 'dart:typed_data';

class CompressedImage {
  const CompressedImage({
    required this.bytes,
    required this.contentType,
  });

  final Uint8List bytes;
  final String contentType;
}
