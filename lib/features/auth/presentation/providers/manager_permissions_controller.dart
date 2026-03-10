import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/providers/auth_domain_providers.dart';
import '../../domain/entities/manager_permission.dart';
import '../../domain/entities/manager_permissions_snapshot.dart';
import '../../domain/usecases/get_manager_permissions.dart';

enum ManagerPermissionsFailure {
  refreshFailed,
}

class ManagerPermissionsState {
  const ManagerPermissionsState({
    required this.snapshot,
    required this.isLoading,
    required this.revision,
    required this.lastRefreshAt,
    required this.failure,
  });

  factory ManagerPermissionsState.initial() {
    return ManagerPermissionsState(
      snapshot: ManagerPermissionsSnapshot.managerBlocked(),
      isLoading: false,
      revision: 0,
      lastRefreshAt: null,
      failure: null,
    );
  }

  final ManagerPermissionsSnapshot snapshot;
  final bool isLoading;
  final int revision;
  final DateTime? lastRefreshAt;
  final ManagerPermissionsFailure? failure;

  ManagerPermissionsState copyWith({
    ManagerPermissionsSnapshot? snapshot,
    bool? isLoading,
    int? revision,
    DateTime? lastRefreshAt,
    ManagerPermissionsFailure? failure,
  }) {
    return ManagerPermissionsState(
      snapshot: snapshot ?? this.snapshot,
      isLoading: isLoading ?? this.isLoading,
      revision: revision ?? this.revision,
      lastRefreshAt: lastRefreshAt ?? this.lastRefreshAt,
      failure: failure,
    );
  }
}

class ManagerPermissionsController
    extends StateNotifier<ManagerPermissionsState> {
  ManagerPermissionsController(this._getManagerPermissions)
    : super(ManagerPermissionsState.initial());

  final GetManagerPermissions _getManagerPermissions;
  DateTime? _lastForegroundRefreshAt;

  static const Duration _foregroundRefreshDebounce = Duration(minutes: 10);

  Future<void> initialize() async {
    await _refresh(
      forceRefresh: false,
      reason: 'initial_load',
      ignoreForegroundDebounce: true,
    );
  }

  Future<void> refreshManual() async {
    await _refresh(
      forceRefresh: true,
      reason: 'manual_refresh',
      ignoreForegroundDebounce: true,
    );
  }

  Future<void> refreshOnForeground() async {
    await _refresh(
      forceRefresh: true,
      reason: 'foreground_resume',
      ignoreForegroundDebounce: false,
    );
  }

  Future<void> _refresh({
    required bool forceRefresh,
    required String reason,
    required bool ignoreForegroundDebounce,
  }) async {
    if (!ignoreForegroundDebounce &&
        reason == 'foreground_resume' &&
        _lastForegroundRefreshAt != null &&
        DateTime.now().difference(_lastForegroundRefreshAt!) <
            _foregroundRefreshDebounce) {
      developer.log(
        'Refresh de permissões ignorado por debounce em foreground.',
        name: 'ManagerPermissionsController',
      );
      return;
    }
    if (reason == 'foreground_resume') {
      _lastForegroundRefreshAt = DateTime.now();
    }

    state = state.copyWith(
      isLoading: true,
      failure: null,
    );

    final previousHash = _snapshotHash(state.snapshot);
    try {
      final snapshot = await _getManagerPermissions(forceRefresh: forceRefresh);
      final nextHash = _snapshotHash(snapshot);
      final changed = nextHash != previousHash;
      state = state.copyWith(
        snapshot: snapshot,
        isLoading: false,
        lastRefreshAt: DateTime.now(),
        revision: changed ? state.revision + 1 : state.revision,
        failure: null,
      );
      developer.log(
        'Permissões de manager atualizadas (changed=$changed, reason=$reason).',
        name: 'ManagerPermissionsController',
      );
    } catch (error, stackTrace) {
      developer.log(
        'Falha ao atualizar permissões de manager.',
        name: 'ManagerPermissionsController',
        error: error,
        stackTrace: stackTrace,
      );
      state = state.copyWith(
        isLoading: false,
        lastRefreshAt: DateTime.now(),
        failure: ManagerPermissionsFailure.refreshFailed,
      );
    }
  }

  String _snapshotHash(ManagerPermissionsSnapshot snapshot) {
    final enabledCodes = <String>[];
    for (final permission in ManagerPermission.values) {
      if (snapshot.has(permission)) {
        enabledCodes.add(permission.code);
      }
    }
    enabledCodes.sort();
    return '${snapshot.isConfigured}|${enabledCodes.join(',')}';
  }
}

final managerPermissionsControllerProvider =
    StateNotifierProvider<
      ManagerPermissionsController,
      ManagerPermissionsState
    >(
      (ref) {
        return ManagerPermissionsController(
          ref.watch(getManagerPermissionsProvider),
        )..initialize();
      },
    );

final managerPermissionRevisionProvider = Provider<int>((ref) {
  return ref.watch(managerPermissionsControllerProvider).revision;
});

final managerPermissionsSnapshotProvider = Provider<ManagerPermissionsSnapshot>(
  (
    ref,
  ) {
    return ref.watch(managerPermissionsControllerProvider).snapshot;
  },
);

final managerHasPermissionProvider = Provider.family<bool, ManagerPermission>((
  ref,
  permission,
) {
  return ref.watch(managerPermissionsSnapshotProvider).has(permission);
});
