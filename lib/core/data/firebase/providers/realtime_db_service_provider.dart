import 'package:firebase_database/firebase_database.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../realtime_db_service.dart';

final realtimeDbServiceProvider = Provider<RealtimeDbService>((ref) {
  return RealtimeDbService(FirebaseDatabase.instance);
});
