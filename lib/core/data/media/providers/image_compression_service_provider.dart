import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../image_compression_service.dart';

final imageCompressionServiceProvider = Provider<ImageCompressionService>((
  ref,
) {
  return const ImageCompressionService();
});
