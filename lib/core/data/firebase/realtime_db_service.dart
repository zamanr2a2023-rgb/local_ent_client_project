import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/foundation.dart';

class RealtimeDbService {
  RealtimeDbService(this._database);

  final FirebaseDatabase _database;

  Stream<bool> watchConnectionState() {
    const path = '/.info/connected';
    debugPrint('RealtimeDbService: a observar ligação em $path.');
    return _database.ref(path).onValue.map((event) {
      return event.snapshot.value as bool? ?? false;
    }).distinct();
  }

  Stream<Map<String, dynamic>?> streamDriverLocation(String driverId) {
    final path = '/driverLocations/$driverId';
    debugPrint(
      'RealtimeDbService: a subscrever localização do condutor em $path.',
    );
    return _database.ref(path).onValue.map((event) {
      final value = event.snapshot.value;
      if (value is Map<Object?, Object?>) {
        return value.map(
          (key, entryValue) => MapEntry(key.toString(), entryValue),
        );
      }
      return null;
    });
  }

  Future<void> setValue({
    required String path,
    required Map<String, dynamic> value,
  }) async {
    debugPrint('RealtimeDbService: a gravar dados em $path.');
    await _database.ref(path).set(value);
  }

  Future<void> updateValue({
    required String path,
    required Map<String, Object?> value,
  }) async {
    debugPrint('RealtimeDbService: a atualizar dados em $path.');
    await _database.ref(path).update(value);
  }

  Future<void> setOnDisconnect({
    required String path,
    required Map<String, Object?> value,
  }) async {
    debugPrint('RealtimeDbService: a configurar onDisconnect em $path.');
    await _database.ref(path).onDisconnect().update(value);
  }

  Future<void> cancelOnDisconnect({required String path}) async {
    debugPrint('RealtimeDbService: a cancelar onDisconnect em $path.');
    await _database.ref(path).onDisconnect().cancel();
  }

  Future<void> clearValue({required String path}) async {
    debugPrint('RealtimeDbService: a remover dados em $path.');
    await _database.ref(path).remove();
  }

  Future<Map<String, dynamic>?> fetchValue(String path) async {
    debugPrint('RealtimeDbService: a obter dados em $path.');
    final snapshot = await _database.ref(path).get();
    final value = snapshot.value;
    if (value is Map<Object?, Object?>) {
      return value.map(
        (key, entryValue) => MapEntry(key.toString(), entryValue),
      );
    }
    return null;
  }
}
