import 'dart:developer' as developer;

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/data/firebase/providers/realtime_db_auth_session_synchronizer_provider.dart';
import '../../../features/auth/application/providers/auth_domain_providers.dart';
import '../../../features/auth/presentation/providers/auth_status_provider.dart';

class RealtimeDbAuthSessionBinder extends ConsumerStatefulWidget {
  const RealtimeDbAuthSessionBinder({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<RealtimeDbAuthSessionBinder> createState() =>
      _RealtimeDbAuthSessionBinderState();
}

class _RealtimeDbAuthSessionBinderState
    extends ConsumerState<RealtimeDbAuthSessionBinder> {
  String? _lastSyncedUid;

  @override
  void initState() {
    super.initState();
    Future<void>.microtask(_syncIfAuthenticated);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(authStatusProvider, (previous, next) {
      final status = next.asData?.value;
      if (status == null || !status.isAvailable) {
        _lastSyncedUid = null;
        return;
      }
      Future<void>.microtask(_syncIfAuthenticated);
    });
    return widget.child;
  }

  Future<void> _syncIfAuthenticated() async {
    final currentUid = ref.read(getCurrentUserIdProvider)();
    if (currentUid == null || currentUid.isEmpty) {
      _lastSyncedUid = null;
      return;
    }
    if (_lastSyncedUid == currentUid) {
      return;
    }
    _lastSyncedUid = currentUid;
    try {
      await ref
          .read(realtimeDbAuthSessionSynchronizerProvider)
          .synchronizeIfAuthenticated(
            reason: 'auth-state-binder',
          );
    } catch (error, stackTrace) {
      developer.log(
        'Falha ao sincronizar sessão RTDB após autenticação.',
        name: 'RealtimeDbAuthSessionBinder',
        error: error,
        stackTrace: stackTrace,
      );
      _lastSyncedUid = null;
    }
  }
}
