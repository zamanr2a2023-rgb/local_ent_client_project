import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injection.dart';
import '../../../../app/l10n/app_localizations_ext.dart';
import '../../../../app/theme/semantic/app_spacing_semantics.dart';
import '../../../../app/widgets/app_button.dart';
import '../../../../app/widgets/app_card.dart';
import '../../../../app/widgets/app_state_view.dart';
import '../../../auth/presentation/bloc/session_bloc.dart';
import '../../../auth/presentation/bloc/session_state.dart';
import '../../../auth/domain/use_cases/sign_out_session.dart';
import '../../../auth/domain/entities/user_account.dart';
import '../../domain/entities/driver_profile.dart';
import '../../domain/entities/user_profile.dart';
import '../../domain/use_cases/fetch_driver_profile.dart';
import '../../domain/use_cases/fetch_user_profile.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AccountCubit(
        fetchUserProfileUseCase: serviceLocator<FetchUserProfileUseCase>(),
        fetchDriverProfileUseCase: serviceLocator<FetchDriverProfileUseCase>(),
        signOutSessionUseCase: serviceLocator<SignOutSessionUseCase>(),
      ),
      child: const _AccountView(),
    );
  }
}

class _AccountView extends StatefulWidget {
  const _AccountView();

  @override
  State<_AccountView> createState() => _AccountViewState();
}

class _AccountViewState extends State<_AccountView> {
  @override
  void initState() {
    super.initState();
    final sessionState = context.read<SessionBloc>().state;
    if (sessionState is SessionAuthenticated) {
      context.read<AccountCubit>().loadProfile(sessionState.profile);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.accountTitle)),
      body: BlocBuilder<AccountCubit, AccountState>(
        builder: (context, state) {
          switch (state.status) {
            case AccountStatus.loading:
              return AppStateView(
                variant: AppStateViewVariant.loading,
                title: l10n.loadingAccountTitle,
                message: l10n.loadingAccountMessage,
              );
            case AccountStatus.error:
              return AppStateView(
                variant: AppStateViewVariant.error,
                title: l10n.errorAccountTitle,
                message: l10n.errorAccountMessage,
                action: AppButton(
                  label: l10n.retryAction,
                  onPressed: state.profile == null
                      ? null
                      : () => context
                          .read<AccountCubit>()
                          .loadProfile(state.profile!),
                  variant: AppButtonVariant.secondary,
                ),
              );
            case AccountStatus.ready:
              final profile = state.profile;
              if (profile == null) {
                return AppStateView(
                  variant: AppStateViewVariant.empty,
                  title: l10n.emptyAccountTitle,
                  message: l10n.emptyAccountMessage,
                );
              }
              return ListView(
                padding: const EdgeInsets.all(AppSpacingSemantics.gap.section),
                children: [
                  AppCard(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacingSemantics.gap.section),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            profile.displayName,
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          if (profile.email != null) ...[
                            const SizedBox(height: AppSpacingSemantics.gap.compact),
                            Text(
                              profile.email!,
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ],
                          const SizedBox(height: AppSpacingSemantics.gap.stack),
                          Text(
                            l10n.accountBalanceLabel(
                              (profile.balanceCents / 100).toStringAsFixed(2),
                            ),
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (state.driverProfile != null) ...[
                    const SizedBox(height: AppSpacingSemantics.gap.section),
                    _DriverProfileCard(profile: state.driverProfile!),
                  ],
                  const SizedBox(height: AppSpacingSemantics.gap.section),
                  AppButton(
                    label: l10n.ctaSignOut,
                    variant: AppButtonVariant.danger,
                    onPressed: state.isSigningOut
                        ? null
                        : () => context.read<AccountCubit>().signOut(),
                    isLoading: state.isSigningOut,
                    isFullWidth: true,
                  ),
                ],
              );
          }
        },
      ),
    );
  }
}

class _DriverProfileCard extends StatelessWidget {
  const _DriverProfileCard({required this.profile});

  final DriverProfile profile;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final status = switch (profile.availability) {
      DriverAvailability.online => l10n.driverStatusOnline,
      DriverAvailability.offline => l10n.driverStatusOffline,
      DriverAvailability.busy => l10n.driverStatusBusy,
    };

    return AppCard(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacingSemantics.gap.section),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.driverProfileTitle,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacingSemantics.gap.inline),
            Text(
              l10n.driverProfileStatus(status),
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            if (profile.currentVehicleId != null) ...[
              const SizedBox(height: AppSpacingSemantics.gap.compact),
              Text(
                l10n.driverProfileVehicle(profile.currentVehicleId!),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

enum AccountStatus { loading, ready, error }

class AccountState {
  const AccountState({
    required this.status,
    this.profile,
    this.driverProfile,
    this.isSigningOut = false,
  });

  final AccountStatus status;
  final UserProfile? profile;
  final DriverProfile? driverProfile;
  final bool isSigningOut;

  AccountState copyWith({
    AccountStatus? status,
    UserProfile? profile,
    DriverProfile? driverProfile,
    bool? isSigningOut,
  }) {
    return AccountState(
      status: status ?? this.status,
      profile: profile ?? this.profile,
      driverProfile: driverProfile ?? this.driverProfile,
      isSigningOut: isSigningOut ?? this.isSigningOut,
    );
  }
}

class AccountCubit extends Cubit<AccountState> {
  AccountCubit({
    required FetchUserProfileUseCase fetchUserProfileUseCase,
    required FetchDriverProfileUseCase fetchDriverProfileUseCase,
    required SignOutSessionUseCase signOutSessionUseCase,
  })  : _fetchUserProfileUseCase = fetchUserProfileUseCase,
        _fetchDriverProfileUseCase = fetchDriverProfileUseCase,
        _signOutSessionUseCase = signOutSessionUseCase,
        super(const AccountState(status: AccountStatus.loading));

  final FetchUserProfileUseCase _fetchUserProfileUseCase;
  final FetchDriverProfileUseCase _fetchDriverProfileUseCase;
  final SignOutSessionUseCase _signOutSessionUseCase;

  Future<void> loadProfile(UserProfile profile) async {
    log('AccountCubit: loading profile for userId=${profile.id}.',
        name: 'AccountCubit');
    emit(AccountState(status: AccountStatus.loading, profile: profile));
    try {
      final refreshed = await _fetchUserProfileUseCase.execute(profile.id);
      DriverProfile? driverProfile;
      if (refreshed.role == UserRole.driver) {
        driverProfile = await _fetchDriverProfileUseCase.execute(refreshed.id);
      }
      emit(
        AccountState(
          status: AccountStatus.ready,
          profile: refreshed,
          driverProfile: driverProfile,
        ),
      );
    } catch (error, stackTrace) {
      log(
        'AccountCubit: failed to load profile.',
        name: 'AccountCubit',
        error: error,
        stackTrace: stackTrace,
      );
      emit(AccountState(status: AccountStatus.error, profile: profile));
    }
  }

  Future<void> signOut() async {
    log('AccountCubit: signing out.', name: 'AccountCubit');
    emit(state.copyWith(isSigningOut: true));
    try {
      await _signOutSessionUseCase.execute();
    } catch (error, stackTrace) {
      log(
        'AccountCubit: sign-out failed.',
        name: 'AccountCubit',
        error: error,
        stackTrace: stackTrace,
      );
    } finally {
      emit(state.copyWith(isSigningOut: false));
    }
  }
}
