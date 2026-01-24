import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../services/providers/connectivity_service_provider.dart';
import '../queued_write_executor.dart';

final queuedWriteExecutorProvider = Provider<QueuedWriteExecutor>((ref) {
  final executor = QueuedWriteExecutor(
    ref.watch(connectivityServiceProvider),
  );
  ref.onDispose(executor.dispose);
  return executor;
});
