import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_transport/l10n/app_localizations.dart';

import '../../../../app/presentation/widgets/settings_action_button.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../app/ui/components/app_button.dart';
import '../../../../app/ui/components/scrollable_page_body.dart';
import '../../../../app/ui/components/separated_sliver_list.dart';
import '../../domain/entities/admin_transport_type.dart';
import '../../domain/entities/admin_transport_type_update_result.dart';
import '../providers/admin_transport_type_action_controller.dart';
import '../providers/admin_transport_type_action_state.dart';
import '../providers/admin_transport_type_list_provider.dart';
import '../widgets/admin_transport_type_card.dart';
import '../widgets/admin_transport_type_form_sheet.dart';

class AdminTransportTypesScreen extends ConsumerStatefulWidget {
  const AdminTransportTypesScreen({super.key});

  @override
  ConsumerState<AdminTransportTypesScreen> createState() =>
      _AdminTransportTypesScreenState();
}

class _AdminTransportTypesScreenState
    extends ConsumerState<AdminTransportTypesScreen> {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    ref.listen(adminTransportTypeActionControllerProvider, (previous, next) {
      if (next.status == AdminTransportTypeActionStatus.success) {
        final updateResult = next.result;
        if (next.action == AdminTransportTypeActionType.update) {
          if (updateResult != null && !updateResult.backfillCompleted) {
            _showPartialBackfillSnackBar(context, l10n, updateResult);
          } else {
            _showSnackBar(
              context,
              l10n.adminTransportTypesUpdateSuccess,
              backgroundColor: AppColors.brand,
            );
          }
        } else {
          _showSnackBar(
            context,
            l10n.adminTransportTypesCreateSuccess,
            backgroundColor: AppColors.brand,
          );
        }
        ref.read(adminTransportTypeActionControllerProvider.notifier).reset();
      }
      if (next.status == AdminTransportTypeActionStatus.error) {
        final message =
            next.error == AdminTransportTypeActionError.missingFields
            ? l10n.adminTransportTypesMissingFieldsError
            : l10n.adminTransportTypesRequestFailedError;
        _showSnackBar(
          context,
          message,
          backgroundColor: Theme.of(context).colorScheme.error,
        );
      }
    });

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(l10n.adminTransportTypesTitle),
        actions: [
          SettingsActionButton(tooltip: l10n.settingsAction),
        ],
      ),
      body: SafeArea(
        child: ScrollablePageBody(
          header: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.adminTransportTypesHeadline,
                style: AppTypography.headline,
              ),
              const SizedBox(height: AppSpacing.s8),
              Text(
                l10n.adminTransportTypesDescription,
                style: AppTypography.body,
              ),
              const SizedBox(height: AppSpacing.s16),
              AppPrimaryButton(
                label: l10n.adminTransportTypesPrimaryAction,
                onPressed: () => _openTransportTypeSheet(
                  context,
                  mode: AdminTransportTypeFormMode.create,
                ),
              ),
              const SizedBox(height: AppSpacing.s24),
              Text(
                l10n.adminTransportTypesListTitle,
                style: AppTypography.title,
              ),
              const SizedBox(height: AppSpacing.s12),
            ],
          ),
          contentSlivers: _buildTypesSlivers(context, l10n),
        ),
      ),
    );
  }

  List<Widget> _buildTypesSlivers(BuildContext context, AppLocalizations l10n) {
    final typesAsync = ref.watch(adminTransportTypeListProvider);

    return typesAsync.when(
      data: (types) {
        if (types.isEmpty) {
          return <Widget>[
            _buildStateSliver(
              _EmptyState(
                title: l10n.adminTransportTypesEmptyTitle,
                description: l10n.adminTransportTypesEmptyDescription,
              ),
            ),
          ];
        }
        return <Widget>[
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s24),
            sliver: SeparatedSliverList(
              itemCount: types.length,
              separatorBuilder: (_, _) =>
                  const SizedBox(height: AppSpacing.s12),
              itemBuilder: (context, index) {
                final type = types[index];
                return AdminTransportTypeCard(
                  type: type,
                  onEdit: () => _openTransportTypeSheet(
                    context,
                    mode: AdminTransportTypeFormMode.edit,
                    transportType: type,
                  ),
                );
              },
            ),
          ),
        ];
      },
      loading: () => <Widget>[
        _buildStateSliver(
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const CircularProgressIndicator(),
                const SizedBox(height: AppSpacing.s12),
                Text(
                  l10n.adminTransportTypesLoadingMessage,
                  style: AppTypography.bodySmall,
                ),
              ],
            ),
          ),
        ),
      ],
      error: (error, stackTrace) {
        developer.log(
          'Falha ao carregar tipos de transporte.',
          name: 'AdminTransportTypesScreen',
          error: error,
          stackTrace: stackTrace,
        );
        return <Widget>[
          _buildStateSliver(
            _ErrorState(
              title: l10n.adminTransportTypesLoadErrorTitle,
              actionLabel: l10n.adminTransportTypesLoadErrorAction,
              onRetry: () => ref.invalidate(adminTransportTypeListProvider),
            ),
          ),
        ];
      },
    );
  }

  Widget _buildStateSliver(Widget child) {
    return SliverFillRemaining(
      hasScrollBody: false,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s24),
        child: child,
      ),
    );
  }

  void _openTransportTypeSheet(
    BuildContext context, {
    required AdminTransportTypeFormMode mode,
    AdminTransportType? transportType,
  }) {
    developer.log(
      mode == AdminTransportTypeFormMode.create
          ? 'A abrir criação de tipo de transporte.'
          : 'A abrir edição de tipo de transporte ${transportType?.id}.',
      name: 'AdminTransportTypesScreen',
    );
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Consumer(
          builder: (context, ref, _) {
            final state = ref.watch(adminTransportTypeActionControllerProvider);
            return AdminTransportTypeFormSheet(
              mode: mode,
              transportType: transportType,
              isSubmitting: state.isLoading,
              errorMessage: _sheetErrorMessage(state, context),
              onSubmit: (payload) {
                final controller = ref.read(
                  adminTransportTypeActionControllerProvider.notifier,
                );
                if (mode == AdminTransportTypeFormMode.create) {
                  return controller.createType(
                    id: payload.id,
                    name: payload.name,
                    description: payload.description,
                    multiplierText: payload.multiplier,
                  );
                }
                return controller.updateType(
                  id: payload.id,
                  name: payload.name,
                  description: payload.description,
                  multiplierText: payload.multiplier,
                );
              },
            );
          },
        );
      },
    );
  }

  String? _sheetErrorMessage(
    AdminTransportTypeActionState state,
    BuildContext context,
  ) {
    if (state.status != AdminTransportTypeActionStatus.error) {
      return null;
    }
    final l10n = AppLocalizations.of(context);
    switch (state.error) {
      case AdminTransportTypeActionError.missingFields:
        return l10n.adminTransportTypesMissingFieldsError;
      case AdminTransportTypeActionError.requestFailed:
        return l10n.adminTransportTypesRequestFailedError;
      case null:
        return null;
    }
  }

  void _showSnackBar(
    BuildContext context,
    String message, {
    required Color backgroundColor,
  }) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: backgroundColor,
      ),
    );
  }

  void _showPartialBackfillSnackBar(
    BuildContext context,
    AppLocalizations l10n,
    AdminTransportTypeUpdateResult result,
  ) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          l10n.adminTransportTypesUpdateBackfillPartial(
            result.updatedVehicles,
            result.matchedVehicles,
          ),
        ),
        backgroundColor: AppColors.warning,
        action: SnackBarAction(
          label: l10n.adminTransportTypesRetryAction,
          textColor: AppColors.surface,
          onPressed: () {
            ref
                .read(adminTransportTypeActionControllerProvider.notifier)
                .retryLastUpdate();
          },
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.title,
    required this.description,
  });

  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            title,
            style: AppTypography.title,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.s8),
          Text(
            description,
            style: AppTypography.bodySmall,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({
    required this.title,
    required this.actionLabel,
    required this.onRetry,
  });

  final String title;
  final String actionLabel;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            title,
            style: AppTypography.title,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.s16),
          AppPrimaryButton(
            label: actionLabel,
            onPressed: onRetry,
          ),
        ],
      ),
    );
  }
}
