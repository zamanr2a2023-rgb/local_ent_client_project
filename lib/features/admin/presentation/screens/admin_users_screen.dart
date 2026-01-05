import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injection.dart';
import '../../../../app/l10n/app_localizations_ext.dart';
import '../../../../app/theme/spacing.dart';
import '../../../../app/widgets/app_button.dart';
import '../../../../app/widgets/app_card.dart';
import '../../../../app/widgets/app_state_view.dart';
import '../../../auth/domain/entities/user_account.dart';
import '../../../profiles/domain/entities/user_profile.dart';
import '../../../profiles/domain/use_cases/fetch_user_profiles.dart';

class AdminUsersScreen extends StatelessWidget {
  const AdminUsersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AdminUsersCubit(
        fetchUserProfilesUseCase: serviceLocator<FetchUserProfilesUseCase>(),
      )
        ..load(),
      child: const _AdminUsersView(),
    );
  }
}

class _AdminUsersView extends StatelessWidget {
  const _AdminUsersView();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.adminTabUsers)),
      body: BlocBuilder<AdminUsersCubit, AdminUsersState>(
        builder: (context, state) {
          switch (state.status) {
            case AdminUsersStatus.loading:
              return AppStateView(
                variant: AppStateViewVariant.loading,
                title: l10n.loadingUsersTitle,
                message: l10n.loadingUsersMessage,
              );
            case AdminUsersStatus.error:
              return AppStateView(
                variant: AppStateViewVariant.error,
                title: l10n.errorUsersTitle,
                message: l10n.errorUsersMessage,
                action: AppButton(
                  label: l10n.retryAction,
                  onPressed: () => context.read<AdminUsersCubit>().load(),
                  variant: AppButtonVariant.secondary,
                ),
              );
            case AdminUsersStatus.empty:
              return AppStateView(
                variant: AppStateViewVariant.empty,
                title: l10n.emptyUsersTitle,
                message: l10n.emptyUsersMessage,
              );
            case AdminUsersStatus.ready:
              return ListView.separated(
                padding: const EdgeInsets.all(AppSpacing.lg),
                itemBuilder: (context, index) =>
                    _UserCard(profile: state.users[index]),
                separatorBuilder: (context, index) =>
                    const SizedBox(height: AppSpacing.md),
                itemCount: state.users.length,
              );
          }
        },
      ),
    );
  }
}

class _UserCard extends StatelessWidget {
  const _UserCard({required this.profile});

  final UserProfile profile;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final roleLabel = switch (profile.role) {
      UserRole.client => l10n.roleClientLabel,
      UserRole.driver => l10n.roleDriverLabel,
      UserRole.admin => l10n.roleAdminLabel,
    };

    return AppCard(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(profile.displayName,
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: AppSpacing.xs),
            Text(roleLabel, style: Theme.of(context).textTheme.bodySmall),
            if (profile.email != null) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(profile.email!, style: Theme.of(context).textTheme.bodySmall),
            ],
          ],
        ),
      ),
    );
  }
}

enum AdminUsersStatus { loading, empty, ready, error }

class AdminUsersState {
  const AdminUsersState({
    required this.status,
    this.users = const [],
  });

  final AdminUsersStatus status;
  final List<UserProfile> users;

  AdminUsersState copyWith({
    AdminUsersStatus? status,
    List<UserProfile>? users,
  }) {
    return AdminUsersState(
      status: status ?? this.status,
      users: users ?? this.users,
    );
  }
}

class AdminUsersCubit extends Cubit<AdminUsersState> {
  AdminUsersCubit({required FetchUserProfilesUseCase fetchUserProfilesUseCase})
      : _fetchUserProfilesUseCase = fetchUserProfilesUseCase,
        super(const AdminUsersState(status: AdminUsersStatus.loading));

  final FetchUserProfilesUseCase _fetchUserProfilesUseCase;

  Future<void> load() async {
    log('AdminUsersCubit: loading users.', name: 'AdminUsersCubit');
    emit(const AdminUsersState(status: AdminUsersStatus.loading));
    try {
      final users = await _fetchUserProfilesUseCase.execute();
      if (users.isEmpty) {
        emit(const AdminUsersState(status: AdminUsersStatus.empty));
        return;
      }
      emit(
        AdminUsersState(status: AdminUsersStatus.ready, users: users),
      );
    } catch (error, stackTrace) {
      log(
        'AdminUsersCubit: failed to load users.',
        name: 'AdminUsersCubit',
        error: error,
        stackTrace: stackTrace,
      );
      emit(const AdminUsersState(status: AdminUsersStatus.error));
    }
  }
}
