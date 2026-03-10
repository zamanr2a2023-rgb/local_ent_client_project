import 'dart:math';

class PlaceAutocompleteSessionTokenGenerator {
  PlaceAutocompleteSessionTokenGenerator._();

  static final Random _random = Random();

  static String generate() {
    final timestamp = DateTime.now().microsecondsSinceEpoch.toRadixString(36);
    final nonce = _random.nextInt(0x7fffffff).toRadixString(36);
    return 'lt-$timestamp-$nonce';
  }
}
