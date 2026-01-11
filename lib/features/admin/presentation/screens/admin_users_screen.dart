import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../app/di/injection.dart';
import '../../../../app/l10n/app_localizations_ext.dart';
import '../../../../app/l10n/number_formatters.dart';
import '../../../../app/theme/responsive/app_breakpoints.dart';
import '../../../../app/theme/semantic/app_density_semantics.dart';
import '../../../../app/theme/semantic/app_spacing_semantics.dart';
import '../../../../app/theme/semantic/app_tones.dart';
import '../../../../app/widgets/app_button.dart';
import '../../../../app/widgets/app_card.dart';
import '../../../../app/widgets/app_snackbar.dart';
import '../../../../app/widgets/app_state_view.dart';
import '../../../../app/widgets/app_text_field.dart';
import '../../../admin/domain/use_cases/update_client_balance.dart';
import '../../../auth/domain/entities/user_account.dart';
import '../../../profiles/domain/entities/driver_profile.dart';
import '../../../profiles/domain/entities/user_profile.dart';
import '../../../profiles/domain/use_cases/fetch_driver_profile.dart';
import '../../../profiles/domain/use_cases/fetch_user_profile.dart';
import '../../../profiles/domain/use_cases/fetch_user_profiles.dart';

class AdminUsersScreen extends StatelessWidget {
  const AdminUsersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AdminUsersCubit(
        fetchUserProfilesUseCase: serviceLocator<FetchUserProfilesUseCase>(),
        fetchDriverProfileUseCase: serviceLocator<FetchDriverProfileUseCase>(),
        fetchUserProfileUseCase: serviceLocator<FetchUserProfileUseCase>(),
        updateClientBalanceUseCase:
            serviceLocator<UpdateClientBalanceUseCase>(),
      )..load(),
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
              final density = context.recommendedDensity;
              return ListView.separated(
                padding: AppDensitySemantics.contentPadding(density),
                itemBuilder: (context, index) =>
                    _UserCard(profile: state.users[index]),
                separatorBuilder: (context, index) =>
                    AppDensitySemantics.listSeparator(density),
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
    final availabilityLabel = _availabilityLabel(context);
    final balanceText = formatCurrency(context, profile.balanceCents / 100);

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: profile.role == UserRole.client
          ? () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => _AdminUserDetailScreen(userId: profile.id),
              ),
            )
          : null,
      child: AppCard(
        child: Padding(
          padding: EdgeInsets.all(AppSpacingSemantics.gapSection),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                profile.displayName,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              SizedBox(height: AppSpacingSemantics.gapCompact),
              Text(roleLabel, style: Theme.of(context).textTheme.bodySmall),
              if (profile.email != null) ...[
                SizedBox(height: AppSpacingSemantics.gapCompact),
                Text(
                  profile.email!,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
              if (profile.role == UserRole.client) ...[
                SizedBox(height: AppSpacingSemantics.gapCompact),
                Text(
                  l10n.adminUserBalanceLabel(balanceText),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
              if (availabilityLabel != null) ...[
                SizedBox(height: AppSpacingSemantics.gapCompact),
                Text(
                  l10n.adminUserAvailabilityLabel(availabilityLabel),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  String? _availabilityLabel(BuildContext context) {
    if (profile.role != UserRole.driver) {
      return null;
    }
    final availability = context
        .read<AdminUsersCubit>()
        .state
        .driverAvailability[profile.id];
    if (availability == null) {
      return context.l10n.adminUserAvailabilityUnknown;
    }
    return switch (availability) {
      DriverAvailability.online => context.l10n.adminUserAvailabilityOnline,
      DriverAvailability.offline => context.l10n.adminUserAvailabilityOffline,
      DriverAvailability.busy => context.l10n.adminUserAvailabilityBusy,
    };
  }
}

enum AdminUsersStatus { loading, empty, ready, error }

enum AdminBalanceUpdateStatus { idle, saving, success, failure }

class AdminUsersState {
  const AdminUsersState({
    required this.status,
    this.users = const [],
    this.driverAvailability = const {},
    this.balanceUpdateStatus = AdminBalanceUpdateStatus.idle,
    this.balanceUpdateUserId,
  });

  final AdminUsersStatus status;
  final List<UserProfile> users;
  final Map<String, DriverAvailability> driverAvailability;
  final AdminBalanceUpdateStatus balanceUpdateStatus;
  final String? balanceUpdateUserId;

  AdminUsersState copyWith({
    AdminUsersStatus? status,
    List<UserProfile>? users,
    Map<String, DriverAvailability>? driverAvailability,
    AdminBalanceUpdateStatus? balanceUpdateStatus,
    String? balanceUpdateUserId,
  }) {
    return AdminUsersState(
      status: status ?? this.status,
      users: users ?? this.users,
      driverAvailability: driverAvailability ?? this.driverAvailability,
      balanceUpdateStatus: balanceUpdateStatus ?? this.balanceUpdateStatus,
      balanceUpdateUserId: balanceUpdateUserId ?? this.balanceUpdateUserId,
    );
  }
}

class AdminUsersCubit extends Cubit<AdminUsersState> {
  AdminUsersCubit({
    required FetchUserProfilesUseCase fetchUserProfilesUseCase,
    required FetchDriverProfileUseCase fetchDriverProfileUseCase,
    required FetchUserProfileUseCase fetchUserProfileUseCase,
    required UpdateClientBalanceUseCase updateClientBalanceUseCase,
  }) : _fetchUserProfilesUseCase = fetchUserProfilesUseCase,
       _fetchDriverProfileUseCase = fetchDriverProfileUseCase,
       _fetchUserProfileUseCase = fetchUserProfileUseCase,
       _updateClientBalanceUseCase = updateClientBalanceUseCase,
       super(const AdminUsersState(status: AdminUsersStatus.loading));

  final FetchUserProfilesUseCase _fetchUserProfilesUseCase;
  final FetchDriverProfileUseCase _fetchDriverProfileUseCase;
  final FetchUserProfileUseCase _fetchUserProfileUseCase;
  final UpdateClientBalanceUseCase _updateClientBalanceUseCase;

  Future<void> load() async {
    log('AdminUsersCubit: loading users.', name: 'AdminUsersCubit');
    emit(const AdminUsersState(status: AdminUsersStatus.loading));
    try {
      final users = await _fetchUserProfilesUseCase.execute();
      if (users.isEmpty) {
        emit(const AdminUsersState(status: AdminUsersStatus.empty));
        return;
      }
      final availability = await _loadDriverAvailability(users);
      emit(
        AdminUsersState(
          status: AdminUsersStatus.ready,
          users: users,
          driverAvailability: availability,
        ),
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

  Future<void> adjustClientBalance({
    required String clientId,
    required int deltaCents,
    required String reason,
  }) async {
    emit(
      state.copyWith(
        balanceUpdateStatus: AdminBalanceUpdateStatus.saving,
        balanceUpdateUserId: clientId,
      ),
    );
    try {
      await _updateClientBalanceUseCase.execute(
        UpdateClientBalanceRequest(
          clientId: clientId,
          deltaCents: deltaCents,
          reason: reason,
        ),
      );
      final updatedProfile = await _fetchUserProfileUseCase.execute(clientId);
      final updatedUsers = state.users
          .map((user) => user.id == clientId ? updatedProfile : user)
          .toList(growable: false);
      emit(
        state.copyWith(
          users: updatedUsers,
          balanceUpdateStatus: AdminBalanceUpdateStatus.success,
          balanceUpdateUserId: clientId,
        ),
      );
    } catch (error, stackTrace) {
      log(
        'AdminUsersCubit: balance update failed.',
        name: 'AdminUsersCubit',
        error: error,
        stackTrace: stackTrace,
      );
      emit(
        state.copyWith(
          balanceUpdateStatus: AdminBalanceUpdateStatus.failure,
          balanceUpdateUserId: clientId,
        ),
      );
    }
  }

  void clearBalanceUpdateStatus() {
    emit(
      state.copyWith(
        balanceUpdateStatus: AdminBalanceUpdateStatus.idle,
        balanceUpdateUserId: null,
      ),
    );
  }

  Future<Map<String, DriverAvailability>> _loadDriverAvailability(
    List<UserProfile> users,
  ) async {
    final driverIds = users
        .where((user) => user.role == UserRole.driver)
        .map((user) => user.id)
        .toList(growable: false);
    if (driverIds.isEmpty) {
      return {};
    }
    final entries = await Future.wait(
      driverIds.map((id) async {
        try {
          final profile = await _fetchDriverProfileUseCase.execute(id);
          return MapEntry(id, profile.availability);
        } catch (error, stackTrace) {
          log(
            'AdminUsersCubit: driver availability load failed.',
            name: 'AdminUsersCubit',
            error: error,
            stackTrace: stackTrace,
          );
          return null;
        }
      }),
    );
    return Map<String, DriverAvailability>.fromEntries(
      entries.whereType<MapEntry<String, DriverAvailability>>(),
    );
  }
}

class _AdminUserDetailScreen extends StatefulWidget {
  const _AdminUserDetailScreen({required this.userId});

  final String userId;

  @override
  State<_AdminUserDetailScreen> createState() => _AdminUserDetailScreenState();
}

class _AdminUserDetailScreenState extends State<_AdminUserDetailScreen> {
  final _deltaController = TextEditingController();
  final _reasonController = TextEditingController();

  String? _deltaError;
  String? _reasonError;

  @override
  void dispose() {
    _deltaController.dispose();
    _reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocListener<AdminUsersCubit, AdminUsersState>(
      listener: (context, state) {
        if (state.balanceUpdateUserId != widget.userId) {
          return;
        }
        if (state.balanceUpdateStatus == AdminBalanceUpdateStatus.success) {
          ScaffoldMessenger.of(context).showSnackBar(
            AppSnackBar(
              context: context,
              message: l10n.adminBalanceUpdateSuccessMessage,
              tone: Tone.success,
            ),
          );
          context.read<AdminUsersCubit>().clearBalanceUpdateStatus();
        }
        if (state.balanceUpdateStatus == AdminBalanceUpdateStatus.failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            AppSnackBar(
              context: context,
              message: l10n.adminBalanceUpdateFailedMessage,
              tone: Tone.error,
            ),
          );
          context.read<AdminUsersCubit>().clearBalanceUpdateStatus();
        }
      },
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.adminUserDetailsTitle)),
        body: BlocBuilder<AdminUsersCubit, AdminUsersState>(
          builder: (context, state) {
            final profile = state.users.cast<UserProfile?>().firstWhere(
              (user) => user?.id == widget.userId,
              orElse: () => null,
            );
            if (profile == null) {
              return AppStateView(
                variant: AppStateViewVariant.empty,
                title: l10n.emptyUsersTitle,
                message: l10n.emptyUsersMessage,
              );
            }
            final balanceText = formatCurrency(
              context,
              profile.balanceCents / 100,
            );
            final debtLimitText = formatCurrency(
              context,
              profile.debtLimitCents / 100,
            );
            final isSaving =
                state.balanceUpdateStatus == AdminBalanceUpdateStatus.saving &&
                state.balanceUpdateUserId == profile.id;

            return ListView(
              padding: EdgeInsets.all(AppSpacingSemantics.gapSection),
              children: [
                AppCard(
                  child: Padding(
                    padding: EdgeInsets.all(AppSpacingSemantics.gapSection),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          profile.displayName,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        SizedBox(height: AppSpacingSemantics.gapCompact),
                        Text(
                          l10n.adminUserBalanceLabel(balanceText),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        SizedBox(height: AppSpacingSemantics.gapCompact),
                        Text(
                          l10n.adminUserDebtLimitLabel(debtLimitText),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: AppSpacingSemantics.gapSection),
                AppCard(
                  child: Padding(
                    padding: EdgeInsets.all(AppSpacingSemantics.gapSection),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.adminAdjustBalanceTitle,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        SizedBox(height: AppSpacingSemantics.gapCompact),
                        Text(
                          l10n.adminAdjustBalanceSubtitle,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        SizedBox(height: AppSpacingSemantics.gapStack),
                        AppTextField(
                          controller: _deltaController,
                          labelText: l10n.adminBalanceDeltaLabel,
                          hintText: l10n.adminBalanceDeltaHint,
                          helperText: l10n.adminBalanceDeltaHelper,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                            signed: true,
                          ),
                          errorText: _deltaError,
                          enabled: !isSaving,
                        ),
                        SizedBox(height: AppSpacingSemantics.gapInline),
                        AppTextField(
                          controller: _reasonController,
                          labelText: l10n.adminBalanceReasonLabel,
                          hintText: l10n.adminBalanceReasonHint,
                          errorText: _reasonError,
                          enabled: !isSaving,
                        ),
                        SizedBox(height: AppSpacingSemantics.gapStack),
                        AppButton(
                          label: l10n.adminBalanceApplyCta,
                          onPressed: isSaving ? null : _submit,
                          isFullWidth: true,
                          isLoading: isSaving,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  void _submit() {
    final l10n = context.l10n;
    final deltaCents = _parseDeltaCents(_deltaController.text);
    final reason = _reasonController.text.trim();
    setState(() {
      _deltaError = deltaCents == null
          ? l10n.adminBalanceDeltaInvalidMessage
          : null;
      _reasonError = reason.isEmpty
          ? l10n.adminBalanceReasonRequiredMessage
          : null;
    });
    if (deltaCents == null || reason.isEmpty) {
      return;
    }
    context.read<AdminUsersCubit>().adjustClientBalance(
      clientId: widget.userId,
      deltaCents: deltaCents,
      reason: reason,
    );
  }

  int? _parseDeltaCents(String input) {
    final locale = Localizations.localeOf(context).toString();
    final formatter = NumberFormat.decimalPattern(locale);
    try {
      final value = formatter.parse(input.trim());
      return (value * 100).round();
    } catch (_) {
      return null;
    }
  }
}
