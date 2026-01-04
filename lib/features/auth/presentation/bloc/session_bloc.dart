import 'dart:developer';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/use_cases/watch_session.dart';
import '../../../profiles/domain/entities/user_profile.dart';
import 'session_event.dart';
import 'session_state.dart';

class SessionBloc extends Bloc<SessionEvent, SessionState> {
  SessionBloc({required WatchSessionUseCase watchSessionUseCase})
      : _watchSessionUseCase = watchSessionUseCase,
        super(const SessionLoading()) {
    on<SessionWatchStarted>(_onWatchStarted);
    add(const SessionWatchStarted());
  }

  final WatchSessionUseCase _watchSessionUseCase;

  Future<void> _onWatchStarted(
    SessionWatchStarted event,
    Emitter<SessionState> emit,
  ) async {
    log('SessionBloc: starting session watch.', name: 'SessionBloc');
    await emit.forEach<UserProfile?>(
      _watchSessionUseCase.execute(),
      onData: (profile) {
        if (profile == null) {
          log('SessionBloc: no active session.', name: 'SessionBloc');
          return const SessionUnauthenticated();
        }
        log(
          'SessionBloc: session active for userId=${profile.id}.',
          name: 'SessionBloc',
        );
        return SessionAuthenticated(profile);
      },
      onError: (error, stackTrace) {
        log(
          'SessionBloc: session watch failed.',
          name: 'SessionBloc',
          error: error,
          stackTrace: stackTrace,
        );
        return const SessionUnauthenticated();
      },
    );
  }
}
