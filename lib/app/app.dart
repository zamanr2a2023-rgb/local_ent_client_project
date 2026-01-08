import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../l10n/app_localizations.dart';

import '../features/auth/presentation/bloc/session_bloc.dart';
import '../features/auth/presentation/bloc/session_state.dart';
import '../features/auth/domain/entities/user_account.dart';
import '../features/auth/domain/use_cases/watch_session.dart';
import '../features/reservations/presentation/widgets/reservation_dispatch_runner.dart';
import 'l10n/app_localizations_ext.dart';
import 'router/app_role.dart';
import 'router/app_router.dart';
import 'router/routes.dart';
import 'theme/app_theme.dart';
import 'di/injection.dart';
import 'widgets/app_loading_indicator.dart';

class LocalTransportApp extends StatelessWidget {
  const LocalTransportApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SessionBloc(
        watchSessionUseCase: serviceLocator<WatchSessionUseCase>(),
      ),
      child: BlocBuilder<SessionBloc, SessionState>(
        builder: (context, state) {
          if (state is SessionLoading) {
            return MaterialApp(
              onGenerateTitle: (context) => context.l10n.appTitle,
              theme: AppTheme.light(),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: const Scaffold(
                body: Center(child: AppLoadingIndicator()),
              ),
            );
          }

          final role = _resolveRole(state);
          final router = AppRouter(role: role);

          debugPrint('LocalTransportApp: initializing with role=$role');

          return ReservationDispatchRunner(
            child: MaterialApp(
              key: ValueKey(role),
              onGenerateTitle: (context) => context.l10n.appTitle,
              theme: AppTheme.light(),
              initialRoute: AppRoutes.root,
              onGenerateRoute: router.onGenerateRoute,
              onUnknownRoute: router.onUnknownRoute,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
            ),
          );
        },
      ),
    );
  }
}

AppRole _resolveRole(SessionState state) {
  if (state is SessionAuthenticated) {
    return switch (state.profile.role) {
      UserRole.client => AppRole.client,
      UserRole.driver => AppRole.driver,
      UserRole.admin => AppRole.admin,
    };
  }
  return AppRole.guest;
}
