import 'dart:developer' as developer;
import 'dart:typed_data';

import 'package:firebase_storage/firebase_storage.dart';

class FirebaseStorageService {
  FirebaseStorageService(this._storage);

  final FirebaseStorage _storage;

  Future<String> uploadBytes({
    required String path,
    required Uint8List bytes,
    required String contentType,
  }) async {
    developer.log(
      'A enviar ficheiro para $path.',
      name: 'FirebaseStorageService',
    );
    final ref = _storage.ref().child(path);
    final metadata = SettableMetadata(contentType: contentType);
    final taskSnapshot = await ref.putData(bytes, metadata);
    final url = await taskSnapshot.ref.getDownloadURL();
    developer.log(
      'Upload concluído para $path.',
      name: 'FirebaseStorageService',
    );
    return url;
  }
}
