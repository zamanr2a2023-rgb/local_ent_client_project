import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/foundation.dart';

class RealtimeDbService {
  RealtimeDbService(this._database);

  final FirebaseDatabase _database;

  Stream<Map<String, dynamic>?> streamDriverLocation(String driverId) {
    final path = '/drivers/$driverId/location';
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
}
