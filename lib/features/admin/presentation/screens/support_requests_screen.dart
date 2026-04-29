import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:local_transport/l10n/app_localizations.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../auth/domain/entities/manager_permission.dart';
import '../../../auth/domain/entities/profile_role.dart';
import '../../../auth/presentation/providers/manager_permissions_provider.dart';
import '../../../auth/presentation/providers/current_user_profile_provider.dart';
import '../../../support/application/providers/support_domain_providers.dart';
import '../../../support/domain/entities/support_request.dart';
import '../../../support/presentation/screens/support_request_chat_screen.dart';

class SupportRequestsScreen extends ConsumerStatefulWidget {
  const SupportRequestsScreen({super.key});

  @override
  ConsumerState<SupportRequestsScreen> createState() =>
      _SupportRequestsScreenState();
}

class _SupportRequestsScreenState extends ConsumerState<SupportRequestsScreen> {
  final Set<String> _resolvingRequestIds = <String>{};

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final requestsAsync = ref.watch(supportRequestsStreamProvider);
    final profileRole = ref.watch(currentUserProfileProvider).valueOrNull?.role;
    final canResolveRequests =
        profileRole == ProfileRole.admin ||
        ref.watch(
          managerCanAccessProvider(
            ManagerPermission.resolvePasswordHelpRequest,
          ),
        );

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(l10n.supportRequestsTitle),
      ),
      body: SafeArea(
        child: requestsAsync.when(
          data: (requests) {
            if (requests.isEmpty) {
              return Center(
                child: Text(
                  l10n.supportRequestsEmptyState,
                  style: AppTypography.body,
                ),
              );
            }
            return ListView.separated(
              padding: const EdgeInsets.all(AppSpacing.s24),
              itemCount: requests.length,
              separatorBuilder: (context, index) =>
                  const SizedBox(height: AppSpacing.s12),
              itemBuilder: (context, index) {
                final request = requests[index];
                return _SupportRequestCard(
                  request: request,
                  isResolving: _resolvingRequestIds.contains(request.id),
                  onOpenChat: request.userId?.trim().isNotEmpty ?? false
                      ? () => _openSupportChat(request)
                      : null,
                  onResolve:
                      canResolveRequests &&
                          request.status == SupportRequestStatus.open
                      ? () => _handleResolve(request)
                      : null,
                );
              },
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stackTrace) {
            developer.log(
              'Falha ao carregar pedidos de suporte.',
              name: 'SupportRequestsScreen',
              error: error,
              stackTrace: stackTrace,
            );
            return Center(
              child: Text(
                l10n.supportRequestsLoadError,
                style: AppTypography.body,
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _handleResolve(SupportRequest request) async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _resolvingRequestIds.add(request.id);
    });
    try {
      await ref.read(resolveSupportRequestProvider)(requestId: request.id);
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.supportRequestsResolveSuccess)),
      );
    } catch (error, stackTrace) {
      developer.log(
        'Falha ao resolver pedido de suporte.',
        name: 'SupportRequestsScreen',
        error: error,
        stackTrace: stackTrace,
      );
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.supportRequestsResolveError)),
      );
    } finally {
      if (mounted) {
        setState(() {
          _resolvingRequestIds.remove(request.id);
        });
      }
    }
  }

  void _openSupportChat(SupportRequest request) {
    developer.log(
      'A abrir conversa de suporte para o ticket ${request.id}.',
      name: 'SupportRequestsScreen',
    );
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SupportRequestChatScreen(request: request),
      ),
    );
  }
}

class _SupportRequestCard extends StatelessWidget {
  const _SupportRequestCard({
    required this.request,
    required this.isResolving,
    required this.onOpenChat,
    required this.onResolve,
  });

  final SupportRequest request;
  final bool isResolving;
  final VoidCallback? onOpenChat;
  final VoidCallback? onResolve;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final statusLabel = _statusLabel(l10n, request.status);
    final statusColor = _statusColor(request.status);
    final title = _title(l10n);
    final subtitle = _subtitle(l10n);

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.s8),
        border: Border.all(color: AppColors.border),
      ),
      padding: const EdgeInsets.all(AppSpacing.s12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      title,
                      style: AppTypography.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: AppSpacing.s4),
                    Text(
                      subtitle,
                      style: AppTypography.bodySmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (request.subject?.isNotEmpty ?? false) ...<Widget>[
                      const SizedBox(height: AppSpacing.s8),
                      Text(
                        request.subject!,
                        style: AppTypography.body,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    if (request.message?.isNotEmpty ?? false) ...<Widget>[
                      const SizedBox(height: AppSpacing.s4),
                      Text(
                        request.message!,
                        style: AppTypography.bodySmall,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.s8,
                  vertical: AppSpacing.s4,
                ),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppSpacing.s8),
                ),
                child: Text(
                  statusLabel,
                  style: AppTypography.bodySmall.copyWith(color: statusColor),
                ),
              ),
            ],
          ),
          if (onOpenChat != null || onResolve != null) ...<Widget>[
            const SizedBox(height: AppSpacing.s12),
            Row(
              children: [
                if (onOpenChat != null)
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: onOpenChat,
                      icon: const Icon(Icons.chat_bubble_outline),
                      label: const Text('Responder'),
                    ),
                  ),
                if (onResolve != null) ...[
                  if (onOpenChat != null) const SizedBox(width: AppSpacing.s8),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: isResolving ? null : onResolve,
                      icon: const Icon(Icons.check_circle_outline),
                      label: Text(
                        isResolving
                            ? l10n.supportRequestsResolving
                            : l10n.supportRequestsResolveAction,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }

  String _title(AppLocalizations l10n) {
    final displayName = request.displayName?.trim();
    if (displayName != null && displayName.isNotEmpty) {
      return displayName;
    }
    final email = request.email?.trim();
    if (email != null && email.isNotEmpty) {
      return email;
    }
    final userId = request.userId?.trim();
    if (userId != null && userId.isNotEmpty) {
      return l10n.supportRequestsReference(userId);
    }
    return l10n.supportRequestsUnknownUser;
  }

  String _subtitle(AppLocalizations l10n) {
    final role = request.role?.trim().isNotEmpty ?? false
        ? request.role!.trim()
        : l10n.supportRequestsUnknownRole;
    final requestedAt = request.requestedAt;
    final formattedDate = requestedAt == null
        ? l10n.supportRequestsUnknownDate
        : DateFormat('dd/MM/yyyy HH:mm').format(requestedAt.toLocal());
    return l10n.supportRequestsCardSubtitle(role, formattedDate);
  }

  String _statusLabel(AppLocalizations l10n, SupportRequestStatus status) {
    switch (status) {
      case SupportRequestStatus.open:
        return l10n.supportRequestsStatusOpen;
      case SupportRequestStatus.resolved:
        return l10n.supportRequestsStatusResolved;
      case SupportRequestStatus.unknown:
        return l10n.supportRequestsStatusUnknown;
    }
  }

  Color _statusColor(SupportRequestStatus status) {
    switch (status) {
      case SupportRequestStatus.open:
        return AppColors.warning;
      case SupportRequestStatus.resolved:
        return AppColors.success;
      case SupportRequestStatus.unknown:
        return AppColors.textSecondary;
    }
  }
}
