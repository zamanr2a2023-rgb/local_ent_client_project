import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injection.dart';
import '../../../../app/l10n/app_localizations.dart';
import '../../../../app/l10n/app_localizations_ext.dart';
import '../../../../app/theme/semantic/app_spacing_semantics.dart';
import '../../../../app/widgets/app_button.dart';
import '../../../../app/widgets/app_card.dart';
import '../../../../app/widgets/app_state_view.dart';
import '../../../auth/presentation/bloc/session_bloc.dart';
import '../../../auth/presentation/bloc/session_state.dart';
import '../../../auth/domain/use_cases/sign_out_session.dart';
import '../../../auth/domain/entities/user_account.dart';
import '../../../../app/router/app_role.dart';
import '../../../../app/router/routes.dart';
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
                padding: EdgeInsets.all(AppSpacingSemantics.gapSection),
                children: [
                  _ProfileCard(profile: profile),
                  SizedBox(height: AppSpacingSemantics.gapSection),
                  _RoleSwitcherCard(
                    roleLabel: _roleLabel(l10n, profile.role),
                    onSwitchRole: () => _openRoleSwitcher(context, profile.role),
                  ),
                  SizedBox(height: AppSpacingSemantics.gapSection),
                  ..._roleSections(context, state),
                  SizedBox(height: AppSpacingSemantics.gapSection),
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

  List<Widget> _roleSections(BuildContext context, AccountState state) {
    final profile = state.profile;
    if (profile == null) {
      return [];
    }
    switch (profile.role) {
      case UserRole.client:
        return [
          _ClientProfileCard(profile: profile),
        ];
      case UserRole.driver:
        if (state.driverProfile == null) {
          return [
            _DriverProfileEmptyCard(),
          ];
        }
        return [
          _DriverProfileCard(profile: state.driverProfile!),
        ];
      case UserRole.admin:
        return [
          const _AdminProfileCard(),
        ];
    }
  }

  String _roleLabel(AppLocalizations l10n, UserRole role) {
    switch (role) {
      case UserRole.client:
        return l10n.roleClientLabel;
      case UserRole.driver:
        return l10n.roleDriverLabel;
      case UserRole.admin:
        return l10n.roleAdminLabel;
    }
  }

  Future<void> _openRoleSwitcher(
    BuildContext context,
    UserRole currentRole,
  ) async {
    log('AccountView: opening role switcher.', name: 'AccountView');
    final selectedRole = await showModalBottomSheet<UserRole>(
      context: context,
      useSafeArea: true,
      builder: (_) => _RoleSwitchSheet(currentRole: currentRole),
    );
    if (!context.mounted || selectedRole == null) {
      return;
    }
    _switchRole(context, selectedRole);
  }

  void _switchRole(BuildContext context, UserRole role) {
    log('AccountView: switching role to ${role.name}.', name: 'AccountView');
    final targetRole = switch (role) {
      UserRole.client => AppRole.client,
      UserRole.driver => AppRole.driver,
      UserRole.admin => AppRole.admin,
    };
    final targetRoute = switch (role) {
      UserRole.client => AppRoutes.clientHome,
      UserRole.driver => AppRoutes.driverHome,
      UserRole.admin => AppRoutes.adminHome,
    };
    Navigator.of(context).pushNamedAndRemoveUntil(
      targetRoute,
      (_) => false,
      arguments: targetRole,
    );
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({required this.profile});

  final UserProfile profile;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Padding(
        padding: EdgeInsets.all(AppSpacingSemantics.gapSection),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              profile.displayName,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            if (profile.email != null) ...[
              SizedBox(height: AppSpacingSemantics.gapCompact),
              Text(
                profile.email!,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
            if (profile.phoneNumber != null) ...[
              SizedBox(height: AppSpacingSemantics.gapCompact),
              Text(
                profile.phoneNumber!,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
            if (profile.isSuspended) ...[
              SizedBox(height: AppSpacingSemantics.gapStack),
              Text(
                context.l10n.accountSuspendedLabel,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.error,
                    ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _RoleSwitcherCard extends StatelessWidget {
  const _RoleSwitcherCard({
    required this.roleLabel,
    required this.onSwitchRole,
  });

  final String roleLabel;
  final VoidCallback onSwitchRole;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppCard(
      child: Padding(
        padding: EdgeInsets.all(AppSpacingSemantics.gapSection),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.accountRoleSectionTitle,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            SizedBox(height: AppSpacingSemantics.gapInline),
            Text(
              l10n.accountRoleSectionSubtitle(roleLabel),
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            SizedBox(height: AppSpacingSemantics.gapStack),
            AppButton(
              label: l10n.accountRoleSwitchCta,
              onPressed: onSwitchRole,
              isFullWidth: true,
              variant: AppButtonVariant.secondary,
              size: AppButtonSize.sm,
            ),
          ],
        ),
      ),
    );
  }
}

class _ClientProfileCard extends StatelessWidget {
  const _ClientProfileCard({required this.profile});

  final UserProfile profile;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppCard(
      child: Padding(
        padding: EdgeInsets.all(AppSpacingSemantics.gapSection),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.accountClientSectionTitle,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            SizedBox(height: AppSpacingSemantics.gapInline),
            Text(
              l10n.accountBalanceLabel(
                (profile.balanceCents / 100).toStringAsFixed(2),
              ),
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            SizedBox(height: AppSpacingSemantics.gapInline),
            Text(
              l10n.accountDebtLimitLabel(
                (profile.debtLimitCents / 100).toStringAsFixed(2),
              ),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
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
        padding: EdgeInsets.all(AppSpacingSemantics.gapSection),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.driverProfileTitle,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            SizedBox(height: AppSpacingSemantics.gapInline),
            Text(
              l10n.driverProfileStatus(status),
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            if (profile.currentVehicleId != null) ...[
              SizedBox(height: AppSpacingSemantics.gapCompact),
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

class _DriverProfileEmptyCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Padding(
        padding: EdgeInsets.all(AppSpacingSemantics.gapSection),
        child: Text(
          context.l10n.accountDriverMissingMessage,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ),
    );
  }
}

class _AdminProfileCard extends StatelessWidget {
  const _AdminProfileCard();

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Padding(
        padding: EdgeInsets.all(AppSpacingSemantics.gapSection),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.l10n.accountAdminSectionTitle,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            SizedBox(height: AppSpacingSemantics.gapInline),
            Text(
              context.l10n.accountAdminSectionMessage,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}

class _RoleSwitchSheet extends StatelessWidget {
  const _RoleSwitchSheet({required this.currentRole});

  final UserRole currentRole;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: EdgeInsets.all(AppSpacingSemantics.gapSection),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.accountRoleSwitchTitle,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          SizedBox(height: AppSpacingSemantics.gapInline),
          Text(
            l10n.accountRoleSwitchMessage,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          SizedBox(height: AppSpacingSemantics.gapSection),
          ...UserRole.values.map(
            (role) => Padding(
              padding: EdgeInsets.only(bottom: AppSpacingSemantics.gapInline),
              child: AppButton(
                label: _roleLabelForSwitch(l10n, role),
                onPressed: role == currentRole
                    ? null
                    : () => Navigator.of(context).pop(role),
                isFullWidth: true,
                variant: AppButtonVariant.secondary,
                size: AppButtonSize.sm,
              ),
            ),
          ),
          SizedBox(height: AppSpacingSemantics.gapStack),
          AppButton(
            label: l10n.cancelAction,
            onPressed: () => Navigator.of(context).pop(),
            isFullWidth: true,
            variant: AppButtonVariant.secondary,
          ),
        ],
      ),
    );
  }

  String _roleLabelForSwitch(AppLocalizations l10n, UserRole role) {
    switch (role) {
      case UserRole.client:
        return l10n.roleClientLabel;
      case UserRole.driver:
        return l10n.roleDriverLabel;
      case UserRole.admin:
        return l10n.roleAdminLabel;
    }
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
