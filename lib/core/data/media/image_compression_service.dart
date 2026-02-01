import 'dart:developer' as developer;
import 'dart:typed_data';

import 'package:flutter_image_compress/flutter_image_compress.dart';

import 'compressed_image.dart';

class ImageCompressionService {
  const ImageCompressionService();

  Future<CompressedImage> compress({
    required Uint8List bytes,
    required String contentType,
  }) async {
    final format = _resolveFormat(contentType);
    developer.log(
      'A comprimir imagem (${bytes.lengthInBytes} bytes).',
      name: 'ImageCompressionService',
    );
    final compressed = await FlutterImageCompress.compressWithList(
      bytes,
      format: format,
      minWidth: 1280,
      minHeight: 1280,
      quality: 80,
    );
    developer.log(
      'Compressão concluída (${compressed.lengthInBytes} bytes).',
      name: 'ImageCompressionService',
    );
    return CompressedImage(
      bytes: Uint8List.fromList(compressed),
      contentType: _contentTypeForFormat(format),
    );
  }

  CompressFormat _resolveFormat(String contentType) {
    final normalized = contentType.toLowerCase();
    if (normalized.contains('png')) {
      return CompressFormat.png;
    }
    if (normalized.contains('webp')) {
      return CompressFormat.webp;
    }
    return CompressFormat.jpeg;
  }

  String _contentTypeForFormat(CompressFormat format) {
    switch (format) {
      case CompressFormat.png:
        return 'image/png';
      case CompressFormat.webp:
        return 'image/webp';
      case CompressFormat.jpeg:
        return 'image/jpeg';
      case CompressFormat.heic:
        return 'image/heic';
    }
  }
}
