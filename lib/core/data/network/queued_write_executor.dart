import 'dart:async';
import 'dart:collection';
import 'dart:developer' as developer;

import '../../services/connectivity_service.dart';

class QueuedWriteExecutor {
  QueuedWriteExecutor(this._connectivityService) {
    _subscription = _connectivityService.onConnectivityChanged.listen(
      (isOnline) {
        if (isOnline) {
          _flushQueue();
        }
      },
    );
  }

  final ConnectivityService _connectivityService;
  final Queue<_QueuedWrite> _queue = Queue<_QueuedWrite>();
  StreamSubscription<bool>? _subscription;
  bool _isFlushing = false;

  Future<void> execute({
    required String description,
    required Future<void> Function() action,
  }) async {
    if (_connectivityService.isOnline) {
      developer.log(
        'A executar escrita: $description.',
        name: 'QueuedWriteExecutor',
      );
      await action();
      return;
    }
    developer.log(
      'Sem ligação. A enfileirar escrita: $description.',
      name: 'QueuedWriteExecutor',
    );
    _queue.add(_QueuedWrite(description, action));
  }

  Future<void> _flushQueue() async {
    if (_isFlushing || _queue.isEmpty || !_connectivityService.isOnline) {
      return;
    }
    _isFlushing = true;
    developer.log(
      'A retomar ${_queue.length} escrita(s) pendente(s).',
      name: 'QueuedWriteExecutor',
    );
    while (_queue.isNotEmpty && _connectivityService.isOnline) {
      final queued = _queue.removeFirst();
      try {
        await queued.action();
        developer.log(
          'Escrita pendente concluída: ${queued.description}.',
          name: 'QueuedWriteExecutor',
        );
      } catch (error, stackTrace) {
        developer.log(
          'Falha ao repetir escrita pendente: $error',
          name: 'QueuedWriteExecutor',
          stackTrace: stackTrace,
        );
        _queue.addFirst(queued);
        break;
      }
    }
    _isFlushing = false;
  }

  void dispose() {
    _subscription?.cancel();
  }
}

class _QueuedWrite {
  const _QueuedWrite(this.description, this.action);

  final String description;
  final Future<void> Function() action;
}
